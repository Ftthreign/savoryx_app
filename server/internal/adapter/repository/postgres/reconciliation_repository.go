package postgres

import (
	"context"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/samber/oops"
)

type ReconciliationRepository struct {
	q *db.Queries
}

func NewReconciliationRepository(d *DB) *ReconciliationRepository {
	return &ReconciliationRepository{
		q: db.New(d.Pool),
	}
}

func (r *ReconciliationRepository) queries(ctx context.Context) *db.Queries {
	if tx := ExtractTx(ctx); tx != nil {
		return r.q.WithTx(tx)
	}
	return r.q
}

func (r *ReconciliationRepository) CreateLog(ctx context.Context, log *domain.ReconciliationLog) error {
	if log == nil {
		return oops.
			In("reconciliation_repository").
			Tags("database", "postgres").
			Code("ERR_RECONCILE_LOG_NIL").
			Wrap(domain.ErrInvalidInput)
	}

	var adjTxID pgtype.UUID
	if log.AdjustmentTransactionID != nil && !log.AdjustmentTransactionID.IsZero() {
		adjTxID = pgtype.UUID{Bytes: log.AdjustmentTransactionID.Bytes(), Valid: true}
	}

	params := db.CreateReconciliationLogParams{
		ID:                      pgtype.UUID{Bytes: log.ID.Bytes(), Valid: true},
		DeviceID:                pgtype.UUID{Bytes: log.DeviceID.Bytes(), Valid: true},
		AccountID:               pgtype.UUID{Bytes: log.AccountID.Bytes(), Valid: true},
		AdjustmentTransactionID: adjTxID,
		PreviousBalance:         log.PreviousBalance,
		PhysicalBalance:         log.PhysicalBalance,
		Difference:              log.Difference,
		Notes:                   log.Notes,
		ReconciledAt:            pgtype.Timestamptz{Time: log.ReconciledAt.UTC(), Valid: true},
	}

	created, err := r.queries(ctx).CreateReconciliationLog(ctx, params)
	if err != nil {
		return oops.
			In("reconciliation_repository").
			Tags("database", "postgres").
			Code("ERR_RECONCILE_LOG_CREATE").
			With("account_id", log.AccountID.String()).
			Wrapf(err, "failed to insert reconciliation log")
	}

	*log = *toDomainReconciliationLog(created)
	return nil
}

func (r *ReconciliationRepository) ListLogsByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.ReconciliationLog, error) {
	params := db.ListReconciliationLogsByAccountParams{
		AccountID: pgtype.UUID{Bytes: accountID.Bytes(), Valid: true},
		Limit:     int32(limit),
		Offset:    int32(offset),
	}

	rows, err := r.queries(ctx).ListReconciliationLogsByAccount(ctx, params)
	if err != nil {
		return nil, oops.
			In("reconciliation_repository").
			Tags("database", "postgres").
			Code("ERR_RECONCILE_LOG_LIST").
			With("account_id", accountID.String()).
			Wrapf(err, "failed to list reconciliation logs")
	}

	logs := make([]*domain.ReconciliationLog, 0, len(rows))
	for _, row := range rows {
		logs = append(logs, toDomainReconciliationLog(row))
	}
	return logs, nil
}

func (r *ReconciliationRepository) CountLogsByAccount(ctx context.Context, accountID domain.UUID) (int, error) {
	pgID := pgtype.UUID{Bytes: accountID.Bytes(), Valid: true}
	count, err := r.queries(ctx).CountReconciliationLogsByAccount(ctx, pgID)
	if err != nil {
		return 0, oops.
			In("reconciliation_repository").
			Tags("database", "postgres").
			Code("ERR_RECONCILE_LOG_COUNT").
			With("account_id", accountID.String()).
			Wrapf(err, "failed to count reconciliation logs")
	}
	return int(count), nil
}

func toDomainReconciliationLog(row db.ReconciliationLog) *domain.ReconciliationLog {
	var adjTxID *domain.UUID
	if row.AdjustmentTransactionID.Valid {
		parsed := domain.FromBytes(row.AdjustmentTransactionID.Bytes)
		adjTxID = &parsed
	}

	return &domain.ReconciliationLog{
		ID:                      domain.FromBytes(row.ID.Bytes),
		DeviceID:                domain.FromBytes(row.DeviceID.Bytes),
		AccountID:               domain.FromBytes(row.AccountID.Bytes),
		AdjustmentTransactionID: adjTxID,
		PreviousBalance:         row.PreviousBalance,
		PhysicalBalance:         row.PhysicalBalance,
		Difference:              row.Difference,
		Notes:                   row.Notes,
		ReconciledAt:            row.ReconciledAt.Time.UTC(),
		CreatedAt:               row.CreatedAt.Time.UTC(),
	}
}

var _ port.ReconciliationRepository = (*ReconciliationRepository)(nil)
