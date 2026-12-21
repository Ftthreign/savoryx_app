package config_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/config"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestDefaultDatabasePoolConfig_AppliesToPgxPool(t *testing.T) {
	poolCfg := config.DefaultDatabasePoolConfig()
	require.NoError(t, poolCfg.Validate())

	assert.Equal(t, int32(50), poolCfg.MaxConns)
	assert.Equal(t, int32(10), poolCfg.MinConns)
	assert.Equal(t, 1*time.Hour, poolCfg.MaxConnLifetime)
	assert.Equal(t, 30*time.Minute, poolCfg.MaxConnIdleTime)
	assert.Equal(t, 1*time.Minute, poolCfg.HealthCheckPeriod)

	pgCfg, err := pgxpool.ParseConfig("postgres://user:pass@localhost:5432/savoryx")
	require.NoError(t, err)
	require.NoError(t, poolCfg.Apply(pgCfg))

	assert.Equal(t, int32(50), pgCfg.MaxConns)
	assert.Equal(t, int32(10), pgCfg.MinConns)
	assert.Equal(t, 1*time.Hour, pgCfg.MaxConnLifetime)
	assert.Equal(t, 30*time.Minute, pgCfg.MaxConnIdleTime)
	assert.Equal(t, 5*time.Second, pgCfg.ConnConfig.ConnectTimeout)
}

func TestDatabasePoolConfig_ValidationErrors(t *testing.T) {
	cases := []struct {
		name string
		mod  func(*config.DatabasePoolConfig)
	}{
		{
			name: "zero max conns",
			mod:  func(c *config.DatabasePoolConfig) { c.MaxConns = 0 },
		},
		{
			name: "negative min conns",
			mod:  func(c *config.DatabasePoolConfig) { c.MinConns = -1 },
		},
		{
			name: "min exceeds max",
			mod:  func(c *config.DatabasePoolConfig) { c.MaxConns = 10; c.MinConns = 15 },
		},
		{
			name: "zero lifetime",
			mod:  func(c *config.DatabasePoolConfig) { c.MaxConnLifetime = 0 },
		},
		{
			name: "zero idle time",
			mod:  func(c *config.DatabasePoolConfig) { c.MaxConnIdleTime = 0 },
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			cfg := config.DefaultDatabasePoolConfig()
			tc.mod(&cfg)
			assert.Error(t, cfg.Validate())
		})
	}
}
