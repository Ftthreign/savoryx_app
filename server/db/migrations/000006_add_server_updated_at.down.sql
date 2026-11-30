-- ==============================================================================
-- Migration: 000006_add_server_updated_at.down.sql
-- Description: Rollback server_updated_at cursor columns and indexes
-- ==============================================================================

DROP INDEX IF EXISTS idx_transactions_server_updated_at;
DROP INDEX IF EXISTS idx_categories_server_updated_at;
DROP INDEX IF EXISTS idx_accounts_server_updated_at;

ALTER TABLE transactions DROP COLUMN IF EXISTS server_updated_at;
ALTER TABLE categories DROP COLUMN IF EXISTS server_updated_at;
ALTER TABLE accounts DROP COLUMN IF EXISTS server_updated_at;
