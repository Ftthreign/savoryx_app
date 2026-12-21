package migration_test

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestMigration000011_BackupSnapshotsDDL(t *testing.T) {
	upPath := filepath.Join("..", "..", "db", "migrations", "000011_create_backup_snapshots.up.sql")
	downPath := filepath.Join("..", "..", "db", "migrations", "000011_create_backup_snapshots.down.sql")

	upBytes, err := os.ReadFile(upPath)
	require.NoError(t, err, "000011 up migration must exist")
	downBytes, err := os.ReadFile(downPath)
	require.NoError(t, err, "000011 down migration must exist")

	upSQL := string(upBytes)
	downSQL := string(downBytes)

	// Verify table, columns, FK, CHECK constraints (54..10485760), and composite index.
	for _, expected := range []string{
		"CREATE TABLE IF NOT EXISTS user_backup_snapshots",
		"device_id UUID NOT NULL REFERENCES devices(id)",
		"file_name VARCHAR(255) NOT NULL",
		"storage_path TEXT NOT NULL",
		"file_size_bytes BIGINT NOT NULL",
		"file_size_bytes >= 54 AND file_size_bytes <= 10485760",
		"schema_version INTEGER NOT NULL",
		"checksum_sha256 CHAR(64) NOT NULL",
		"device_hint VARCHAR(128) NOT NULL",
		"created_at TIMESTAMPTZ NOT NULL",
		"CREATE INDEX IF NOT EXISTS idx_backup_snapshots_device_created",
		"ON user_backup_snapshots (device_id, created_at DESC)",
	} {
		assert.Contains(t, upSQL, expected)
	}

	assert.Contains(t, downSQL, "DROP INDEX IF EXISTS idx_backup_snapshots_device_created")
	assert.Contains(t, downSQL, "DROP TABLE IF EXISTS user_backup_snapshots")

	// Optional live PostgreSQL round-trip when TEST_DATABASE_URL is configured.
	dbURL := strings.TrimSpace(os.Getenv("TEST_DATABASE_URL"))
	if dbURL == "" {
		return
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	pool, err := pgxpool.New(ctx, dbURL)
	require.NoError(t, err)
	defer pool.Close()

	_, err = pool.Exec(ctx, upSQL)
	require.NoError(t, err, "up migration should execute cleanly")
	_, err = pool.Exec(ctx, downSQL)
	require.NoError(t, err, "down migration should roll back cleanly")
	_, err = pool.Exec(ctx, upSQL)
	require.NoError(t, err, "re-applying up migration should succeed idempotently")
}
