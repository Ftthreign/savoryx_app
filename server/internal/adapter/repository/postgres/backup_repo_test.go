package postgres

import (
	"context"
	"strings"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/stretchr/testify/assert"
)

func TestBackupRepository_NilPoolReturnsDatabaseUnavailable(t *testing.T) {
	repo := NewBackupRepository(nil)
	ctx := context.Background()
	devID := domain.NewUUIDv7()
	snapID := domain.NewUUIDv7()

	assert.ErrorIs(t, repo.LockDeviceForBackup(ctx, devID), domain.ErrDatabaseUnavailable)

	_, err := repo.ListSnapshotsByDevice(ctx, devID)
	assert.ErrorIs(t, err, domain.ErrDatabaseUnavailable)

	_, err = repo.GetOldestSnapshotsByDevice(ctx, devID)
	assert.ErrorIs(t, err, domain.ErrDatabaseUnavailable)

	_, err = repo.GetSnapshotByID(ctx, devID, snapID)
	assert.ErrorIs(t, err, domain.ErrDatabaseUnavailable)

	assert.ErrorIs(t, repo.DeleteSnapshotByID(ctx, devID, snapID), domain.ErrDatabaseUnavailable)

	validSnap := &domain.BackupSnapshot{
		ID:             snapID,
		DeviceID:       devID,
		FileName:       "savoryx_backup.svrxbk",
		StoragePath:    "/var/lib/savoryx/backups/dev/snap.svrxbk",
		FileSizeBytes:  512,
		SchemaVersion:  7,
		ChecksumSHA256: strings.Repeat("b", 64),
		DeviceHint:     "Pixel 8",
	}
	_, err = repo.CreateSnapshot(ctx, validSnap)
	assert.ErrorIs(t, err, domain.ErrDatabaseUnavailable)

	// Invalid snapshot fails domain validation before touching DB
	_, err = repo.CreateSnapshot(ctx, &domain.BackupSnapshot{})
	assert.ErrorIs(t, err, domain.ErrInvalidInput)
}

func TestToDomainBackupSnapshot_MapsAllFields(t *testing.T) {
	id := domain.NewUUIDv7()
	devID := domain.NewUUIDv7()
	now := time.Date(2026, 12, 21, 15, 0, 0, 0, time.UTC)

	mapped := toDomainBackupSnapshot(db.UserBackupSnapshot{
		ID:             pgtype.UUID{Bytes: id.Bytes(), Valid: true},
		DeviceID:       pgtype.UUID{Bytes: devID.Bytes(), Valid: true},
		FileName:       "backup.svrxbk",
		StoragePath:    "/tmp/backup.svrxbk",
		FileSizeBytes:  4096,
		SchemaVersion:  7,
		ChecksumSha256: strings.Repeat("f", 64),
		DeviceHint:     "Pixel 8",
		CreatedAt:      pgtype.Timestamptz{Time: now, Valid: true},
	})

	assert.Equal(t, id, mapped.ID)
	assert.Equal(t, devID, mapped.DeviceID)
	assert.Equal(t, "backup.svrxbk", mapped.FileName)
	assert.Equal(t, int64(4096), mapped.FileSizeBytes)
	assert.Equal(t, int32(7), mapped.SchemaVersion)
	assert.Equal(t, now, mapped.CreatedAt)
}
