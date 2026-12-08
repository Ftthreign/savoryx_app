-- ==============================================================================
-- Migration: 000009_create_debts_and_budgets.down.sql
-- Description: Drop budgets and debts tables along with their indexes
-- ==============================================================================

DROP INDEX IF EXISTS idx_budgets_server_updated_at;
DROP INDEX IF EXISTS idx_budgets_device_period;
DROP INDEX IF EXISTS idx_budgets_device_period_category;
DROP TABLE IF EXISTS budgets;

DROP INDEX IF EXISTS idx_debts_server_updated_at;
DROP INDEX IF EXISTS idx_debts_device_settled;
DROP TABLE IF EXISTS debts;
