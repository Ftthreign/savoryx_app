-- ==============================================================================
-- Migration: 000007_create_vaults_table.up.sql
-- Description: Create vaults table for Sinking Funds with non-negative balance constraint
-- Guidelines: AGENTS.md & Sprint 5 Task #69 (Deterministic Math & UUIDv7 support)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS vaults (
    id UUID PRIMARY KEY,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    account_id UUID NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    name VARCHAR(100) NOT NULL,
    target_amount NUMERIC(15, 2) NULL CHECK (target_amount IS NULL OR target_amount > 0),
    current_balance NUMERIC(15, 2) NOT NULL DEFAULT 0.00 CHECK (current_balance >= 0),
    target_date DATE NULL,
    icon VARCHAR(50) NOT NULL DEFAULT 'vault',
    color_hex VARCHAR(7) NOT NULL DEFAULT '#8DB355',
    is_locked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMPTZ(6) NULL
);

CREATE INDEX IF NOT EXISTS idx_vaults_account_device
    ON vaults(account_id, device_id)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_vaults_server_updated_at
    ON vaults(server_updated_at ASC, id ASC);
