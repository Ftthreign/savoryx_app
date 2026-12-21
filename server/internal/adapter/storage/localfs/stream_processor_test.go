package localfs_test

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"testing"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/storage/localfs"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func buildValidEncryptedPayload(extraPayloadLen int) []byte {
	buf := make([]byte, domain.BackupHeaderLength+extraPayloadLen)
	copy(buf[:8], domain.BackupMagicHeader)
	buf[8] = domain.BackupFlagEncrypted
	for i := 9; i < len(buf); i++ {
		buf[i] = byte(i % 251)
	}
	return buf
}

func TestStreamProcessor_ValidEncryptedStreamAndSHA256(t *testing.T) {
	payload := buildValidEncryptedPayload(4096)
	expectedHash := sha256.Sum256(payload)

	var dst bytes.Buffer
	written, gotHash, err := localfs.ProcessAndWrite(
		bytes.NewReader(payload),
		&dst,
		domain.MaxBackupSizeBytes,
	)
	require.NoError(t, err)
	assert.Equal(t, int64(len(payload)), written)
	assert.Equal(t, hex.EncodeToString(expectedHash[:]), gotHash)
	assert.Equal(t, payload, dst.Bytes())
}

func TestStreamProcessor_ZeroKnowledgeAndSizeGuards(t *testing.T) {
	t.Run("rejects unencrypted flag 0x00 without writing any bytes", func(t *testing.T) {
		plain := buildValidEncryptedPayload(64)
		plain[8] = domain.BackupFlagPlain

		var dst bytes.Buffer
		_, _, err := localfs.ProcessAndWrite(bytes.NewReader(plain), &dst, domain.MaxBackupSizeBytes)
		assert.ErrorIs(t, err, domain.ErrCloudRequiresEncryption)
		assert.Zero(t, dst.Len())
	})

	t.Run("rejects invalid magic header without writing any bytes", func(t *testing.T) {
		bad := buildValidEncryptedPayload(64)
		copy(bad[:8], "BADMAGIC")

		var dst bytes.Buffer
		_, _, err := localfs.ProcessAndWrite(bytes.NewReader(bad), &dst, domain.MaxBackupSizeBytes)
		assert.ErrorIs(t, err, domain.ErrInvalidMagicHeader)
		assert.Zero(t, dst.Len())
	})

	t.Run("rejects payload shorter than 54-byte minimum", func(t *testing.T) {
		short := append([]byte(domain.BackupMagicHeader), domain.BackupFlagEncrypted)
		short = append(short, make([]byte, 20)...)

		var dst bytes.Buffer
		_, _, err := localfs.ProcessAndWrite(bytes.NewReader(short), &dst, domain.MaxBackupSizeBytes)
		assert.ErrorIs(t, err, domain.ErrInvalidMagicHeader)
	})

	t.Run("rejects payload exceeding maxBytes limit and leaves no orphan file", func(t *testing.T) {
		oversized := buildValidEncryptedPayload(256)
		var dst bytes.Buffer
		_, _, err := localfs.ProcessAndWrite(bytes.NewReader(oversized), &dst, 128)
		assert.ErrorIs(t, err, domain.ErrBackupTooLarge)

		// Also verify BlobStorage cleans up temp file on unencrypted rejection
		storage, err := localfs.NewBlobStorage(t.TempDir())
		require.NoError(t, err)
		devID := domain.NewUUIDv7()
		snapID := domain.NewUUIDv7()

		plain := buildValidEncryptedPayload(64)
		plain[8] = domain.BackupFlagPlain
		_, err = storage.SaveStream(context.Background(), devID, snapID, bytes.NewReader(plain))
		assert.ErrorIs(t, err, domain.ErrCloudRequiresEncryption)

		exists, statErr := storage.Exists(context.Background(), devID, snapID)
		require.NoError(t, statErr)
		assert.False(t, exists)
	})
}
