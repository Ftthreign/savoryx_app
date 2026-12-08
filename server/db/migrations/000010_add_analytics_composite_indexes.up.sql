-- ==============================================================================
-- Migration: 000010_add_analytics_composite_indexes.up.sql
-- Description: Add partial covering composite indexes for sub-25ms multi-month analytics
-- Guidelines: AGENTS.md & Sprint 7 Task #101 (PostgreSQL Index-Only Scan Optimization)
-- ==============================================================================

CREATE INDEX IF NOT EXISTS idx_transactions_analytics_type_date_cat
    ON transactions (type, transaction_date DESC, category_id)
    INCLUDE (base_amount)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_transactions_analytics_date_type
    ON transactions (transaction_date DESC, type)
    INCLUDE (base_amount)
    WHERE deleted_at IS NULL AND type IN ('INCOME', 'EXPENSE');

CREATE INDEX IF NOT EXISTS idx_categories_active_wants
    ON categories (id, is_wants)
    INCLUDE (name, icon, color)
    WHERE deleted_at IS NULL;
