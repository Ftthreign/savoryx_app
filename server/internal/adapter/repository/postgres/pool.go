package postgres

import (
	"context"
	"fmt"

	"github.com/ftthreign/savoryx_app/server/internal/config"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/samber/oops"
)

type DB struct {
	Pool *pgxpool.Pool
}

// NewDB initializes the PostgreSQL pool using the tuned production defaults
// (MaxConns=50, MinConns=10, MaxConnLifetime=1h, MaxConnIdleTime=30m).
func NewDB(ctx context.Context, databaseURL string) (*DB, error) {
	return NewDBWithConfig(ctx, databaseURL, config.DefaultDatabasePoolConfig())
}

// NewDBWithConfig initializes the PostgreSQL pool with explicit pool tuning.
func NewDBWithConfig(ctx context.Context, databaseURL string, poolCfg config.DatabasePoolConfig) (*DB, error) {
	pgCfg, err := pgxpool.ParseConfig(databaseURL)
	if err != nil {
		return nil, oops.
			Code("ERR_DATABASE_CONFIG").
			In("postgres_pool").
			Wrapf(err, "invalid postgres database url")
	}

	if err := poolCfg.Apply(pgCfg); err != nil {
		return nil, oops.
			Code("ERR_DATABASE_POOL_CONFIG").
			In("postgres_pool").
			Wrapf(err, "invalid pgxpool configuration")
	}

	pool, err := pgxpool.NewWithConfig(ctx, pgCfg)
	if err != nil {
		return nil, oops.
			Code("ERR_DATABASE_POOL_INIT").
			In("postgres_pool").
			Wrapf(err, "failed to initialize pgx connection pool")
	}

	// Verify connectivity
	pingCtx, cancel := context.WithTimeout(ctx, poolCfg.ConnectTimeout)
	defer cancel()

	if err := pool.Ping(pingCtx); err != nil {
		pool.Close()
		return nil, oops.
			Code("ERR_DATABASE_PING").
			In("postgres_pool").
			Wrapf(err, "initial database ping check failed")
	}

	return &DB{Pool: pool}, nil
}

// Stat returns live pgxpool acquisition/idle metrics or nil when uninitialized.
func (d *DB) Stat() *pgxpool.Stat {
	if d == nil || d.Pool == nil {
		return nil
	}
	return d.Pool.Stat()
}

func (d *DB) Ping(ctx context.Context) error {
	if d == nil || d.Pool == nil {
		return fmt.Errorf("%w: connection pool is uninitialized", domain.ErrDatabaseUnavailable)
	}
	return d.Pool.Ping(ctx)
}

func (d *DB) Close() {
	if d.Pool != nil {
		d.Pool.Close()
	}
}

var _ port.DatabasePinger = (*DB)(nil)
