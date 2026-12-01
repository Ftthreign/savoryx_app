package service_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestReconciliationService_ReconcileAccount(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	deviceID := domain.NewUUIDv7()

	t.Run("surplus creates positive adjustment transaction and updates balance", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		vaultRepo := fakes.NewInMemoryVaultRepository()
		recRepo := fakes.NewInMemoryReconciliationRepository()
		svc := service.NewReconciliationService(recRepo, accRepo, txRepo, vaultRepo, &fakes.SerializedTxManager{})

		accID := domain.NewUUIDv7()
		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accID,
			Name:     "Wallet",
			Type:     domain.AccountTypeCash,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(500000),
		}))

		// Seed historical transaction to verify ledger immutability
		histTxID := domain.NewUUIDv7()
		catID := domain.NewUUIDv7()
		require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
			ID:                 histTxID,
			AccountID:          accID,
			CategoryID:         &catID,
			Type:               domain.TransactionTypeExpense,
			Amount:             decimal.NewFromInt(25000),
			Currency:           "IDR",
			ExchangeRateToBase: decimal.NewFromInt(1),
			BaseAmount:         decimal.NewFromInt(25000),
			Note:               "Coffee",
			TransactionDate:    time.Now().UTC().Add(-24 * time.Hour),
		}))

		res, err := svc.ReconcileAccount(ctx, deviceID, accID, decimal.NewFromInt(575000), "Found extra cash")
		require.NoError(t, err)
		assert.True(t, res.PreviousBalance.Equal(decimal.NewFromInt(500000)))
		assert.True(t, res.PhysicalBalance.Equal(decimal.NewFromInt(575000)))
		assert.True(t, res.Difference.Equal(decimal.NewFromInt(75000)))
		assert.False(t, res.IsOverAllocated)
		require.NotNil(t, res.AdjustmentTransaction)
		assert.Equal(t, domain.TransactionTypeReconciliationAdjustment, res.AdjustmentTransaction.Type)
		assert.True(t, res.AdjustmentTransaction.Amount.Equal(decimal.NewFromInt(75000)))
		assert.Contains(t, res.AdjustmentTransaction.Note, "RECONCILIATION_SURPLUS")

		// Verify account balance updated
		updatedAcc, err := accRepo.GetByID(ctx, accID)
		require.NoError(t, err)
		assert.True(t, updatedAcc.Balance.Equal(decimal.NewFromInt(575000)))

		// Verify historical transaction remains untouched
		histTx, err := txRepo.GetByID(ctx, histTxID)
		require.NoError(t, err)
		assert.True(t, histTx.Amount.Equal(decimal.NewFromInt(25000)))
	})

	t.Run("deficit creates positive abs adjustment transaction and flags over-allocated vaults", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		vaultRepo := fakes.NewInMemoryVaultRepository()
		recRepo := fakes.NewInMemoryReconciliationRepository()
		svc := service.NewReconciliationService(recRepo, accRepo, txRepo, vaultRepo, &fakes.SerializedTxManager{})

		accID := domain.NewUUIDv7()
		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accID,
			Name:     "Bank",
			Type:     domain.AccountTypeBank,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(1000000),
		}))
		require.NoError(t, vaultRepo.Create(ctx, &domain.Vault{
			ID:             domain.NewUUIDv7(),
			DeviceID:       deviceID,
			AccountID:      accID,
			Name:           "Tax",
			CurrentBalance: decimal.NewFromInt(850000),
		}))

		res, err := svc.ReconcileAccount(ctx, deviceID, accID, decimal.NewFromInt(800000), "Unaccounted fee")
		require.NoError(t, err)
		assert.True(t, res.Difference.Equal(decimal.NewFromInt(-200000)))
		assert.True(t, res.IsOverAllocated)
		require.NotNil(t, res.AdjustmentTransaction)
		assert.True(t, res.AdjustmentTransaction.Amount.Equal(decimal.NewFromInt(200000)))
		assert.Contains(t, res.AdjustmentTransaction.Note, "RECONCILIATION_DEFICIT")
	})

	t.Run("exact match records audit log without creating adjustment transaction", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		vaultRepo := fakes.NewInMemoryVaultRepository()
		recRepo := fakes.NewInMemoryReconciliationRepository()
		svc := service.NewReconciliationService(recRepo, accRepo, txRepo, vaultRepo, &fakes.SerializedTxManager{})

		accID := domain.NewUUIDv7()
		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accID,
			Name:     "Exact",
			Type:     domain.AccountTypeCash,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(300000),
		}))

		res, err := svc.ReconcileAccount(ctx, deviceID, accID, decimal.NewFromInt(300000), "Monthly check")
		require.NoError(t, err)
		assert.True(t, res.Difference.IsZero())
		assert.Nil(t, res.AdjustmentTransaction)
		require.NotNil(t, res.Log)
		assert.Nil(t, res.Log.AdjustmentTransactionID)

		logs, total, err := svc.ListReconciliationLogs(ctx, deviceID, accID, 10, 0)
		require.NoError(t, err)
		assert.Equal(t, 1, total)
		assert.Len(t, logs, 1)
	})

	t.Run("negative physical balance is rejected", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		vaultRepo := fakes.NewInMemoryVaultRepository()
		recRepo := fakes.NewInMemoryReconciliationRepository()
		svc := service.NewReconciliationService(recRepo, accRepo, txRepo, vaultRepo)

		_, err := svc.ReconcileAccount(ctx, deviceID, domain.NewUUIDv7(), decimal.NewFromInt(-10), "")
		require.ErrorIs(t, err, domain.ErrInvalidInput)
	})
}
