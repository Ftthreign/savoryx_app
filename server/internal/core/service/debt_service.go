package service

import (
	"context"
	"fmt"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

type debtService struct {
	debtRepo    port.DebtRepository
	accountRepo port.AccountRepository
	txRepo      port.TransactionRepository
	txManager   port.TxManager
}

func NewDebtService(
	debtRepo port.DebtRepository,
	accountRepo port.AccountRepository,
	txRepo port.TransactionRepository,
	txManager ...port.TxManager,
) port.DebtService {
	var txMgr port.TxManager
	if len(txManager) > 0 {
		txMgr = txManager[0]
	}
	return &debtService{
		debtRepo:    debtRepo,
		accountRepo: accountRepo,
		txRepo:      txRepo,
		txManager:   txMgr,
	}
}

func svcDebtErr() oops.OopsErrorBuilder {
	return oops.In("debt_service")
}

func (s *debtService) runInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

func (s *debtService) CreateDebt(ctx context.Context, debt *domain.Debt) (*domain.Debt, error) {
	if debt == nil {
		return nil, svcDebtErr().
			Code("ERR_INVALID_DEBT").
			Wrapf(domain.ErrInvalidInput, "debt cannot be nil")
	}

	if debt.ID.IsZero() {
		debt.ID = domain.NewUUIDv7()
	}
	debt.PersonName = strings.TrimSpace(debt.PersonName)
	debt.Notes = strings.TrimSpace(debt.Notes)
	if !debt.RemainingAmount.GreaterThan(decimal.Zero) && debt.TotalAmount.GreaterThan(decimal.Zero) && !debt.IsSettled {
		debt.RemainingAmount = debt.TotalAmount
	}

	now := time.Now().UTC()
	if debt.CreatedAt.IsZero() {
		debt.CreatedAt = now
	}
	debt.UpdatedAt = now

	if err := debt.Validate(); err != nil {
		return nil, svcDebtErr().
			Code("ERR_DEBT_VALIDATION").
			Wrap(err)
	}

	if debt.AccountID != nil && !debt.AccountID.IsZero() {
		acc, err := s.accountRepo.GetByID(ctx, *debt.AccountID)
		if err != nil {
			return nil, svcDebtErr().
				Code("ERR_ACCOUNT_LOOKUP").
				With("account_id", debt.AccountID.String()).
				Wrap(err)
		}
		if acc == nil {
			return nil, svcDebtErr().
				Code("ERR_ACCOUNT_NOT_FOUND").
				With("account_id", debt.AccountID.String()).
				Wrap(domain.ErrAccountNotFound)
		}
	}

	created, err := s.debtRepo.Create(ctx, debt)
	if err != nil {
		return nil, svcDebtErr().
			Code("ERR_DEBT_CREATE").
			With("debt_id", debt.ID.String()).
			Wrap(err)
	}
	return created, nil
}

func (s *debtService) ListDebts(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool, limit, offset int) ([]*domain.Debt, int, error) {
	if deviceID.IsZero() {
		return nil, 0, svcDebtErr().
			Code("ERR_INVALID_DEVICE_ID").
			Wrapf(domain.ErrInvalidInput, "device_id is required")
	}
	if typeFilter != nil && !typeFilter.IsValid() {
		return nil, 0, svcDebtErr().
			Code("ERR_INVALID_DEBT_TYPE").
			Wrapf(domain.ErrInvalidInput, "invalid debt type filter")
	}
	if limit <= 0 {
		limit = 20
	}
	if limit > 100 {
		limit = 100
	}
	if offset < 0 {
		offset = 0
	}

	items, err := s.debtRepo.ListByDevice(ctx, deviceID, typeFilter, includeSettled, limit, offset)
	if err != nil {
		return nil, 0, svcDebtErr().
			Code("ERR_DEBT_LIST").
			With("device_id", deviceID.String()).
			Wrap(err)
	}
	total, err := s.debtRepo.CountByDevice(ctx, deviceID, typeFilter, includeSettled)
	if err != nil {
		return nil, 0, svcDebtErr().
			Code("ERR_DEBT_COUNT").
			With("device_id", deviceID.String()).
			Wrap(err)
	}
	return items, total, nil
}

func (s *debtService) SettleDebt(ctx context.Context, deviceID, debtID, accountID domain.UUID, amount *decimal.Decimal) (*domain.DebtSettlementOutcome, error) {
	if deviceID.IsZero() || debtID.IsZero() || accountID.IsZero() {
		return nil, svcDebtErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id, debt_id, and account_id are required")
	}

	var outcome *domain.DebtSettlementOutcome
	err := s.runInTx(ctx, func(txCtx context.Context) error {
		debt, err := s.debtRepo.GetByIDForUpdate(txCtx, deviceID, debtID)
		if err != nil {
			return err
		}
		if debt == nil {
			return svcDebtErr().
				Code("ERR_DEBT_NOT_FOUND").
				With("debt_id", debtID.String()).
				Wrap(domain.ErrDebtNotFound)
		}

		settleAmount := debt.RemainingAmount
		if amount != nil {
			settleAmount = *amount
		}
		if err := debt.CanSettle(settleAmount); err != nil {
			return svcDebtErr().
				Code("ERR_DEBT_SETTLE_VALIDATION").
				With("debt_id", debtID.String()).
				Wrap(err)
		}

		acc, err := s.accountRepo.GetByIDForUpdate(txCtx, accountID)
		if err != nil {
			return svcDebtErr().
				Code("ERR_ACCOUNT_LOCK").
				With("account_id", accountID.String()).
				Wrap(err)
		}
		if acc == nil {
			return svcDebtErr().
				Code("ERR_ACCOUNT_NOT_FOUND").
				With("account_id", accountID.String()).
				Wrap(domain.ErrAccountNotFound)
		}

		var newBalance decimal.Decimal
		var txType domain.TransactionType
		var notePrefix string

		if debt.Type == domain.DebtTypeLent {
			newBalance = acc.Balance.Add(settleAmount)
			txType = domain.TransactionTypeIncome
			notePrefix = "Pelunasan Piutang"
		} else {
			if acc.Balance.LessThan(settleAmount) {
				return svcDebtErr().
					Code("ERR_INSUFFICIENT_BALANCE").
					With("account_id", accountID.String()).
					Wrap(domain.ErrInsufficientBalance)
			}
			newBalance = acc.Balance.Sub(settleAmount)
			txType = domain.TransactionTypeExpense
			notePrefix = "Pembayaran Hutang"
		}

		nextRemaining := debt.RemainingAmount.Sub(settleAmount)
		nowSettled := nextRemaining.Equal(decimal.Zero)

		updatedDebt, err := s.debtRepo.UpdateSettlement(txCtx, deviceID, debtID, nextRemaining, nowSettled)
		if err != nil {
			return fmt.Errorf("failed to update debt settlement state: %w", err)
		}

		if err := s.accountRepo.UpdateBalance(txCtx, accountID, newBalance); err != nil {
			return fmt.Errorf("failed to adjust account balance during settlement: %w", err)
		}

		now := time.Now().UTC()
		settlementTxID := domain.NewUUIDv7()
		settlementTx := &domain.Transaction{
			ID:                 settlementTxID,
			AccountID:          accountID,
			Type:               txType,
			Amount:             settleAmount,
			Currency:           acc.Currency,
			ExchangeRateToBase: decimal.NewFromInt(1),
			BaseAmount:         settleAmount,
			Note:               fmt.Sprintf("%s: %s", notePrefix, debt.PersonName),
			IsTalangan:         true,
			TransactionDate:    now,
			CreatedAt:          now,
			UpdatedAt:          now,
		}
		if err := s.txRepo.Create(txCtx, settlementTx); err != nil {
			return fmt.Errorf("failed to record settlement ledger transaction: %w", err)
		}

		outcome = &domain.DebtSettlementOutcome{
			Debt:                    updatedDebt,
			AccountID:               accountID,
			SettledAmount:           settleAmount,
			SettlementTransactionID: settlementTxID,
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return outcome, nil
}

func (s *debtService) DeleteDebt(ctx context.Context, deviceID, debtID domain.UUID) error {
	if deviceID.IsZero() || debtID.IsZero() {
		return svcDebtErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and debt_id are required")
	}
	if err := s.debtRepo.SoftDelete(ctx, deviceID, debtID); err != nil {
		return svcDebtErr().
			Code("ERR_DEBT_DELETE").
			With("debt_id", debtID.String()).
			Wrap(err)
	}
	return nil
}
