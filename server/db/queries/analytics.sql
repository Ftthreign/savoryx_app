-- name: GetCategorySpendingBreakdown :many
SELECT
    t.category_id,
    COALESCE(c.name, 'Uncategorized')::VARCHAR(64) AS category_name,
    COALESCE(c.icon, 'circle')::VARCHAR(32) AS category_icon,
    COALESCE(c.color, '#9CA3AF')::VARCHAR(7) AS category_color,
    COALESCE(c.is_wants, FALSE)::BOOLEAN AS is_wants,
    COALESCE(SUM(t.base_amount), 0)::NUMERIC(19, 4) AS total_amount,
    COUNT(*)::BIGINT AS tx_count
FROM transactions t
LEFT JOIN categories c
    ON c.id = t.category_id
   AND c.deleted_at IS NULL
WHERE t.deleted_at IS NULL
  AND t.type = 'EXPENSE'
  AND t.transaction_date >= sqlc.arg('start_inclusive')::TIMESTAMPTZ
  AND t.transaction_date < sqlc.arg('end_exclusive')::TIMESTAMPTZ
GROUP BY t.category_id, c.name, c.icon, c.color, c.is_wants
ORDER BY total_amount DESC, category_name ASC;

-- name: GetMonthlyTrendAnalytics :many
SELECT
    date_trunc('month', t.transaction_date AT TIME ZONE 'UTC')::TIMESTAMPTZ AS month_start,
    COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS income_total,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS expense_total,
    COUNT(*)::BIGINT AS tx_count
FROM transactions t
WHERE t.deleted_at IS NULL
  AND t.type IN ('INCOME', 'EXPENSE')
  AND t.transaction_date >= sqlc.arg('start_inclusive')::TIMESTAMPTZ
  AND t.transaction_date < sqlc.arg('end_exclusive')::TIMESTAMPTZ
GROUP BY month_start
ORDER BY month_start ASC;

-- name: GetPeriodCashflowTotals :one
SELECT
    COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS income_total,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS expense_total,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' AND COALESCE(c.is_wants, FALSE) = FALSE THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS needs_expense_total,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' AND COALESCE(c.is_wants, FALSE) = TRUE THEN t.base_amount ELSE 0 END), 0)::NUMERIC(19, 4) AS wants_expense_total,
    COUNT(*)::BIGINT AS tx_count
FROM transactions t
LEFT JOIN categories c
    ON c.id = t.category_id
   AND c.deleted_at IS NULL
WHERE t.deleted_at IS NULL
  AND t.type IN ('INCOME', 'EXPENSE')
  AND t.transaction_date >= sqlc.arg('start_inclusive')::TIMESTAMPTZ
  AND t.transaction_date < sqlc.arg('end_exclusive')::TIMESTAMPTZ;

-- name: GetTotalActiveAccountBalance :one
SELECT COALESCE(SUM(balance), 0)::NUMERIC(19, 4) AS total_balance
FROM accounts
WHERE deleted_at IS NULL;
