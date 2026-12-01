-- ==============================================================================
-- Migration: 000008_add_reconciliation_support.down.sql
-- Description: Drop reconciliation_logs audit table and index
-- Note: PostgreSQL does not support removing an enum value via ALTER TYPE;
--       'RECONCILIATION_ADJUSTMENT' remains in transaction_type on rollback.
-- ==============================================================================

DROP INDEX IF EXISTS idx_reconciliation_logs_account_date;
DROP TABLE IF EXISTS reconciliation_logs;
