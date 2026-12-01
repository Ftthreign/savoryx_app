-- name: CreateVault :one
INSERT INTO vaults (
    id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, server_updated_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
)
RETURNING id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, deleted_at, server_updated_at;

-- name: GetVaultByID :one
SELECT id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, deleted_at, server_updated_at
FROM vaults
WHERE id = $1 AND deleted_at IS NULL
LIMIT 1;

-- name: GetVaultByIDForUpdate :one
SELECT id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, deleted_at, server_updated_at
FROM vaults
WHERE id = $1 AND deleted_at IS NULL
LIMIT 1
FOR UPDATE;

-- name: ListVaultsByAccountID :many
SELECT id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, deleted_at, server_updated_at
FROM vaults
WHERE account_id = $1 AND deleted_at IS NULL
ORDER BY created_at ASC, id ASC
LIMIT $2 OFFSET $3;

-- name: CountVaultsByAccountID :one
SELECT COUNT(*)::INT
FROM vaults
WHERE account_id = $1 AND deleted_at IS NULL;

-- name: UpdateVaultBalance :one
UPDATE vaults
SET current_balance = $2,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND deleted_at IS NULL
RETURNING id, device_id, account_id, name, target_amount, current_balance, target_date, icon, color_hex, is_locked, created_at, updated_at, deleted_at, server_updated_at;

-- name: GetTotalVaultsBalanceByAccountID :one
SELECT COALESCE(SUM(current_balance), 0)::NUMERIC(15, 2) AS total_balance
FROM vaults
WHERE account_id = $1 AND deleted_at IS NULL;

-- name: SoftDeleteVault :execrows
UPDATE vaults
SET deleted_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND deleted_at IS NULL;
