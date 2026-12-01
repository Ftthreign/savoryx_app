-- name: CreateReconciliationLog :one
INSERT INTO reconciliation_logs (
    id, device_id, account_id, adjustment_transaction_id, previous_balance, physical_balance, difference, notes, reconciled_at, created_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, $9, CURRENT_TIMESTAMP
)
RETURNING id, device_id, account_id, adjustment_transaction_id, previous_balance, physical_balance, difference, notes, reconciled_at, created_at;

-- name: ListReconciliationLogsByAccount :many
SELECT id, device_id, account_id, adjustment_transaction_id, previous_balance, physical_balance, difference, notes, reconciled_at, created_at
FROM reconciliation_logs
WHERE account_id = $1
ORDER BY reconciled_at DESC, id DESC
LIMIT $2 OFFSET $3;

-- name: CountReconciliationLogsByAccount :one
SELECT COUNT(*)::INT
FROM reconciliation_logs
WHERE account_id = $1;
