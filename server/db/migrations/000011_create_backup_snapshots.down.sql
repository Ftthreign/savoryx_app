-- ==============================================================================
-- Migration: 000011_create_backup_snapshots.down.sql
-- Description: Rollback user_backup_snapshots table and composite index
-- ==============================================================================

DROP INDEX IF EXISTS idx_backup_snapshots_device_created;
DROP TABLE IF EXISTS user_backup_snapshots;
