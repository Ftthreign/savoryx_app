package domain_test

import (
	"strings"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestValidateCloudBackupHeaderPrefix(t *testing.T) {
	t.Run("accepts SVRXBK01 with flag 0x01", func(t *testing.T) {
		prefix := append([]byte(domain.BackupMagicHeader), domain.BackupFlagEncrypted)
		assert.NoError(t, domain.ValidateCloudBackupHeaderPrefix(prefix))
	})

	t.Run("rejects unencrypted flag 0x00 with ErrCloudRequiresEncryption", func(t *testing.T) {
		prefix := append([]byte(domain.BackupMagicHeader), domain.BackupFlagPlain)
		err := domain.ValidateCloudBackupHeaderPrefix(prefix)
		assert.ErrorIs(t, err, domain.ErrCloudRequiresEncryption)
	})

	t.Run("rejects invalid magic header", func(t *testing.T) {
		prefix := append([]byte("NOTSVRX!"), domain.BackupFlagEncrypted)
		err := domain.ValidateCloudBackupHeaderPrefix(prefix)
		assert.ErrorIs(t, err, domain.ErrInvalidMagicHeader)
	})

	t.Run("rejects truncated prefix", func(t *testing.T) {
		err := domain.ValidateCloudBackupHeaderPrefix([]byte("SVRX"))
		assert.ErrorIs(t, err, domain.ErrInvalidMagicHeader)
	})
}

func TestBackupSnapshot_Validate(t *testing.T) {
	valid := &domain.BackupSnapshot{
		ID:             domain.NewUUIDv7(),
		DeviceID:       domain.NewUUIDv7(),
		FileName:       "savoryx_backup_20261221.svrxbk",
		StoragePath:    "/var/lib/savoryx/backups/dev/snap.svrxbk",
		FileSizeBytes:  1024,
		SchemaVersion:  7,
		ChecksumSHA256: strings.Repeat("a", 64),
		DeviceHint:     "Pixel 8",
		CreatedAt:      time.Now().UTC(),
	}
	require.NoError(t, valid.Validate())

	tooSmall := *valid
	tooSmall.FileSizeBytes = 10
	assert.ErrorIs(t, tooSmall.Validate(), domain.ErrBackupTooLarge)

	tooLarge := *valid
	tooLarge.FileSizeBytes = domain.MaxBackupSizeBytes + 1
	assert.ErrorIs(t, tooLarge.Validate(), domain.ErrBackupTooLarge)

	badHash := *valid
	badHash.ChecksumSHA256 = "short"
	assert.ErrorIs(t, badHash.Validate(), domain.ErrInvalidInput)
}
