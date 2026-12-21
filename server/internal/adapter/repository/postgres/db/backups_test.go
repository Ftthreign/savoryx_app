package db_test

import (
	"encoding/json"
	"testing"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestBackupSnapshotModelAndQuerierCompatibility(t *testing.T) {
	var q db.Querier = &db.Queries{}
	assert.NotNil(t, q)

	snap := db.UserBackupSnapshot{
		FileName:       "savoryx_backup_20261221.svrxbk",
		StoragePath:    "/var/lib/savoryx/backups/dev/snap.svrxbk",
		FileSizeBytes:  65536,
		SchemaVersion:  7,
		ChecksumSha256: "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		DeviceHint:     "Pixel 8",
	}

	raw, err := json.Marshal(snap)
	require.NoError(t, err)
	assert.Contains(t, string(raw), `"file_name":"savoryx_backup_20261221.svrxbk"`)
	assert.Contains(t, string(raw), `"file_size_bytes":65536`)
	assert.Contains(t, string(raw), `"schema_version":7`)
}
