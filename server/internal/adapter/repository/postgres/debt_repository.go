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

type DebtRepository struct {
	q *db.Queries
}

func NewDebtRepository(d *DB) *DebtRepository {
	return &DebtRepository{
		q: db.New(d.Pool),
	}
}

func (r *DebtRepository) queries(ctx context.Context) *db.Queries {
	if tx := ExtractTx(ctx); tx != nil {
		return r.q.WithTx(tx)
	}
	return r.q
}

func (r *DebtRepository) Create(ctx context.Context, debt *domain.Debt) (*domain.Debt, error) {
	if debt == nil {
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_NIL").
			Wrap(domain.ErrInvalidInput)
	}

	var accountID pgtype.UUID
	if debt.AccountID != nil && !debt.AccountID.IsZero() {
		accountID = pgtype.UUID{Bytes: debt.AccountID.Bytes(), Valid: true}
	}

	var txID pgtype.UUID
	if debt.TransactionID != nil && !debt.TransactionID.IsZero() {
		txID = pgtype.UUID{Bytes: debt.TransactionID.Bytes(), Valid: true}
	}

	var dueDate pgtype.Date
	if debt.DueDate != nil {
		dueDate = pgtype.Date{Time: *debt.DueDate, Valid: true}
	}

	row, err := r.queries(ctx).CreateDebt(ctx, db.CreateDebtParams{
		ID:              pgtype.UUID{Bytes: debt.ID.Bytes(), Valid: true},
		DeviceID:        pgtype.UUID{Bytes: debt.DeviceID.Bytes(), Valid: true},
		AccountID:       accountID,
		TransactionID:   txID,
		PersonName:      debt.PersonName,
		Type:            string(debt.Type),
		TotalAmount:     debt.TotalAmount,
		RemainingAmount: debt.RemainingAmount,
		DueDate:         dueDate,
		Notes:           debt.Notes,
		IsSettled:       debt.IsSettled,
	})
	if err != nil {
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_CREATE").
			With("debt_id", debt.ID.String()).
			Wrapf(err, "failed to insert debt record")
	}

	return mapDebtFields(
		row.ID, row.DeviceID, row.AccountID, row.TransactionID,
		row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
		row.DueDate, row.Notes, row.IsSettled,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *DebtRepository) GetByID(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error) {
	row, err := r.queries(ctx).GetDebtByID(ctx, db.GetDebtByIDParams{
		ID:       pgtype.UUID{Bytes: debtID.Bytes(), Valid: true},
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("debt_repository").
				Tags("database", "postgres").
				Code("ERR_DEBT_NOT_FOUND").
				With("debt_id", debtID.String()).
				Wrap(domain.ErrDebtNotFound)
		}
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_GET").
			With("debt_id", debtID.String()).
			Wrapf(err, "failed to get debt record")
	}

	return mapDebtFields(
		row.ID, row.DeviceID, row.AccountID, row.TransactionID,
		row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
		row.DueDate, row.Notes, row.IsSettled,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *DebtRepository) GetByIDForUpdate(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error) {
	row, err := r.queries(ctx).GetDebtByIDForUpdate(ctx, db.GetDebtByIDForUpdateParams{
		ID:       pgtype.UUID{Bytes: debtID.Bytes(), Valid: true},
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("debt_repository").
				Tags("database", "postgres").
				Code("ERR_DEBT_NOT_FOUND").
				With("debt_id", debtID.String()).
				Wrap(domain.ErrDebtNotFound)
		}
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_GET_FOR_UPDATE").
			With("debt_id", debtID.String()).
			Wrapf(err, "failed to lock debt record for update")
	}

	return mapDebtFields(
		row.ID, row.DeviceID, row.AccountID, row.TransactionID,
		row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
		row.DueDate, row.Notes, row.IsSettled,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *DebtRepository) ListByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool, limit, offset int) ([]*domain.Debt, error) {
	var pgTypeFilter pgtype.Text
	if typeFilter != nil && typeFilter.IsValid() {
		pgTypeFilter = pgtype.Text{String: string(*typeFilter), Valid: true}
	}

	rows, err := r.queries(ctx).ListDebtsByDeviceID(ctx, db.ListDebtsByDeviceIDParams{
		DeviceID:       pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		TypeFilter:     pgTypeFilter,
		IncludeSettled: includeSettled,
		LimitRows:      int32(limit),
		OffsetRows:     int32(offset),
	})
	if err != nil {
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_LIST").
			With("device_id", deviceID.String()).
			Wrapf(err, "failed to list debts")
	}

	result := make([]*domain.Debt, 0, len(rows))
	for _, row := range rows {
		result = append(result, mapDebtFields(
			row.ID, row.DeviceID, row.AccountID, row.TransactionID,
			row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
			row.DueDate, row.Notes, row.IsSettled,
			row.CreatedAt, row.UpdatedAt, row.DeletedAt,
		))
	}
	return result, nil
}

func (r *DebtRepository) CountByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool) (int, error) {
	var pgTypeFilter pgtype.Text
	if typeFilter != nil && typeFilter.IsValid() {
		pgTypeFilter = pgtype.Text{String: string(*typeFilter), Valid: true}
	}

	count, err := r.queries(ctx).CountDebtsByDeviceID(ctx, db.CountDebtsByDeviceIDParams{
		DeviceID:       pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		TypeFilter:     pgTypeFilter,
		IncludeSettled: includeSettled,
	})
	if err != nil {
		return 0, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_COUNT").
			With("device_id", deviceID.String()).
			Wrapf(err, "failed to count debts")
	}
	return int(count), nil
}

func (r *DebtRepository) UpdateSettlement(ctx context.Context, deviceID, debtID domain.UUID, remainingAmount decimal.Decimal, isSettled bool) (*domain.Debt, error) {
	row, err := r.queries(ctx).UpdateDebtSettlement(ctx, db.UpdateDebtSettlementParams{
		ID:              pgtype.UUID{Bytes: debtID.Bytes(), Valid: true},
		DeviceID:        pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		RemainingAmount: remainingAmount,
		IsSettled:       isSettled,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("debt_repository").
				Tags("database", "postgres").
				Code("ERR_DEBT_NOT_FOUND").
				With("debt_id", debtID.String()).
				Wrap(domain.ErrDebtNotFound)
		}
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_SETTLE_UPDATE").
			With("debt_id", debtID.String()).
			Wrapf(err, "failed to update debt settlement")
	}

	return mapDebtFields(
		row.ID, row.DeviceID, row.AccountID, row.TransactionID,
		row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
		row.DueDate, row.Notes, row.IsSettled,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *DebtRepository) SoftDelete(ctx context.Context, deviceID, debtID domain.UUID) error {
	affected, err := r.queries(ctx).SoftDeleteDebt(ctx, db.SoftDeleteDebtParams{
		ID:       pgtype.UUID{Bytes: debtID.Bytes(), Valid: true},
		DeviceID: pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
	})
	if err != nil {
		return oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_DELETE").
			With("debt_id", debtID.String()).
			Wrapf(err, "failed to soft-delete debt")
	}
	if affected == 0 {
		return oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_NOT_FOUND").
			With("debt_id", debtID.String()).
			Wrap(domain.ErrDebtNotFound)
	}
	return nil
}

func (r *DebtRepository) ListUpdatedAfter(ctx context.Context, deviceID domain.UUID, since time.Time) ([]*domain.Debt, error) {
	rows, err := r.queries(ctx).ListDebtsUpdatedAfter(ctx, db.ListDebtsUpdatedAfterParams{
		DeviceID:        pgtype.UUID{Bytes: deviceID.Bytes(), Valid: true},
		ServerUpdatedAt: pgtype.Timestamptz{Time: since.UTC(), Valid: true},
	})
	if err != nil {
		return nil, oops.
			In("debt_repository").
			Tags("database", "postgres").
			Code("ERR_DEBT_SYNC_LIST").
			With("device_id", deviceID.String()).
			Wrapf(err, "failed to list updated debts for sync")
	}

	result := make([]*domain.Debt, 0, len(rows))
	for _, row := range rows {
		result = append(result, mapDebtFields(
			row.ID, row.DeviceID, row.AccountID, row.TransactionID,
			row.PersonName, row.Type, row.TotalAmount, row.RemainingAmount,
			row.DueDate, row.Notes, row.IsSettled,
			row.CreatedAt, row.UpdatedAt, row.DeletedAt,
		))
	}
	return result, nil
}

func mapDebtFields(
	id, deviceID, accountID, transactionID pgtype.UUID,
	personName, debtType string,
	totalAmount, remainingAmount decimal.Decimal,
	dueDate pgtype.Date,
	notes string,
	isSettled bool,
	createdAt, updatedAt, deletedAt pgtype.Timestamptz,
) *domain.Debt {
	var accPtr *domain.UUID
	if accountID.Valid {
		u := domain.FromBytes(accountID.Bytes)
		accPtr = &u
	}
	var txPtr *domain.UUID
	if transactionID.Valid {
		u := domain.FromBytes(transactionID.Bytes)
		txPtr = &u
	}
	var duePtr *time.Time
	if dueDate.Valid {
		t := dueDate.Time.UTC()
		duePtr = &t
	}
	var delPtr *time.Time
	if deletedAt.Valid {
		t := deletedAt.Time.UTC()
		delPtr = &t
	}

	return &domain.Debt{
		ID:              domain.FromBytes(id.Bytes),
		DeviceID:        domain.FromBytes(deviceID.Bytes),
		AccountID:       accPtr,
		TransactionID:   txPtr,
		PersonName:      personName,
		Type:            domain.DebtType(debtType),
		TotalAmount:     totalAmount,
		RemainingAmount: remainingAmount,
		DueDate:         duePtr,
		Notes:           notes,
		IsSettled:       isSettled,
		CreatedAt:       createdAt.Time.UTC(),
		UpdatedAt:       updatedAt.Time.UTC(),
		DeletedAt:       delPtr,
	}
}

var _ port.DebtRepository = (*DebtRepository)(nil)
