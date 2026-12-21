package postgres

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
)

// BackupRepository implements port.BackupRepository backed by pgxpool and
// propagates active pgx.Tx transactions injected by TxManager.
type BackupRepository struct {
	database *DB
}

// NewBackupRepository creates a PostgreSQL BackupRepository adapter.
func NewBackupRepository(d *DB) *BackupRepository {
	return &BackupRepository{database: d}
}

func (r *BackupRepository) queriesFor(ctx context.Context) (*db.Queries, error) {
	if tx := ExtractTx(ctx); tx != nil {
		return db.New(tx), nil
	}
	if r == nil || r.database == nil || r.database.Pool == nil {
		return nil, fmt.Errorf("%w: postgres pool is uninitialized", domain.ErrDatabaseUnavailable)
	}
	return db.New(r.database.Pool), nil
}

func (r *BackupRepository) LockDeviceForBackup(ctx context.Context, deviceID domain.UUID) error {
	q, err := r.queriesFor(ctx)
	if err != nil {
		return err
	}

	_, err = q.LockDeviceForBackup(ctx, pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return fmt.Errorf("failed to lock device for backup: %w", domain.ErrDeviceNotFound)
		}
		return fmt.Errorf("failed to lock device row for backup: %w", err)
	}
	return nil
}

func (r *BackupRepository) CreateSnapshot(
	ctx context.Context,
	snapshot *domain.BackupSnapshot,
) (*domain.BackupSnapshot, error) {
	if err := snapshot.Validate(); err != nil {
		return nil, err
	}
	q, err := r.queriesFor(ctx)
	if err != nil {
		return nil, err
	}

	row, err := q.CreateBackupSnapshot(ctx, db.CreateBackupSnapshotParams{
		ID:             pgtype.UUID{Bytes: snapshot.ID.Bytes(), Valid: true},
		DeviceID:       pgtype.UUID{Bytes: snapshot.DeviceID.Bytes(), Valid: true},
		FileName:       snapshot.FileName,
		StoragePath:    snapshot.StoragePath,
		FileSizeBytes:  snapshot.FileSizeBytes,
		SchemaVersion:  snapshot.SchemaVersion,
		ChecksumSha256: snapshot.ChecksumSHA256,
		DeviceHint:     snapshot.DeviceHint,
	})
	if err != nil {
		return nil, fmt.Errorf("failed to insert backup snapshot metadata: %w", err)
	}
	return toDomainBackupSnapshot(row), nil
}

func (r *BackupRepository) ListSnapshotsByDevice(
	ctx context.Context,
	deviceID domain.UUID,
) ([]*domain.BackupSnapshot, error) {
	q, err := r.queriesFor(ctx)
	if err != nil {
		return nil, err
	}

	rows, err := q.ListBackupSnapshotsByDeviceID(ctx, pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true})
	if err != nil {
		return nil, fmt.Errorf("failed to list backup snapshots: %w", err)
	}

	result := make([]*domain.BackupSnapshot, 0, len(rows))
	for _, row := range rows {
		result = append(result, toDomainBackupSnapshot(row))
	}
	return result, nil
}

func (r *BackupRepository) GetOldestSnapshotsByDevice(
	ctx context.Context,
	deviceID domain.UUID,
) ([]*domain.BackupSnapshot, error) {
	q, err := r.queriesFor(ctx)
	if err != nil {
		return nil, err
	}

	rows, err := q.GetOldestBackupSnapshotsByDeviceID(ctx, pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true})
	if err != nil {
		return nil, fmt.Errorf("failed to fetch oldest backup snapshots: %w", err)
	}

	result := make([]*domain.BackupSnapshot, 0, len(rows))
	for _, row := range rows {
		result = append(result, toDomainBackupSnapshot(row))
	}
	return result, nil
}

func (r *BackupRepository) GetSnapshotByID(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) (*domain.BackupSnapshot, error) {
	q, err := r.queriesFor(ctx)
	if err != nil {
		return nil, err
	}

	row, err := q.GetBackupSnapshotByID(ctx, db.GetBackupSnapshotByIDParams{
		ID:       pgtype.UUID{Bytes: snapshotID.Bytes(), Valid: true},
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, fmt.Errorf("failed to get backup snapshot: %w", domain.ErrSnapshotNotFound)
		}
		return nil, fmt.Errorf("failed to query backup snapshot by id: %w", err)
	}
	return toDomainBackupSnapshot(row), nil
}

func (r *BackupRepository) DeleteSnapshotByID(
	ctx context.Context,
	deviceID, snapshotID domain.UUID,
) error {
	q, err := r.queriesFor(ctx)
	if err != nil {
		return err
	}

	affected, err := q.DeleteBackupSnapshotByID(ctx, db.DeleteBackupSnapshotByIDParams{
		ID:       pgtype.UUID{Bytes: snapshotID.Bytes(), Valid: true},
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
	})
	if err != nil {
		return fmt.Errorf("failed to delete backup snapshot: %w", err)
	}
	if affected == 0 {
		return fmt.Errorf("failed to delete backup snapshot: %w", domain.ErrSnapshotNotFound)
	}
	return nil
}

func toDomainBackupSnapshot(row db.UserBackupSnapshot) *domain.BackupSnapshot {
	var createdAt time.Time
	if row.CreatedAt.Valid {
		createdAt = row.CreatedAt.Time.UTC()
	}
	return &domain.BackupSnapshot{
		ID:             domain.UUID(row.ID.Bytes),
		DeviceID:       domain.UUID(row.DeviceID.Bytes),
		FileName:       row.FileName,
		StoragePath:    row.StoragePath,
		FileSizeBytes:  row.FileSizeBytes,
		SchemaVersion:  row.SchemaVersion,
		ChecksumSHA256: row.ChecksumSha256,
		DeviceHint:     row.DeviceHint,
		CreatedAt:      createdAt,
	}
}

var _ port.BackupRepository = (*BackupRepository)(nil)
