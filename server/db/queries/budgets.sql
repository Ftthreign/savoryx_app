-- name: CreateOrUpdateBudget :one
INSERT INTO budgets (
    id,
    device_id,
    category_id,
    period,
    allocated_amount,
    spent_amount,
    rollover_amount,
    is_active,
    created_at,
    updated_at,
    server_updated_at
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
)
ON CONFLICT (device_id, period, category_id) WHERE deleted_at IS NULL
DO UPDATE SET
    allocated_amount = EXCLUDED.allocated_amount,
    is_active = EXCLUDED.is_active,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
RETURNING id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at;

-- name: GetBudgetByPeriodAndCategory :one
SELECT id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at
FROM budgets
WHERE device_id = $1
  AND period = $2
  AND category_id = $3
  AND deleted_at IS NULL
LIMIT 1;

-- name: ListBudgetsByPeriod :many
SELECT id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at
FROM budgets
WHERE device_id = $1
  AND period = $2
  AND is_active = TRUE
  AND deleted_at IS NULL
ORDER BY created_at ASC, id ASC;

-- name: ListBudgetsByPeriodForUpdate :many
SELECT id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at
FROM budgets
WHERE device_id = $1
  AND period = $2
  AND is_active = TRUE
  AND deleted_at IS NULL
ORDER BY created_at ASC, id ASC
FOR UPDATE;

-- name: ListActiveDeviceIDsWithBudgetsForPeriod :many
SELECT DISTINCT device_id
FROM budgets
WHERE period = $1
  AND is_active = TRUE
  AND deleted_at IS NULL;

-- name: UpdateBudgetRollover :one
UPDATE budgets
SET rollover_amount = $3,
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE id = $1
  AND device_id = $2
  AND deleted_at IS NULL
RETURNING id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at;

-- name: AddBudgetSpentAmount :one
UPDATE budgets
SET spent_amount = GREATEST(0, spent_amount + $4),
    updated_at = CURRENT_TIMESTAMP,
    server_updated_at = CURRENT_TIMESTAMP
WHERE device_id = $1
  AND period = $2
  AND category_id = $3
  AND deleted_at IS NULL
RETURNING id, device_id, category_id, period, allocated_amount, spent_amount, rollover_amount, is_active, created_at, updated_at, deleted_at, server_updated_at;

-- name: CalculatePeriodSpending :many
SELECT category_id, COALESCE(SUM(base_amount), 0)::NUMERIC(15, 2) AS total_spent
FROM transactions
WHERE deleted_at IS NULL
  AND type = 'EXPENSE'
  AND category_id IS NOT NULL
  AND transaction_date >= sqlc.arg('start_inclusive')::TIMESTAMPTZ
  AND transaction_date < sqlc.arg('end_exclusive')::TIMESTAMPTZ
GROUP BY category_id;
