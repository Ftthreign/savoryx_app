package service

import (
	"context"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

type vaultService struct {
	vaultRepo   port.VaultRepository
	accountRepo port.AccountRepository
	txManager   port.TxManager
}

func NewVaultService(
	vaultRepo port.VaultRepository,
	accountRepo port.AccountRepository,
	txManager ...port.TxManager,
) port.VaultService {
	var txMgr port.TxManager
	if len(txManager) > 0 {
		txMgr = txManager[0]
	}
	return &vaultService{
		vaultRepo:   vaultRepo,
		accountRepo: accountRepo,
		txManager:   txMgr,
	}
}

func svcVaultErr() oops.OopsErrorBuilder {
	return oops.In("vault_service")
}

func (s *vaultService) runInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

func (s *vaultService) CreateVault(ctx context.Context, vault *domain.Vault) (*domain.Vault, error) {
	if vault == nil {
		return nil, svcVaultErr().
			Code("ERR_INVALID_VAULT").
			Wrapf(domain.ErrInvalidInput, "vault cannot be nil")
	}

	if vault.ID.IsZero() {
		vault.ID = domain.NewUUIDv7()
	}
	vault.Name = strings.TrimSpace(vault.Name)
	if strings.TrimSpace(vault.Icon) == "" {
		vault.Icon = "vault"
	}
	if strings.TrimSpace(vault.ColorHex) == "" {
		vault.ColorHex = "#8DB355"
	}
	now := time.Now().UTC()
	if vault.CreatedAt.IsZero() {
		vault.CreatedAt = now
	}
	vault.UpdatedAt = now

	if err := vault.Validate(); err != nil {
		return nil, svcVaultErr().
			Code("ERR_VAULT_VALIDATION").
			Wrap(err)
	}

	err := s.runInTx(ctx, func(txCtx context.Context) error {
		acc, err := s.accountRepo.GetByIDForUpdate(txCtx, vault.AccountID)
		if err != nil {
			return err
		}
		if acc == nil {
			return svcVaultErr().
				Code("ERR_ACCOUNT_NOT_FOUND").
				With("account_id", vault.AccountID.String()).
				Wrap(domain.ErrAccountNotFound)
		}

		if vault.CurrentBalance.GreaterThan(decimal.Zero) {
			totalAllocated, err := s.vaultRepo.GetTotalBalanceByAccount(txCtx, vault.AccountID)
			if err != nil {
				return err
			}
			safeToSpend := acc.Balance.Sub(totalAllocated)
			if vault.CurrentBalance.GreaterThan(safeToSpend) {
				return svcVaultErr().
					Code("ERR_INSUFFICIENT_SAFE_TO_SPEND").
					With("account_id", vault.AccountID.String()).
					Wrap(domain.ErrInsufficientSafeToSpend)
			}
		}

		return s.vaultRepo.Create(txCtx, vault)
	})
	if err != nil {
		return nil, err
	}

	return vault, nil
}

func (s *vaultService) ListVaultsByAccount(ctx context.Context, deviceID, accountID domain.UUID, limit, offset int) (*domain.AccountVaultSummary, int, error) {
	if deviceID.IsZero() || accountID.IsZero() {
		return nil, 0, svcVaultErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and account_id are required")
	}

	acc, err := s.accountRepo.GetByID(ctx, accountID)
	if err != nil {
		return nil, 0, err
	}
	if acc == nil {
		return nil, 0, svcVaultErr().
			Code("ERR_ACCOUNT_NOT_FOUND").
			With("account_id", accountID.String()).
			Wrap(domain.ErrAccountNotFound)
	}

	if limit <= 0 {
		limit = 50
	}
	if offset < 0 {
		offset = 0
	}

	vaults, err := s.vaultRepo.ListByAccount(ctx, accountID, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	totalCount, err := s.vaultRepo.CountByAccount(ctx, accountID)
	if err != nil {
		return nil, 0, err
	}
	totalAllocated, err := s.vaultRepo.GetTotalBalanceByAccount(ctx, accountID)
	if err != nil {
		return nil, 0, err
	}

	safeToSpend := acc.Balance.Sub(totalAllocated)
	return &domain.AccountVaultSummary{
		AccountBalance:  acc.Balance,
		TotalAllocated:  totalAllocated,
		SafeToSpend:     safeToSpend,
		IsOverAllocated: safeToSpend.IsNegative(),
		Vaults:          vaults,
	}, totalCount, nil
}

func (s *vaultService) AllocateToVault(ctx context.Context, deviceID, vaultID domain.UUID, amount decimal.Decimal) (*domain.Vault, error) {
	if deviceID.IsZero() || vaultID.IsZero() {
		return nil, svcVaultErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and vault_id are required")
	}
	if !amount.GreaterThan(decimal.Zero) {
		return nil, svcVaultErr().
			Code("ERR_INVALID_AMOUNT").
			Wrapf(domain.ErrInvalidInput, "allocation amount must be greater than zero")
	}

	var updated *domain.Vault
	err := s.runInTx(ctx, func(txCtx context.Context) error {
		vault, err := s.vaultRepo.GetByIDForUpdate(txCtx, vaultID)
		if err != nil {
			return err
		}
		if vault == nil || vault.DeviceID != deviceID {
			return svcVaultErr().
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", vaultID.String()).
				Wrap(domain.ErrVaultNotFound)
		}

		acc, err := s.accountRepo.GetByIDForUpdate(txCtx, vault.AccountID)
		if err != nil {
			return err
		}
		if acc == nil {
			return svcVaultErr().
				Code("ERR_ACCOUNT_NOT_FOUND").
				With("account_id", vault.AccountID.String()).
				Wrap(domain.ErrAccountNotFound)
		}

		totalAllocated, err := s.vaultRepo.GetTotalBalanceByAccount(txCtx, vault.AccountID)
		if err != nil {
			return err
		}

		safeToSpend := acc.Balance.Sub(totalAllocated)
		if amount.GreaterThan(safeToSpend) {
			return svcVaultErr().
				Code("ERR_INSUFFICIENT_SAFE_TO_SPEND").
				With("vault_id", vaultID.String()).
				With("account_id", vault.AccountID.String()).
				Wrap(domain.ErrInsufficientSafeToSpend)
		}

		newBalance := vault.CurrentBalance.Add(amount)
		updated, err = s.vaultRepo.UpdateBalance(txCtx, vault.ID, newBalance)
		return err
	})
	if err != nil {
		return nil, err
	}

	return updated, nil
}

func (s *vaultService) WithdrawFromVault(ctx context.Context, deviceID, vaultID domain.UUID, amount decimal.Decimal) (*domain.Vault, error) {
	if deviceID.IsZero() || vaultID.IsZero() {
		return nil, svcVaultErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and vault_id are required")
	}
	if !amount.GreaterThan(decimal.Zero) {
		return nil, svcVaultErr().
			Code("ERR_INVALID_AMOUNT").
			Wrapf(domain.ErrInvalidInput, "withdrawal amount must be greater than zero")
	}

	var updated *domain.Vault
	err := s.runInTx(ctx, func(txCtx context.Context) error {
		vault, err := s.vaultRepo.GetByIDForUpdate(txCtx, vaultID)
		if err != nil {
			return err
		}
		if vault == nil || vault.DeviceID != deviceID {
			return svcVaultErr().
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", vaultID.String()).
				Wrap(domain.ErrVaultNotFound)
		}

		if err := vault.CanWithdraw(amount); err != nil {
			return svcVaultErr().
				Code("ERR_VAULT_WITHDRAW_DENIED").
				With("vault_id", vaultID.String()).
				Wrap(err)
		}

		newBalance := vault.CurrentBalance.Sub(amount)
		updated, err = s.vaultRepo.UpdateBalance(txCtx, vault.ID, newBalance)
		return err
	})
	if err != nil {
		return nil, err
	}

	return updated, nil
}

func (s *vaultService) DeleteVault(ctx context.Context, deviceID, vaultID domain.UUID) error {
	if deviceID.IsZero() || vaultID.IsZero() {
		return svcVaultErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and vault_id are required")
	}

	return s.runInTx(ctx, func(txCtx context.Context) error {
		vault, err := s.vaultRepo.GetByIDForUpdate(txCtx, vaultID)
		if err != nil {
			return err
		}
		if vault == nil || vault.DeviceID != deviceID {
			return svcVaultErr().
				Code("ERR_VAULT_NOT_FOUND").
				With("vault_id", vaultID.String()).
				Wrap(domain.ErrVaultNotFound)
		}

		if vault.CurrentBalance.GreaterThan(decimal.Zero) {
			return svcVaultErr().
				Code("ERR_VAULT_NON_ZERO_BALANCE").
				With("vault_id", vaultID.String()).
				Wrap(domain.ErrVaultNonZeroBalance)
		}

		return s.vaultRepo.SoftDelete(txCtx, vault.ID)
	})
}
