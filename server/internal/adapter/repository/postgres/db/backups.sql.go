// Structured pgx/v5 queries corresponding to server/db/queries/backups.sql.
// Compatible with sqlc v1.27.0 output conventions.

package db

import (
	"context"

	"github.com/jackc/pgx/v5/pgtype"
)

const createBackupSnapshot = `-- name: CreateBackupSnapshot :one
INSERT INTO user_backup_snapshots (
    id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, CURRENT_TIMESTAMP
)
RETURNING id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
`

type CreateBackupSnapshotParams struct {
	ID             pgtype.UUID `json:"id"`
	DeviceID       pgtype.UUID `json:"device_id"`
	FileName       string      `json:"file_name"`
	StoragePath    string      `json:"storage_path"`
	FileSizeBytes  int64       `json:"file_size_bytes"`
	SchemaVersion  int32       `json:"schema_version"`
	ChecksumSha256 string      `json:"checksum_sha256"`
	DeviceHint     string      `json:"device_hint"`
}

func (q *Queries) CreateBackupSnapshot(ctx context.Context, arg CreateBackupSnapshotParams) (UserBackupSnapshot, error) {
	row := q.db.QueryRow(ctx, createBackupSnapshot,
		arg.ID,
		arg.DeviceID,
		arg.FileName,
		arg.StoragePath,
		arg.FileSizeBytes,
		arg.SchemaVersion,
		arg.ChecksumSha256,
		arg.DeviceHint,
	)
	var i UserBackupSnapshot
	err := row.Scan(
		&i.ID,
		&i.DeviceID,
		&i.FileName,
		&i.StoragePath,
		&i.FileSizeBytes,
		&i.SchemaVersion,
		&i.ChecksumSha256,
		&i.DeviceHint,
		&i.CreatedAt,
	)
	return i, err
}

const deleteBackupSnapshotByID = `-- name: DeleteBackupSnapshotByID :execrows
DELETE FROM user_backup_snapshots
WHERE id = $1 AND device_id = $2
`

type DeleteBackupSnapshotByIDParams struct {
	ID       pgtype.UUID `json:"id"`
	DeviceID pgtype.UUID `json:"device_id"`
}

func (q *Queries) DeleteBackupSnapshotByID(ctx context.Context, arg DeleteBackupSnapshotByIDParams) (int64, error) {
	result, err := q.db.Exec(ctx, deleteBackupSnapshotByID, arg.ID, arg.DeviceID)
	if err != nil {
		return 0, err
	}
	return result.RowsAffected(), nil
}

const getBackupSnapshotByID = `-- name: GetBackupSnapshotByID :one
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE id = $1 AND device_id = $2
LIMIT 1
`

type GetBackupSnapshotByIDParams struct {
	ID       pgtype.UUID `json:"id"`
	DeviceID pgtype.UUID `json:"device_id"`
}

func (q *Queries) GetBackupSnapshotByID(ctx context.Context, arg GetBackupSnapshotByIDParams) (UserBackupSnapshot, error) {
	row := q.db.QueryRow(ctx, getBackupSnapshotByID, arg.ID, arg.DeviceID)
	var i UserBackupSnapshot
	err := row.Scan(
		&i.ID,
		&i.DeviceID,
		&i.FileName,
		&i.StoragePath,
		&i.FileSizeBytes,
		&i.SchemaVersion,
		&i.ChecksumSha256,
		&i.DeviceHint,
		&i.CreatedAt,
	)
	return i, err
}

const getOldestBackupSnapshotsByDeviceID = `-- name: GetOldestBackupSnapshotsByDeviceID :many
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE device_id = $1
ORDER BY created_at ASC
`

func (q *Queries) GetOldestBackupSnapshotsByDeviceID(ctx context.Context, deviceID pgtype.UUID) ([]UserBackupSnapshot, error) {
	rows, err := q.db.Query(ctx, getOldestBackupSnapshotsByDeviceID, deviceID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var items []UserBackupSnapshot
	for rows.Next() {
		var i UserBackupSnapshot
		if err := rows.Scan(
			&i.ID,
			&i.DeviceID,
			&i.FileName,
			&i.StoragePath,
			&i.FileSizeBytes,
			&i.SchemaVersion,
			&i.ChecksumSha256,
			&i.DeviceHint,
			&i.CreatedAt,
		); err != nil {
			return nil, err
		}
		items = append(items, i)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return items, nil
}

const listBackupSnapshotsByDeviceID = `-- name: ListBackupSnapshotsByDeviceID :many
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE device_id = $1
ORDER BY created_at DESC
`

func (q *Queries) ListBackupSnapshotsByDeviceID(ctx context.Context, deviceID pgtype.UUID) ([]UserBackupSnapshot, error) {
	rows, err := q.db.Query(ctx, listBackupSnapshotsByDeviceID, deviceID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var items []UserBackupSnapshot
	for rows.Next() {
		var i UserBackupSnapshot
		if err := rows.Scan(
			&i.ID,
			&i.DeviceID,
			&i.FileName,
			&i.StoragePath,
			&i.FileSizeBytes,
			&i.SchemaVersion,
			&i.ChecksumSha256,
			&i.DeviceHint,
			&i.CreatedAt,
		); err != nil {
			return nil, err
		}
		items = append(items, i)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	return items, nil
}

const lockDeviceForBackup = `-- name: LockDeviceForBackup :one
SELECT id
FROM devices
WHERE id = $1 AND revoked_at IS NULL
FOR UPDATE
`

func (q *Queries) LockDeviceForBackup(ctx context.Context, id pgtype.UUID) (pgtype.UUID, error) {
	row := q.db.QueryRow(ctx, lockDeviceForBackup, id)
	var lockedID pgtype.UUID
	err := row.Scan(&lockedID)
	return lockedID, err
}
