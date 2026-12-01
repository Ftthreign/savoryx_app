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

type VaultRepository struct {
	q *db.Queries
}

func NewVaultRepository(d *DB) *VaultRepository {
	return &VaultRepository{
		q: db.New(d.Pool),
	}
}

func (r *VaultRepository) queries(ctx context.Context) *db.Queries {
	if tx := ExtractTx(ctx); tx != nil {
		return r.q.WithTx(tx)
	}
	return r.q
}

func (r *VaultRepository) Create(ctx context.Context, vault *domain.Vault) error {
	if vault == nil {
		return oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_NIL").
			Wrap(domain.ErrInvalidInput)
	}

	var targetDate pgtype.Date
	if vault.TargetDate != nil {
		targetDate = pgtype.Date{Time: *vault.TargetDate, Valid: true}
	}

	params := db.CreateVaultParams{
		ID:             pgtype.UUID{Bytes: vault.ID.Bytes(), Valid: true},
		DeviceID:       pgtype.UUID{Bytes: vault.DeviceID.Bytes(), Valid: true},
		AccountID:      pgtype.UUID{Bytes: vault.AccountID.Bytes(), Valid: true},
		Name:           vault.Name,
		TargetAmount:   vault.TargetAmount,
		CurrentBalance: vault.CurrentBalance,
		TargetDate:     targetDate,
		Icon:           vault.Icon,
		ColorHex:       vault.ColorHex,
		IsLocked:       vault.IsLocked,
	}

	row, err := r.queries(ctx).CreateVault(ctx, params)
	if err != nil {
		return oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_CREATE").
			With("vault_id", vault.ID.String()).
			Wrapf(err, "failed to insert vault record")
	}

	*vault = *mapVaultFields(
		row.ID, row.DeviceID, row.AccountID, row.Name,
		row.TargetAmount, row.CurrentBalance, row.TargetDate,
		row.Icon, row.ColorHex, row.IsLocked,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	)
	return nil
}

func (r *VaultRepository) GetByID(ctx context.Context, id domain.UUID) (*domain.Vault, error) {
	pgID := pgtype.UUID{Bytes: id.Bytes(), Valid: true}
	row, err := r.queries(ctx).GetVaultByID(ctx, pgID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("vault_repository").
				Tags("database", "postgres").
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", id.String()).
				Wrap(domain.ErrVaultNotFound)
		}
		return nil, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_GET").
			With("vault_id", id.String()).
			Wrapf(err, "failed to query vault by ID")
	}

	return mapVaultFields(
		row.ID, row.DeviceID, row.AccountID, row.Name,
		row.TargetAmount, row.CurrentBalance, row.TargetDate,
		row.Icon, row.ColorHex, row.IsLocked,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *VaultRepository) GetByIDForUpdate(ctx context.Context, id domain.UUID) (*domain.Vault, error) {
	pgID := pgtype.UUID{Bytes: id.Bytes(), Valid: true}
	row, err := r.queries(ctx).GetVaultByIDForUpdate(ctx, pgID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("vault_repository").
				Tags("database", "postgres").
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", id.String()).
				Wrap(domain.ErrVaultNotFound)
		}
		return nil, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_LOCK").
			With("vault_id", id.String()).
			Wrapf(err, "failed to lock vault row for update")
	}

	return mapVaultFields(
		row.ID, row.DeviceID, row.AccountID, row.Name,
		row.TargetAmount, row.CurrentBalance, row.TargetDate,
		row.Icon, row.ColorHex, row.IsLocked,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *VaultRepository) ListByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.Vault, error) {
	params := db.ListVaultsByAccountIDParams{
		AccountID: pgtype.UUID{Bytes: accountID.Bytes(), Valid: true},
		Limit:     int32(limit),
		Offset:    int32(offset),
	}

	rows, err := r.queries(ctx).ListVaultsByAccountID(ctx, params)
	if err != nil {
		return nil, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_LIST").
			With("account_id", accountID.String()).
			Wrapf(err, "failed to list vaults by account")
	}

	vaults := make([]*domain.Vault, 0, len(rows))
	for _, row := range rows {
		vaults = append(vaults, mapVaultFields(
			row.ID, row.DeviceID, row.AccountID, row.Name,
			row.TargetAmount, row.CurrentBalance, row.TargetDate,
			row.Icon, row.ColorHex, row.IsLocked,
			row.CreatedAt, row.UpdatedAt, row.DeletedAt,
		))
	}
	return vaults, nil
}

func (r *VaultRepository) CountByAccount(ctx context.Context, accountID domain.UUID) (int, error) {
	pgID := pgtype.UUID{Bytes: accountID.Bytes(), Valid: true}
	count, err := r.queries(ctx).CountVaultsByAccountID(ctx, pgID)
	if err != nil {
		return 0, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_COUNT").
			With("account_id", accountID.String()).
			Wrapf(err, "failed to count vaults by account")
	}
	return int(count), nil
}

func (r *VaultRepository) UpdateBalance(ctx context.Context, id domain.UUID, newBalance decimal.Decimal) (*domain.Vault, error) {
	params := db.UpdateVaultBalanceParams{
		ID:             pgtype.UUID{Bytes: id.Bytes(), Valid: true},
		CurrentBalance: newBalance,
	}

	row, err := r.queries(ctx).UpdateVaultBalance(ctx, params)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, oops.
				In("vault_repository").
				Tags("database", "postgres").
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", id.String()).
				Wrap(domain.ErrVaultNotFound)
		}
		return nil, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_UPDATE_BALANCE").
			With("vault_id", id.String()).
			Wrapf(err, "failed to update vault balance")
	}

	return mapVaultFields(
		row.ID, row.DeviceID, row.AccountID, row.Name,
		row.TargetAmount, row.CurrentBalance, row.TargetDate,
		row.Icon, row.ColorHex, row.IsLocked,
		row.CreatedAt, row.UpdatedAt, row.DeletedAt,
	), nil
}

func (r *VaultRepository) GetTotalBalanceByAccount(ctx context.Context, accountID domain.UUID) (decimal.Decimal, error) {
	pgID := pgtype.UUID{Bytes: accountID.Bytes(), Valid: true}
	num, err := r.queries(ctx).GetTotalVaultsBalanceByAccountID(ctx, pgID)
	if err != nil {
		return decimal.Zero, oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_TOTAL_BALANCE").
			With("account_id", accountID.String()).
			Wrapf(err, "failed to aggregate vaults balance")
	}
	if !num.Valid || num.Int == nil {
		return decimal.Zero, nil
	}
	return decimal.NewFromBigInt(num.Int, num.Exp), nil
}

func (r *VaultRepository) SoftDelete(ctx context.Context, id domain.UUID) error {
	pgID := pgtype.UUID{Bytes: id.Bytes(), Valid: true}
	affected, err := r.queries(ctx).SoftDeleteVault(ctx, pgID)
	if err != nil {
		return oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_DELETE").
			With("vault_id", id.String()).
			Wrapf(err, "failed to soft-delete vault")
	}
	if affected == 0 {
		return oops.
			In("vault_repository").
			Tags("database", "postgres").
			Code("ERR_VAULT_NOT_FOUND").
			With("vault_id", id.String()).
			Wrap(domain.ErrVaultNotFound)
	}
	return nil
}

func mapVaultFields(
	id, deviceID, accountID pgtype.UUID,
	name string,
	targetAmount *decimal.Decimal,
	currentBalance decimal.Decimal,
	targetDate pgtype.Date,
	icon, colorHex string,
	isLocked bool,
	createdAt, updatedAt, deletedAt pgtype.Timestamptz,
) *domain.Vault {
	var parsedTargetDate *time.Time
	if targetDate.Valid {
		t := targetDate.Time.UTC()
		parsedTargetDate = &t
	}
	var parsedDeletedAt *time.Time
	if deletedAt.Valid {
		t := deletedAt.Time.UTC()
		parsedDeletedAt = &t
	}

	return &domain.Vault{
		ID:             domain.FromBytes(id.Bytes),
		DeviceID:       domain.FromBytes(deviceID.Bytes),
		AccountID:      domain.FromBytes(accountID.Bytes),
		Name:           name,
		TargetAmount:   targetAmount,
		CurrentBalance: currentBalance,
		TargetDate:     parsedTargetDate,
		Icon:           icon,
		ColorHex:       colorHex,
		IsLocked:       isLocked,
		CreatedAt:      createdAt.Time.UTC(),
		UpdatedAt:      updatedAt.Time.UTC(),
		DeletedAt:      parsedDeletedAt,
	}
}

var _ port.VaultRepository = (*VaultRepository)(nil)
