package service

import (
	"context"
	"fmt"
	"io"
	"strings"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

// BackupService orchestrates Zero-Knowledge Cloud Vault snapshot uploads,
// pessimistic-locked rolling retention (max 3 snapshots per device), downloads,
// and synchronized physical blob cleanup.
type BackupService struct {
	repo         port.BackupRepository
	blobStorage  port.BlobStoragePort
	txManager    port.TxManager
	maxRetention int
}

// NewBackupService constructs a BackupService with default 3-snapshot rolling retention.
func NewBackupService(
	repo port.BackupRepository,
	blobStorage port.BlobStoragePort,
	txManager port.TxManager,
) *BackupService {
	return &BackupService{
		repo:         repo,
		blobStorage:  blobStorage,
		txManager:    txManager,
		maxRetention: domain.MaxCloudSnapshotsPerDevice,
	}
}

func (s *BackupService) runInTx(ctx context.Context, fn func(context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

// UploadSnapshot validates and streams an encrypted .svrxbk archive to disk,
// persists its metadata under a pessimistic device row lock, and rotates out
// oldest snapshots beyond MaxCloudSnapshotsPerDevice (3).
func (s *BackupService) UploadSnapshot(
	ctx context.Context,
	input domain.BackupUploadInput,
) (*domain.BackupSnapshot, error) {
	if input.DeviceID.IsZero() {
		return nil, fmt.Errorf("%w: device_id is required", domain.ErrInvalidInput)
	}
	if input.SchemaVersion < 1 {
		return nil, fmt.Errorf("%w: schema_version must be >= 1", domain.ErrInvalidInput)
	}
	if input.Content == nil {
		return nil, fmt.Errorf("%w: backup stream content is required", domain.ErrInvalidInput)
	}

	fileName := strings.TrimSpace(input.FileName)
	if fileName == "" {
		fileName = "savoryx_backup.svrxbk"
	}
	deviceHint := strings.TrimSpace(input.DeviceHint)
	if deviceHint == "" {
		deviceHint = "Savoryx Device"
	}

	snapshotID := domain.NewUUIDv7()

	// 1. Stream-validate (SVRXBK01 + 0x01 + 10MB cap + SHA-256) and persist blob atomically.
	stored, err := s.blobStorage.SaveStream(ctx, input.DeviceID, snapshotID, input.Content)
	if err != nil {
		return nil, err
	}

	var created *domain.BackupSnapshot
	var evicted []*domain.BackupSnapshot

	// 2. Persist metadata & enforce rolling retention under pessimistic row lock.
	txErr := s.runInTx(ctx, func(txCtx context.Context) error {
		if err := s.repo.LockDeviceForBackup(txCtx, input.DeviceID); err != nil {
			return err
		}

		snap := &domain.BackupSnapshot{
			ID:             snapshotID,
			DeviceID:       input.DeviceID,
			FileName:       fileName,
			StoragePath:    stored.StoragePath,
			FileSizeBytes:  stored.FileSizeBytes,
			SchemaVersion:  input.SchemaVersion,
			ChecksumSHA256: stored.ChecksumSHA256,
			DeviceHint:     deviceHint,
		}

		var createErr error
		created, createErr = s.repo.CreateSnapshot(txCtx, snap)
		if createErr != nil {
			return createErr
		}

		allOldestFirst, listErr := s.repo.GetOldestSnapshotsByDevice(txCtx, input.DeviceID)
		if listErr != nil {
			return listErr
		}

		if len(allOldestFirst) > s.maxRetention {
			excess := len(allOldestFirst) - s.maxRetention
			for i := 0; i < excess; i++ {
				victim := allOldestFirst[i]
				if delErr := s.repo.DeleteSnapshotByID(txCtx, input.DeviceID, victim.ID); delErr != nil {
					return delErr
				}
				evicted = append(evicted, victim)
			}
		}

		return nil
	})

	if txErr != nil {
		// Orphan cleaner: remove newly written blob when DB transaction rolls back.
		_ = s.blobStorage.Delete(context.WithoutCancel(ctx), input.DeviceID, snapshotID)
		return nil, txErr
	}

	// 3. Synchronously unlink rotated-out physical files after DB commit.
	for _, old := range evicted {
		_ = s.blobStorage.Delete(ctx, input.DeviceID, old.ID)
	}

	return created, nil
}

// ListSnapshots returns all active Cloud Vault snapshots for deviceID (newest first).
func (s *BackupService) ListSnapshots(
	ctx context.Context,
	deviceID domain.UUID,
) ([]*domain.BackupSnapshot, error) {
	if deviceID.IsZero() {
		return nil, fmt.Errorf("%w: device_id is required", domain.ErrInvalidInput)
	}
	return s.repo.ListSnapshotsByDevice(ctx, deviceID)
}

// DownloadSnapshot retrieves snapshot metadata and opens its physical stream for download.
func (s *BackupService) DownloadSnapshot(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) (*domain.BackupSnapshot, io.ReadCloser, error) {
	if deviceID.IsZero() || snapshotID.IsZero() {
		return nil, nil, fmt.Errorf("%w: device_id and snapshot_id are required", domain.ErrInvalidInput)
	}

	snap, err := s.repo.GetSnapshotByID(ctx, deviceID, snapshotID)
	if err != nil {
		return nil, nil, err
	}

	rc, err := s.blobStorage.Open(ctx, deviceID, snapshotID)
	if err != nil {
		return nil, nil, err
	}
	return snap, rc, nil
}

// DeleteSnapshot removes both the PostgreSQL metadata record and physical blob.
func (s *BackupService) DeleteSnapshot(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) error {
	if deviceID.IsZero() || snapshotID.IsZero() {
		return fmt.Errorf("%w: device_id and snapshot_id are required", domain.ErrInvalidInput)
	}

	err := s.runInTx(ctx, func(txCtx context.Context) error {
		if lockErr := s.repo.LockDeviceForBackup(txCtx, deviceID); lockErr != nil {
			return lockErr
		}
		return s.repo.DeleteSnapshotByID(txCtx, deviceID, snapshotID)
	})
	if err != nil {
		return err
	}

	return s.blobStorage.Delete(ctx, deviceID, snapshotID)
}

var _ port.BackupService = (*BackupService)(nil)
