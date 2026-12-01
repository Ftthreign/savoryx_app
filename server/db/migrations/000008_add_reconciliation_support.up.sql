-- ==============================================================================
-- Migration: 000008_add_reconciliation_support.up.sql
-- Description: Extend transaction_type enum and create reconciliation_logs audit table
-- Guidelines: AGENTS.md & Sprint 5 Task #69 (Immutable Ledger Audit Trail)
-- ==============================================================================

ALTER TYPE transaction_type ADD VALUE IF NOT EXISTS 'RECONCILIATION_ADJUSTMENT';

CREATE TABLE IF NOT EXISTS reconciliation_logs (
    id UUID PRIMARY KEY,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    account_id UUID NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    adjustment_transaction_id UUID NULL REFERENCES transactions(id) ON DELETE RESTRICT,
    previous_balance NUMERIC(15, 2) NOT NULL,
    physical_balance NUMERIC(15, 2) NOT NULL CHECK (physical_balance >= 0),
    difference NUMERIC(15, 2) NOT NULL,
    notes TEXT NOT NULL DEFAULT '',
    reconciled_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_reconciliation_logs_account_date
    ON reconciliation_logs(account_id, reconciled_at DESC);
