-- ==============================================================================
-- Migration: 000009_create_debts_and_budgets.up.sql
-- Description: Create debts and rolling budgets tables with NUMERIC(15,2) precision
-- Guidelines: AGENTS.md & Sprint 6 Task #85 (Deterministic Math & Tombstone Sync)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS debts (
    id UUID PRIMARY KEY,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    account_id UUID NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    transaction_id UUID NULL REFERENCES transactions(id) ON DELETE RESTRICT,
    person_name VARCHAR(100) NOT NULL CHECK (char_length(trim(person_name)) > 0),
    type VARCHAR(10) NOT NULL CHECK (type IN ('LENT', 'BORROWED')),
    total_amount NUMERIC(15, 2) NOT NULL CHECK (total_amount > 0),
    remaining_amount NUMERIC(15, 2) NOT NULL CHECK (remaining_amount >= 0 AND remaining_amount <= total_amount),
    due_date DATE NULL,
    notes TEXT NOT NULL DEFAULT '',
    is_settled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMPTZ(6) NULL
);

CREATE INDEX IF NOT EXISTS idx_debts_device_settled
    ON debts(device_id, is_settled, due_date)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_debts_server_updated_at
    ON debts(server_updated_at ASC, id ASC);

CREATE TABLE IF NOT EXISTS budgets (
    id UUID PRIMARY KEY,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE RESTRICT,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    period VARCHAR(7) NOT NULL CHECK (period ~ '^\d{4}-(0[1-9]|1[0-2])$'),
    allocated_amount NUMERIC(15, 2) NOT NULL CHECK (allocated_amount >= 0),
    spent_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00 CHECK (spent_amount >= 0),
    rollover_amount NUMERIC(15, 2) NOT NULL DEFAULT 0.00,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    server_updated_at TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMPTZ(6) NULL
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_budgets_device_period_category
    ON budgets(device_id, period, category_id)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_budgets_device_period
    ON budgets(device_id, period)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_budgets_server_updated_at
    ON budgets(server_updated_at ASC, id ASC);
