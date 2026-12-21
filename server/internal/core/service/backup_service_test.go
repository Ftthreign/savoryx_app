package service_test

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"slices"
	"sync"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/storage/localfs"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type inMemoryBackupRepo struct {
	mu           sync.Mutex
	snapshots    []*domain.BackupSnapshot
	lockCalls    int
	failOnCreate error
	clock        time.Time
}

func (r *inMemoryBackupRepo) LockDeviceForBackup(_ context.Context, _ domain.UUID) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.lockCalls++
	return nil
}

func (r *inMemoryBackupRepo) CreateSnapshot(_ context.Context, s *domain.BackupSnapshot) (*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.failOnCreate != nil {
		return nil, r.failOnCreate
	}
	r.clock = r.clock.Add(time.Second)
	copied := *s
	copied.CreatedAt = r.clock
	r.snapshots = append(r.snapshots, &copied)
	return &copied, nil
}

func (r *inMemoryBackupRepo) ListSnapshotsByDevice(_ context.Context, deviceID domain.UUID) ([]*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*domain.BackupSnapshot
	for _, s := range r.snapshots {
		if s.DeviceID == deviceID {
			copied := *s
			out = append(out, &copied)
		}
	}
	slices.SortFunc(out, func(a, b *domain.BackupSnapshot) int {
		return b.CreatedAt.Compare(a.CreatedAt)
	})
	return out, nil
}

func (r *inMemoryBackupRepo) GetOldestSnapshotsByDevice(_ context.Context, deviceID domain.UUID) ([]*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var out []*domain.BackupSnapshot
	for _, s := range r.snapshots {
		if s.DeviceID == deviceID {
			copied := *s
			out = append(out, &copied)
		}
	}
	slices.SortFunc(out, func(a, b *domain.BackupSnapshot) int {
		return a.CreatedAt.Compare(b.CreatedAt)
	})
	return out, nil
}

func (r *inMemoryBackupRepo) GetSnapshotByID(_ context.Context, deviceID, snapshotID domain.UUID) (*domain.BackupSnapshot, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	for _, s := range r.snapshots {
		if s.DeviceID == deviceID && s.ID == snapshotID {
			copied := *s
			return &copied, nil
		}
	}
	return nil, domain.ErrSnapshotNotFound
}

func (r *inMemoryBackupRepo) DeleteSnapshotByID(_ context.Context, deviceID, snapshotID domain.UUID) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	for i, s := range r.snapshots {
		if s.DeviceID == deviceID && s.ID == snapshotID {
			r.snapshots = append(r.snapshots[:i], r.snapshots[i+1:]...)
			return nil
		}
	}
	return domain.ErrSnapshotNotFound
}

type noopTxManager struct{}

func (noopTxManager) RunInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	return fn(ctx)
}

func makeEncryptedBlob(seed byte) []byte {
	buf := make([]byte, domain.BackupHeaderLength+64)
	copy(buf[:8], domain.BackupMagicHeader)
	buf[8] = domain.BackupFlagEncrypted
	for i := 9; i < len(buf); i++ {
		buf[i] = seed + byte(i)
	}
	return buf
}

func TestBackupService_RollingRetentionMax3AndOrphanCleanup(t *testing.T) {
	storage, err := localfs.NewBlobStorage(t.TempDir())
	require.NoError(t, err)

	repo := &inMemoryBackupRepo{
		clock: time.Date(2026, 12, 21, 15, 0, 0, 0, time.UTC),
	}
	svc := service.NewBackupService(repo, storage, noopTxManager{})
	ctx := context.Background()
	devID := domain.NewUUIDv7()

	// 1. Upload 5 encrypted snapshots sequentially -> only newest 3 must survive
	uploaded := make([]*domain.BackupSnapshot, 0, 5)
	for i := 1; i <= 5; i++ {
		snap, upErr := svc.UploadSnapshot(ctx, domain.BackupUploadInput{
			DeviceID:      devID,
			FileName:      fmt.Sprintf("snap_%d.svrxbk", i),
			SchemaVersion: 7,
			DeviceHint:    "Pixel 8",
			Content:       bytes.NewReader(makeEncryptedBlob(byte(i))),
		})
		require.NoError(t, upErr)
		uploaded = append(uploaded, snap)
	}

	assert.Equal(t, 5, repo.lockCalls, "pessimistic device lock must run on every upload")

	remaining, err := svc.ListSnapshots(ctx, devID)
	require.NoError(t, err)
	require.Len(t, remaining, 3)
	assert.Equal(t, "snap_5.svrxbk", remaining[0].FileName)
	assert.Equal(t, "snap_4.svrxbk", remaining[1].FileName)
	assert.Equal(t, "snap_3.svrxbk", remaining[2].FileName)

	// Oldest 2 physical files must be deleted from VPS disk
	for _, evicted := range uploaded[:2] {
		exists, statErr := storage.Exists(ctx, devID, evicted.ID)
		require.NoError(t, statErr)
		assert.False(t, exists, "evicted snapshot %s must be unlinked from disk", evicted.FileName)
	}
	// Newest 3 physical files must remain readable
	for _, kept := range uploaded[2:] {
		exists, statErr := storage.Exists(ctx, devID, kept.ID)
		require.NoError(t, statErr)
		assert.True(t, exists)
	}

	// 2. Download newest snapshot and verify stream readability
	meta, rc, err := svc.DownloadSnapshot(ctx, devID, uploaded[4].ID)
	require.NoError(t, err)
	downloadedBytes, readErr := io.ReadAll(rc)
	require.NoError(t, rc.Close())
	require.NoError(t, readErr)
	assert.Equal(t, meta.FileSizeBytes, int64(len(downloadedBytes)))

	// 3. Delete snapshot removes both metadata and physical file
	require.NoError(t, svc.DeleteSnapshot(ctx, devID, uploaded[4].ID))
	exists, err := storage.Exists(ctx, devID, uploaded[4].ID)
	require.NoError(t, err)
	assert.False(t, exists)
}

func TestBackupService_UnencryptedRejectionAndOrphanRollback(t *testing.T) {
	storage, err := localfs.NewBlobStorage(t.TempDir())
	require.NoError(t, err)

	repo := &inMemoryBackupRepo{
		clock: time.Date(2026, 12, 21, 15, 0, 0, 0, time.UTC),
	}
	svc := service.NewBackupService(repo, storage, noopTxManager{})
	ctx := context.Background()
	devID := domain.NewUUIDv7()

	// Unencrypted (0x00) rejected immediately before DB lock
	plain := makeEncryptedBlob(1)
	plain[8] = domain.BackupFlagPlain
	_, err = svc.UploadSnapshot(ctx, domain.BackupUploadInput{
		DeviceID:      devID,
		FileName:      "plain.svrxbk",
		SchemaVersion: 7,
		Content:       bytes.NewReader(plain),
	})
	assert.ErrorIs(t, err, domain.ErrCloudRequiresEncryption)
	assert.Zero(t, repo.lockCalls)

	// DB failure cleans up orphan physical blob
	repo.failOnCreate = errors.New("simulated db error")
	_, err = svc.UploadSnapshot(ctx, domain.BackupUploadInput{
		DeviceID:      devID,
		FileName:      "rollback.svrxbk",
		SchemaVersion: 7,
		Content:       bytes.NewReader(makeEncryptedBlob(2)),
	})
	assert.Error(t, err)
	list, err := svc.ListSnapshots(ctx, devID)
	require.NoError(t, err)
	assert.Empty(t, list)
}
