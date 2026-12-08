package service_test

import (
	"context"
	"sync"
	"sync/atomic"
	"testing"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestDebtService_SettlementAndConcurrency(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()

	t.Run("partial then full LENT settlement increments account and creates ledger tx", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		debtRepo := fakes.NewInMemoryDebtRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		txMgr := &fakes.SerializedTxManager{}
		svc := service.NewDebtService(debtRepo, accRepo, txRepo, txMgr)

		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accountID,
			Name:     "BCA Main",
			Type:     domain.AccountTypeBank,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(1000000),
		}))

		created, err := svc.CreateDebt(ctx, &domain.Debt{
			DeviceID:    deviceID,
			PersonName:  "Andi",
			Type:        domain.DebtTypeLent,
			TotalAmount: decimal.NewFromInt(150000),
		})
		require.NoError(t, err)
		assert.True(t, created.RemainingAmount.Equal(decimal.NewFromInt(150000)))

		partial := decimal.NewFromInt(50000)
		outcome1, err := svc.SettleDebt(ctx, deviceID, created.ID, accountID, &partial)
		require.NoError(t, err)
		assert.False(t, outcome1.Debt.IsSettled)
		assert.True(t, outcome1.Debt.RemainingAmount.Equal(decimal.NewFromInt(100000)))

		acc, err := accRepo.GetByID(ctx, accountID)
		require.NoError(t, err)
		assert.True(t, acc.Balance.Equal(decimal.NewFromInt(1050000)))

		// Full settle remaining 100,000 when amount == nil
		outcome2, err := svc.SettleDebt(ctx, deviceID, created.ID, accountID, nil)
		require.NoError(t, err)
		assert.True(t, outcome2.Debt.IsSettled)
		assert.True(t, outcome2.Debt.RemainingAmount.Equal(decimal.Zero))

		acc, err = accRepo.GetByID(ctx, accountID)
		require.NoError(t, err)
		assert.True(t, acc.Balance.Equal(decimal.NewFromInt(1150000)))

		txRecord, err := txRepo.GetByID(ctx, outcome2.SettlementTransactionID)
		require.NoError(t, err)
		assert.Equal(t, domain.TransactionTypeIncome, txRecord.Type)
		assert.True(t, txRecord.IsTalangan)
	})

	t.Run("BORROWED settlement deducts balance and rejects insufficient funds", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		debtRepo := fakes.NewInMemoryDebtRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		txMgr := &fakes.SerializedTxManager{}
		svc := service.NewDebtService(debtRepo, accRepo, txRepo, txMgr)

		accID := domain.NewUUIDv7()
		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accID,
			Name:     "Kas",
			Type:     domain.AccountTypeCash,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(100000),
		}))

		debt, err := svc.CreateDebt(ctx, &domain.Debt{
			DeviceID:    deviceID,
			PersonName:  "Budi",
			Type:        domain.DebtTypeBorrowed,
			TotalAmount: decimal.NewFromInt(250000),
		})
		require.NoError(t, err)

		excess := decimal.NewFromInt(200000)
		_, err = svc.SettleDebt(ctx, deviceID, debt.ID, accID, &excess)
		assert.ErrorIs(t, err, domain.ErrInsufficientBalance)

		validPay := decimal.NewFromInt(75000)
		outcome, err := svc.SettleDebt(ctx, deviceID, debt.ID, accID, &validPay)
		require.NoError(t, err)
		assert.True(t, outcome.Debt.RemainingAmount.Equal(decimal.NewFromInt(175000)))

		acc, err := accRepo.GetByID(ctx, accID)
		require.NoError(t, err)
		assert.True(t, acc.Balance.Equal(decimal.NewFromInt(25000)))
	})

	t.Run("concurrent settle attempts allow exactly one settlement without double crediting", func(t *testing.T) {
		t.Parallel()

		accRepo := fakes.NewInMemoryAccountRepository()
		debtRepo := fakes.NewInMemoryDebtRepository()
		txRepo := fakes.NewInMemoryTransactionRepository()
		txMgr := &fakes.SerializedTxManager{}
		svc := service.NewDebtService(debtRepo, accRepo, txRepo, txMgr)

		accID := domain.NewUUIDv7()
		require.NoError(t, accRepo.Create(ctx, &domain.Account{
			ID:       accID,
			Name:     "BCA",
			Type:     domain.AccountTypeBank,
			Currency: "IDR",
			Balance:  decimal.NewFromInt(500000),
		}))

		debt, err := svc.CreateDebt(ctx, &domain.Debt{
			DeviceID:    deviceID,
			PersonName:  "Candra",
			Type:        domain.DebtTypeLent,
			TotalAmount: decimal.NewFromInt(100000),
		})
		require.NoError(t, err)

		var successCount atomic.Int32
		var alreadySettledCount atomic.Int32
		var wg sync.WaitGroup

		for range 5 {
			wg.Add(1)
			go func() {
				defer wg.Done()
				_, callErr := svc.SettleDebt(ctx, deviceID, debt.ID, accID, nil)
				if callErr == nil {
					successCount.Add(1)
				} else {
					alreadySettledCount.Add(1)
				}
			}()
		}
		wg.Wait()

		assert.Equal(t, int32(1), successCount.Load())
		assert.Equal(t, int32(4), alreadySettledCount.Load())

		acc, err := accRepo.GetByID(ctx, accID)
		require.NoError(t, err)
		assert.True(t, acc.Balance.Equal(decimal.NewFromInt(600000)))
	})
}
