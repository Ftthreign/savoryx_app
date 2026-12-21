package localfs_test

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"io"
	"path/filepath"
	"strings"
	"testing"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/storage/localfs"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestBlobStorage_LifecycleAndIsolation(t *testing.T) {
	storage, err := localfs.NewBlobStorage(t.TempDir())
	require.NoError(t, err)

	ctx := context.Background()
	devID := domain.NewUUIDv7()
	snapID := domain.NewUUIDv7()
	payload := append(
		append([]byte(domain.BackupMagicHeader), domain.BackupFlagEncrypted),
		bytes.Repeat([]byte{0x42}, 128)...,
	)
	expectedHash := sha256.Sum256(payload)

	stored, err := storage.SaveStream(ctx, devID, snapID, bytes.NewReader(payload))
	require.NoError(t, err)
	assert.Equal(t, int64(len(payload)), stored.FileSizeBytes)
	assert.Equal(t, hex.EncodeToString(expectedHash[:]), stored.ChecksumSHA256)
	assert.True(t, strings.HasPrefix(stored.StoragePath, storage.BaseDir()))
	assert.Equal(t, snapID.String()+".svrxbk", filepath.Base(stored.StoragePath))

	exists, err := storage.Exists(ctx, devID, snapID)
	require.NoError(t, err)
	assert.True(t, exists)

	rc, err := storage.Open(ctx, devID, snapID)
	require.NoError(t, err)
	readBack, err := io.ReadAll(rc)
	require.NoError(t, rc.Close())
	require.NoError(t, err)
	assert.Equal(t, payload, readBack)

	require.NoError(t, storage.Delete(ctx, devID, snapID))

	exists, err = storage.Exists(ctx, devID, snapID)
	require.NoError(t, err)
	assert.False(t, exists)

	_, err = storage.Open(ctx, devID, snapID)
	assert.ErrorIs(t, err, domain.ErrSnapshotNotFound)
}

func TestBlobStorage_PathTraversalProtection(t *testing.T) {
	storage, err := localfs.NewBlobStorage(t.TempDir())
	require.NoError(t, err)

	badPaths := []string{
		"",
		"../etc/passwd",
		`..\..\Windows\System32\drivers\etc\hosts`,
		"device/../../escape.svrxbk",
		"/etc/shadow",
		"dev/snap\x00.svrxbk",
	}

	for _, p := range badPaths {
		_, joinErr := storage.SafeJoin(p)
		assert.ErrorIs(t, joinErr, domain.ErrInvalidInput, "path %q must be rejected", p)
	}
}
