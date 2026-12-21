-- ==============================================================================
-- Migration: 000011_create_backup_snapshots.up.sql
-- Description: Cloud Vault encrypted .svrxbk snapshot metadata & integrity checks
-- Guidelines: Sprint 9 BE-1 (Task #142) & AGENTS.md
-- ==============================================================================

CREATE TABLE IF NOT EXISTS user_backup_snapshots (
    id UUID PRIMARY KEY,
    device_id UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    storage_path TEXT NOT NULL,
    file_size_bytes BIGINT NOT NULL
        CONSTRAINT chk_backup_file_size CHECK (file_size_bytes >= 54 AND file_size_bytes <= 10485760),
    schema_version INTEGER NOT NULL
        CONSTRAINT chk_backup_schema_version CHECK (schema_version >= 1),
    checksum_sha256 CHAR(64) NOT NULL
        CONSTRAINT chk_backup_sha256_len CHECK (char_length(checksum_sha256) = 64),
    device_hint VARCHAR(128) NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_backup_snapshots_device_created
    ON user_backup_snapshots (device_id, created_at DESC);
