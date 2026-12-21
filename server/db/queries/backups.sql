-- name: CreateBackupSnapshot :one
INSERT INTO user_backup_snapshots (
    id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, CURRENT_TIMESTAMP
)
RETURNING id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at;

-- name: ListBackupSnapshotsByDeviceID :many
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE device_id = $1
ORDER BY created_at DESC;

-- name: GetBackupSnapshotByID :one
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE id = $1 AND device_id = $2
LIMIT 1;

-- name: DeleteBackupSnapshotByID :execrows
DELETE FROM user_backup_snapshots
WHERE id = $1 AND device_id = $2;

-- name: GetOldestBackupSnapshotsByDeviceID :many
SELECT id, device_id, file_name, storage_path, file_size_bytes, schema_version, checksum_sha256, device_hint, created_at
FROM user_backup_snapshots
WHERE device_id = $1
ORDER BY created_at ASC;

-- name: LockDeviceForBackup :one
SELECT id
FROM devices
WHERE id = $1 AND revoked_at IS NULL
FOR UPDATE;
