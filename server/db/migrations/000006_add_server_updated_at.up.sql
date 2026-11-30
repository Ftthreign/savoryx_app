-- ==============================================================================
-- Migration: 000006_add_server_updated_at.up.sql
-- Description: Monotonic server_updated_at cursor for delta pull reliability
-- ==============================================================================

ALTER TABLE accounts
    ADD COLUMN IF NOT EXISTS server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE categories
    ADD COLUMN IF NOT EXISTS server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE transactions
    ADD COLUMN IF NOT EXISTS server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP;

UPDATE accounts SET server_updated_at = COALESCE(updated_at, CURRENT_TIMESTAMP);
UPDATE categories SET server_updated_at = COALESCE(updated_at, CURRENT_TIMESTAMP);
UPDATE transactions SET server_updated_at = COALESCE(updated_at, CURRENT_TIMESTAMP);

CREATE INDEX IF NOT EXISTS idx_accounts_server_updated_at
    ON accounts (server_updated_at ASC, id ASC);

CREATE INDEX IF NOT EXISTS idx_categories_server_updated_at
    ON categories (server_updated_at ASC, id ASC);

CREATE INDEX IF NOT EXISTS idx_transactions_server_updated_at
    ON transactions (server_updated_at ASC, id ASC);
