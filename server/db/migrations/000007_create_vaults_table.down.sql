-- ==============================================================================
-- Migration: 000007_create_vaults_table.down.sql
-- Description: Drop vaults table and its indexes
-- ==============================================================================

DROP INDEX IF EXISTS idx_vaults_server_updated_at;
DROP INDEX IF EXISTS idx_vaults_account_device;
DROP TABLE IF EXISTS vaults;
