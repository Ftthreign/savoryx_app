package postgres

import (
	"context"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

// AnalyticsRepository implements port.AnalyticsRepository backed by PostgreSQL + sqlc covering queries.
type AnalyticsRepository struct {
	q *db.Queries
}

// NewAnalyticsRepository constructs a PostgreSQL-backed AnalyticsRepository.
func NewAnalyticsRepository(d *DB) *AnalyticsRepository {
	return &AnalyticsRepository{
		q: db.New(d.Pool),
	}
}

func (r *AnalyticsRepository) queries(ctx context.Context) *db.Queries {
	if tx := ExtractTx(ctx); tx != nil {
		return r.q.WithTx(tx)
	}
	return r.q
}

func (r *AnalyticsRepository) GetCategorySpendingBreakdown(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) ([]*domain.CategorySpendingRow, error) {
	rows, err := r.queries(ctx).GetCategorySpendingBreakdown(ctx, db.GetCategorySpendingBreakdownParams{
		StartInclusive: pgtype.Timestamptz{Time: startInclusive.UTC(), Valid: true},
		EndExclusive:   pgtype.Timestamptz{Time: endExclusive.UTC(), Valid: true},
	})
	if err != nil {
		return nil, oops.
			In("analytics_repository").
			Tags("database", "postgres").
			Code("ERR_DB_ANALYTICS_BREAKDOWN").
			Wrapf(err, "failed to query category spending breakdown")
	}

	out := make([]*domain.CategorySpendingRow, 0, len(rows))
	for _, row := range rows {
		var catID *domain.UUID
		if row.CategoryID.Valid {
			u := domain.FromBytes(row.CategoryID.Bytes)
			catID = &u
		}
		out = append(out, &domain.CategorySpendingRow{
			CategoryID:       catID,
			CategoryName:     row.CategoryName,
			Icon:             row.CategoryIcon,
			ColorHex:         row.CategoryColor,
			IsWants:          row.IsWants,
			TotalAmount:      pgNumericToDecimal(row.TotalAmount),
			TransactionCount: row.TxCount,
		})
	}
	return out, nil
}

func (r *AnalyticsRepository) GetMonthlyTrendAnalytics(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) ([]*domain.MonthlyTrendRow, error) {
	rows, err := r.queries(ctx).GetMonthlyTrendAnalytics(ctx, db.GetMonthlyTrendAnalyticsParams{
		StartInclusive: pgtype.Timestamptz{Time: startInclusive.UTC(), Valid: true},
		EndExclusive:   pgtype.Timestamptz{Time: endExclusive.UTC(), Valid: true},
	})
	if err != nil {
		return nil, oops.
			In("analytics_repository").
			Tags("database", "postgres").
			Code("ERR_DB_ANALYTICS_TRENDS").
			Wrapf(err, "failed to query monthly trend analytics")
	}

	out := make([]*domain.MonthlyTrendRow, 0, len(rows))
	for _, row := range rows {
		out = append(out, &domain.MonthlyTrendRow{
			MonthStart:       row.MonthStart.Time.UTC(),
			IncomeTotal:      pgNumericToDecimal(row.IncomeTotal),
			ExpenseTotal:     pgNumericToDecimal(row.ExpenseTotal),
			TransactionCount: row.TxCount,
		})
	}
	return out, nil
}

func (r *AnalyticsRepository) GetPeriodCashflowTotals(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) (*domain.PeriodCashflowTotals, error) {
	row, err := r.queries(ctx).GetPeriodCashflowTotals(ctx, db.GetPeriodCashflowTotalsParams{
		StartInclusive: pgtype.Timestamptz{Time: startInclusive.UTC(), Valid: true},
		EndExclusive:   pgtype.Timestamptz{Time: endExclusive.UTC(), Valid: true},
	})
	if err != nil {
		return nil, oops.
			In("analytics_repository").
			Tags("database", "postgres").
			Code("ERR_DB_ANALYTICS_CASHFLOW").
			Wrapf(err, "failed to query period cashflow totals")
	}

	return &domain.PeriodCashflowTotals{
		IncomeTotal:       pgNumericToDecimal(row.IncomeTotal),
		ExpenseTotal:      pgNumericToDecimal(row.ExpenseTotal),
		NeedsExpenseTotal: pgNumericToDecimal(row.NeedsExpenseTotal),
		WantsExpenseTotal: pgNumericToDecimal(row.WantsExpenseTotal),
		TransactionCount:  row.TxCount,
	}, nil
}

func (r *AnalyticsRepository) GetTotalActiveAccountBalance(ctx context.Context) (decimal.Decimal, error) {
	bal, err := r.queries(ctx).GetTotalActiveAccountBalance(ctx)
	if err != nil {
		return decimal.Zero, oops.
			In("analytics_repository").
			Tags("database", "postgres").
			Code("ERR_DB_ANALYTICS_NET_WORTH").
			Wrapf(err, "failed to query total active account balance")
	}
	return pgNumericToDecimal(bal), nil
}

var _ port.AnalyticsRepository = (*AnalyticsRepository)(nil)
