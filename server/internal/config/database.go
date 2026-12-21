package config

import (
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Default production pgxpool parameters tuned for 1,000 req/s sustained load.
const (
	DefaultDBMaxConns          int32         = 50
	DefaultDBMinConns          int32         = 10
	DefaultDBMaxConnLifetime   time.Duration = 1 * time.Hour
	DefaultDBMaxConnIdleTime   time.Duration = 30 * time.Minute
	DefaultDBHealthCheckPeriod time.Duration = 1 * time.Minute
	DefaultDBConnectTimeout    time.Duration = 5 * time.Second
)

// DatabasePoolConfig holds validated pgxpool connection sizing and lifecycle settings.
type DatabasePoolConfig struct {
	MaxConns          int32
	MinConns          int32
	MaxConnLifetime   time.Duration
	MaxConnIdleTime   time.Duration
	HealthCheckPeriod time.Duration
	ConnectTimeout    time.Duration
}

// DefaultDatabasePoolConfig returns the Sprint 8 tuned production pool configuration.
func DefaultDatabasePoolConfig() DatabasePoolConfig {
	return DatabasePoolConfig{
		MaxConns:          DefaultDBMaxConns,
		MinConns:          DefaultDBMinConns,
		MaxConnLifetime:   DefaultDBMaxConnLifetime,
		MaxConnIdleTime:   DefaultDBMaxConnIdleTime,
		HealthCheckPeriod: DefaultDBHealthCheckPeriod,
		ConnectTimeout:    DefaultDBConnectTimeout,
	}
}

// Validate checks that pool sizing and durations are internally consistent.
func (c DatabasePoolConfig) Validate() error {
	if c.MaxConns < 1 {
		return fmt.Errorf("db pool max_conns must be >= 1, got %d", c.MaxConns)
	}
	if c.MinConns < 0 {
		return fmt.Errorf("db pool min_conns must be >= 0, got %d", c.MinConns)
	}
	if c.MinConns > c.MaxConns {
		return fmt.Errorf("db pool min_conns (%d) cannot exceed max_conns (%d)", c.MinConns, c.MaxConns)
	}
	if c.MaxConnLifetime <= 0 {
		return errors.New("db pool max_conn_lifetime must be > 0")
	}
	if c.MaxConnIdleTime <= 0 {
		return errors.New("db pool max_conn_idle_time must be > 0")
	}
	if c.HealthCheckPeriod <= 0 {
		return errors.New("db pool health_check_period must be > 0")
	}
	if c.ConnectTimeout <= 0 {
		return errors.New("db pool connect_timeout must be > 0")
	}
	return nil
}

// Apply validates c and writes its parameters onto a parsed pgxpool.Config.
func (c DatabasePoolConfig) Apply(pgCfg *pgxpool.Config) error {
	if pgCfg == nil {
		return errors.New("pgxpool.Config must not be nil")
	}
	if err := c.Validate(); err != nil {
		return err
	}
	pgCfg.MaxConns = c.MaxConns
	pgCfg.MinConns = c.MinConns
	pgCfg.MaxConnLifetime = c.MaxConnLifetime
	pgCfg.MaxConnIdleTime = c.MaxConnIdleTime
	pgCfg.HealthCheckPeriod = c.HealthCheckPeriod
	if pgCfg.ConnConfig != nil {
		pgCfg.ConnConfig.ConnectTimeout = c.ConnectTimeout
	}
	return nil
}
