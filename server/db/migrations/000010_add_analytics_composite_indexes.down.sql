-- ==============================================================================
-- Migration: 000010_add_analytics_composite_indexes.down.sql
-- Description: Revert analytics composite covering indexes
-- Guidelines: AGENTS.md & Sprint 7 Task #101
-- ==============================================================================

DROP INDEX IF EXISTS idx_categories_active_wants;
DROP INDEX IF EXISTS idx_transactions_analytics_date_type;
DROP INDEX IF EXISTS idx_transactions_analytics_type_date_cat;
