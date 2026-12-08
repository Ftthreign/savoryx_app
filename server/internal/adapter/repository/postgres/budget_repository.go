package postgres

import (
	"context"
	"errors"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres/db"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

// BudgetRepository implements port.BudgetRepository backed by PostgreSQL + sqlc.
type BudgetRepository struct {
	q *db.Queries
}

// NewBudgetRepository constructs a PostgreSQL-backed BudgetRepository.
func NewBudgetRepository(d *DB) *BudgetRepository {
	return &BudgetRepository{
		q: db.New(d.Pool),
	}
}

func (r *BudgetRepository) queries(ctx context.Context) *db.Queries {
	if tx := ExtractTx(ctx); tx != nil {
		return r.q.WithTx(tx)
	}
	return r.q
}

func (r *BudgetRepository) Upsert(ctx context.Context, budget *domain.Budget) (*domain.Budget, error) {
	if budget == nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_BUDGET_NIL").
			Wrap(domain.ErrInvalidInput)
	}

	row, err := r.queries(ctx).CreateOrUpdateBudget(ctx, db.CreateOrUpdateBudgetParams{
		ID:              pgtype.UUID{Bytes: budget.ID.Bytes(), Valid: true},
		DeviceID:        pgtype.UUID{Bytes: budget.DeviceID.Bytes(), Valid: true},
		CategoryID:      pgtype.UUID{Bytes: budget.CategoryID.Bytes(), Valid: true},
		Period:          budget.Period,
		AllocatedAmount: budget.AllocatedAmount,
		SpentAmount:     budget.SpentAmount,
		RolloverAmount:  budget.RolloverAmount,
		IsActive:        budget.IsActive,
	})
	if err != nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_UPSERT_BUDGET").
			Wrapf(err, "failed to upsert budget")
	}

	return mapBudgetRow(
		row.ID, row.DeviceID, row.CategoryID, row.Period,
		row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *BudgetRepository) GetByPeriodAndCategory(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
	categoryID domain.UUID,
) (*domain.Budget, error) {
	row, err := r.queries(ctx).GetBudgetByPeriodAndCategory(ctx, db.GetBudgetByPeriodAndCategoryParams{
		DeviceID:   pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		Period:     period,
		CategoryID: pgtype.UUID{Bytes: categoryID.Bytes(), Valid: true},
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("budget_repository").
				Tags("database", "postgres").
				Code("ERR_BUDGET_NOT_FOUND").
				Wrap(domain.ErrBudgetNotFound)
		}
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_GET_BUDGET").
			Wrapf(err, "failed to get budget by period and category")
	}

	return mapBudgetRow(
		row.ID, row.DeviceID, row.CategoryID, row.Period,
		row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *BudgetRepository) ListByPeriod(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
) ([]*domain.Budget, error) {
	rows, err := r.queries(ctx).ListBudgetsByPeriod(ctx, db.ListBudgetsByPeriodParams{
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		Period:   period,
	})
	if err != nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_LIST_BUDGETS").
			Wrapf(err, "failed to list budgets by period")
	}

	out := make([]*domain.Budget, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapBudgetRow(
			row.ID, row.DeviceID, row.CategoryID, row.Period,
			row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
			row.CreatedAt, row.UpdatedAt, row.DeletedAt,
		))
	}
	return out, nil
}

func (r *BudgetRepository) ListByPeriodForUpdate(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
) ([]*domain.Budget, error) {
	rows, err := r.queries(ctx).ListBudgetsByPeriodForUpdate(ctx, db.ListBudgetsByPeriodForUpdateParams{
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		Period:   period,
	})
	if err != nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_LIST_BUDGETS_FOR_UPDATE").
			Wrapf(err, "failed to lock budgets by period")
	}

	out := make([]*domain.Budget, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapBudgetRow(
			row.ID, row.DeviceID, row.CategoryID, row.Period,
			row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
			row.CreatedAt, row.UpdatedAt, row.DeletedAt,
		))
	}
	return out, nil
}

func (r *BudgetRepository) ListActiveDeviceIDsForPeriod(
	ctx context.Context,
	period string,
) ([]domain.UUID, error) {
	rows, err := r.queries(ctx).ListActiveDeviceIDsWithBudgetsForPeriod(ctx, period)
	if err != nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_LIST_BUDGET_DEVICES").
			Wrapf(err, "failed to list active budget devices for period")
	}

	out := make([]domain.UUID, 0, len(rows))
	for _, id := range rows {
		if id.Valid {
			out = append(out, domain.FromBytes(id.Bytes))
		}
	}
	return out, nil
}

func (r *BudgetRepository) UpdateRollover(
	ctx context.Context,
	deviceID, budgetID domain.UUID,
	rolloverAmount decimal.Decimal,
) (*domain.Budget, error) {
	row, err := r.queries(ctx).UpdateBudgetRollover(ctx, db.UpdateBudgetRolloverParams{
		ID:             pgtype.UUID{Bytes: budgetID.Bytes(), Valid: true},
		DeviceID:       pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		RolloverAmount: rolloverAmount,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("budget_repository").
				Tags("database", "postgres").
				Code("ERR_BUDGET_NOT_FOUND").
				Wrap(domain.ErrBudgetNotFound)
		}
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_UPDATE_BUDGET_ROLLOVER").
			Wrapf(err, "failed to update budget rollover")
	}

	return mapBudgetRow(
		row.ID, row.DeviceID, row.CategoryID, row.Period,
		row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *BudgetRepository) AddSpentAmount(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
	categoryID domain.UUID,
	delta decimal.Decimal,
) (*domain.Budget, error) {
	row, err := r.queries(ctx).AddBudgetSpentAmount(ctx, db.AddBudgetSpentAmountParams{
		DeviceID:    pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		Period:      period,
		CategoryID:  pgtype.UUID{Bytes: categoryID.Bytes(), Valid: true},
		SpentAmount: delta,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("budget_repository").
				Tags("database", "postgres").
				Code("ERR_BUDGET_NOT_FOUND").
				Wrap(domain.ErrBudgetNotFound)
		}
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_ADD_BUDGET_SPENT").
			Wrapf(err, "failed to add budget spent amount")
	}

	return mapBudgetRow(
		row.ID, row.DeviceID, row.CategoryID, row.Period,
		row.AllocatedAmount, row.SpentAmount, row.RolloverAmount, row.IsActive,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *BudgetRepository) CalculatePeriodSpending(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) (map[domain.UUID]decimal.Decimal, error) {
	rows, err := r.queries(ctx).CalculatePeriodSpending(ctx, db.CalculatePeriodSpendingParams{
		StartInclusive: pgtype.Timestamptz{Time: startInclusive.UTC(), Valid: true},
		EndExclusive:   pgtype.Timestamptz{Time: endExclusive.UTC(), Valid: true},
	})
	if err != nil {
		return nil, oops.
			In("budget_repository").
			Tags("database", "postgres").
			Code("ERR_DB_CALCULATE_PERIOD_SPENDING").
			Wrapf(err, "failed to calculate period spending")
	}

	totals := make(map[domain.UUID]decimal.Decimal, len(rows))
	for _, row := range rows {
		if !row.CategoryID.Valid {
			continue
		}
		totals[domain.FromBytes(row.CategoryID.Bytes)] = pgNumericToDecimal(row.TotalSpent)
	}
	return totals, nil
}

func pgNumericToDecimal(n pgtype.Numeric) decimal.Decimal {
	if !n.Valid || n.NaN || n.Int == nil {
		return decimal.Zero
	}
	return decimal.NewFromBigInt(n.Int, n.Exp)
}

func mapBudgetRow(
	id, deviceID, categoryID pgtype.UUID,
	period string,
	allocatedAmount, spentAmount, rolloverAmount decimal.Decimal,
	isActive bool,
	createdAt, updatedAt, deletedAt pgtype.Timestamptz,
) *domain.Budget {
	var delPtr *time.Time
	if deletedAt.Valid {
		t := deletedAt.Time.UTC()
		delPtr = &t
	}

	return &domain.Budget{
		ID:              domain.FromBytes(id.Bytes),
		DeviceID:        domain.FromBytes(deviceID.Bytes),
		CategoryID:      domain.FromBytes(categoryID.Bytes),
		Period:          period,
		AllocatedAmount: allocatedAmount,
		SpentAmount:     spentAmount,
		RolloverAmount:  rolloverAmount,
		IsActive:        isActive,
		CreatedAt:       createdAt.Time.UTC(),
		UpdatedAt:       updatedAt.Time.UTC(),
		DeletedAt:       delPtr,
	}
}

var _ port.BudgetRepository = (*BudgetRepository)(nil)
