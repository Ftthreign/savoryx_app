-- name: CreateDebt :one
INSERT INTO debts (
    id,
    device_id,
    account_id,
    transaction_id,
    person_name,
    type,
    total_amount,
    remaining_amount,
    due_date,
    notes,
    is_settled,
    created_at,
    updated_at,
    server_updated_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
)
RETURNING id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at;

-- name: GetDebtByID :one
SELECT id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at
FROM debts
WHERE id = $1 AND device_id = $2 AND deleted_at IS NULL
LIMIT 1;

-- name: GetDebtByIDForUpdate :one
SELECT id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at
FROM debts
WHERE id = $1 AND device_id = $2 AND deleted_at IS NULL
LIMIT 1
FOR UPDATE;

-- name: ListDebtsByDeviceID :many
SELECT id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at
FROM debts
WHERE device_id = $1
  AND deleted_at IS NULL
  AND (sqlc.narg('type_filter')::VARCHAR IS NULL OR type = sqlc.narg('type_filter'))
  AND (sqlc.arg('include_settled')::BOOLEAN OR is_settled = FALSE)
ORDER BY is_settled ASC, due_date ASC NULLS LAST, created_at DESC, id DESC
LIMIT sqlc.arg('limit_rows') OFFSET sqlc.arg('offset_rows');

-- name: CountDebtsByDeviceID :one
SELECT COUNT(*)::INT
FROM debts
WHERE device_id = $1
  AND deleted_at IS NULL
  AND (sqlc.narg('type_filter')::VARCHAR IS NULL OR type = sqlc.narg('type_filter'))
  AND (sqlc.arg('include_settled')::BOOLEAN OR is_settled = FALSE);

-- name: UpdateDebtSettlement :one
UPDATE debts
SET remaining_amount = $3,
    is_settled = $4,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND device_id = $2 AND deleted_at IS NULL
RETURNING id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at;

-- name: SoftDeleteDebt :execrows
UPDATE debts
SET deleted_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE id = $1 AND device_id = $2 AND deleted_at IS NULL;

-- name: ListDebtsUpdatedAfter :many
SELECT id, device_id, account_id, transaction_id, person_name, type, total_amount, remaining_amount, due_date, notes, is_settled, created_at, updated_at, deleted_at, server_updated_at
FROM debts
WHERE device_id = $1 AND server_updated_at > $2
ORDER BY server_updated_at ASC, id ASC;
