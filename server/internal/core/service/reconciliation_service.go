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

type reconciliationService struct {
	reconcileRepo port.ReconciliationRepository
	accountRepo   port.AccountRepository
	txRepo        port.TransactionRepository
	vaultRepo     port.VaultRepository
	txManager     port.TxManager
}

func NewReconciliationService(
	reconcileRepo port.ReconciliationRepository,
	accountRepo port.AccountRepository,
	txRepo port.TransactionRepository,
	vaultRepo port.VaultRepository,
	txManager ...port.TxManager,
) port.ReconciliationService {
	var txMgr port.TxManager
	if len(txManager) > 0 {
		txMgr = txManager[0]
	}
	return &reconciliationService{
		reconcileRepo: reconcileRepo,
		accountRepo:   accountRepo,
		txRepo:        txRepo,
		vaultRepo:     vaultRepo,
		txManager:     txMgr,
	}
}

func svcReconcileErr() oops.OopsErrorBuilder {
	return oops.In("reconciliation_service")
}

func (s *reconciliationService) runInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

func (s *reconciliationService) ReconcileAccount(
	ctx context.Context,
	deviceID, accountID domain.UUID,
	physicalBalance decimal.Decimal,
	notes string,
) (*domain.ReconciliationResult, error) {
	if deviceID.IsZero() || accountID.IsZero() {
		return nil, svcReconcileErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and account_id are required")
	}
	if physicalBalance.IsNegative() {
		return nil, svcReconcileErr().
			Code("ERR_INVALID_PHYSICAL_BALANCE").
			Wrapf(domain.ErrInvalidInput, "physical balance cannot be negative")
	}

	trimmedNotes := strings.TrimSpace(notes)
	var result *domain.ReconciliationResult

	err := s.runInTx(ctx, func(txCtx context.Context) error {
		acc, err := s.accountRepo.GetByIDForUpdate(txCtx, accountID)
		if err != nil {
			return err
		}
		if acc == nil {
			return svcReconcileErr().
				Code("ERR_ACCOUNT_NOT_FOUND").
				With("account_id", accountID.String()).
				Wrap(domain.ErrAccountNotFound)
		}

		now := time.Now().UTC()
		previousBalance := acc.Balance
		difference := physicalBalance.Sub(previousBalance)

		var adjTx *domain.Transaction
		var adjTxID *domain.UUID

		if !difference.IsZero() {
			directionLabel := "RECONCILIATION_SURPLUS"
			if difference.IsNegative() {
				directionLabel = "RECONCILIATION_DEFICIT"
			}
			txNote := directionLabel
			if trimmedNotes != "" {
				txNote = fmt.Sprintf("%s: %s", directionLabel, trimmedNotes)
			}

			absDiff := difference.Abs()
			newTx := &domain.Transaction{
				ID:                 domain.NewUUIDv7(),
				AccountID:          acc.ID,
				Type:               domain.TransactionTypeReconciliationAdjustment,
				Amount:             absDiff,
				Currency:           acc.Currency,
				ExchangeRateToBase: decimal.NewFromInt(1),
				BaseAmount:         absDiff,
				Note:               txNote,
				IsTalangan:         false,
				TransactionDate:    now,
				CreatedAt:          now,
				UpdatedAt:          now,
			}

			if err := newTx.Validate(); err != nil {
				return svcReconcileErr().
					Code("ERR_RECONCILE_TX_VALIDATION").
					Wrap(err)
			}

			if err := s.txRepo.Create(txCtx, newTx); err != nil {
				return svcReconcileErr().
					Code("ERR_RECONCILE_TX_CREATE").
					With("account_id", acc.ID.String()).
					Wrapf(err, "failed to persist reconciliation adjustment transaction")
			}

			if err := s.accountRepo.UpdateBalance(txCtx, acc.ID, physicalBalance); err != nil {
				return svcReconcileErr().
					Code("ERR_RECONCILE_BALANCE_UPDATE").
					With("account_id", acc.ID.String()).
					Wrapf(err, "failed to update account balance during reconciliation")
			}

			acc.Balance = physicalBalance
			acc.UpdatedAt = now
			adjTx = newTx
			txIDCopy := newTx.ID
			adjTxID = &txIDCopy
		}

		logEntry := &domain.ReconciliationLog{
			ID:                      domain.NewUUIDv7(),
			DeviceID:                deviceID,
			AccountID:               acc.ID,
			AdjustmentTransactionID: adjTxID,
			PreviousBalance:         previousBalance,
			PhysicalBalance:         physicalBalance,
			Difference:              difference,
			Notes:                   trimmedNotes,
			ReconciledAt:            now,
			CreatedAt:               now,
		}

		if err := logEntry.Validate(); err != nil {
			return svcReconcileErr().
				Code("ERR_RECONCILE_LOG_VALIDATION").
				Wrap(err)
		}

		if err := s.reconcileRepo.CreateLog(txCtx, logEntry); err != nil {
			return svcReconcileErr().
				Code("ERR_RECONCILE_LOG_CREATE").
				With("account_id", acc.ID.String()).
				Wrapf(err, "failed to persist reconciliation audit log")
		}

		isOverAllocated := false
		if s.vaultRepo != nil {
			totalAllocated, err := s.vaultRepo.GetTotalBalanceByAccount(txCtx, acc.ID)
			if err != nil {
				return err
			}
			isOverAllocated = physicalBalance.LessThan(totalAllocated)
		}

		result = &domain.ReconciliationResult{
			Account:               acc,
			PreviousBalance:       previousBalance,
			PhysicalBalance:       physicalBalance,
			Difference:            difference,
			IsOverAllocated:       isOverAllocated,
			AdjustmentTransaction: adjTx,
			Log:                   logEntry,
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return result, nil
}

func (s *reconciliationService) ListReconciliationLogs(
	ctx context.Context,
	deviceID, accountID domain.UUID,
	limit, offset int,
) ([]*domain.ReconciliationLog, int, error) {
	if deviceID.IsZero() || accountID.IsZero() {
		return nil, 0, svcReconcileErr().
			Code("ERR_INVALID_ID").
			Wrapf(domain.ErrInvalidInput, "device_id and account_id are required")
	}

	acc, err := s.accountRepo.GetByID(ctx, accountID)
	if err != nil {
		return nil, 0, err
	}
	if acc == nil {
		return nil, 0, svcReconcileErr().
			Code("ERR_ACCOUNT_NOT_FOUND").
			With("account_id", accountID.String()).
			Wrap(domain.ErrAccountNotFound)
	}

	if limit <= 0 {
		limit = 20
	}
	if offset < 0 {
		offset = 0
	}

	logs, err := s.reconcileRepo.ListLogsByAccount(ctx, accountID, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	total, err := s.reconcileRepo.CountLogsByAccount(ctx, accountID)
	if err != nil {
		return nil, 0, err
	}

	return logs, total, nil
}
