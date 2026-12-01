package service_test

import (
	"context"
	"errors"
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

func TestVaultService_CRUDAndAllocations(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	vaultRepo := fakes.NewInMemoryVaultRepository()
	txMgr := &fakes.SerializedTxManager{}
	svc := service.NewVaultService(vaultRepo, accRepo, txMgr)

	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accountID,
		Name:     "BCA Main",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(1000000),
	}))

	t.Run("create vault and allocate within safe-to-spend", func(t *testing.T) {
		target := decimal.NewFromInt(5000000)
		created, err := svc.CreateVault(ctx, &domain.Vault{
			DeviceID:     deviceID,
			AccountID:    accountID,
			Name:         "Emergency Fund",
			TargetAmount: &target,
		})
		require.NoError(t, err)
		assert.Equal(t, "Emergency Fund", created.Name)
		assert.True(t, created.CurrentBalance.Equal(decimal.Zero))

		allocated, err := svc.AllocateToVault(ctx, deviceID, created.ID, decimal.NewFromInt(600000))
		require.NoError(t, err)
		assert.True(t, allocated.CurrentBalance.Equal(decimal.NewFromInt(600000)))

		// Attempt over-allocation (600k + 500k > 1000k)
		_, err = svc.AllocateToVault(ctx, deviceID, created.ID, decimal.NewFromInt(500000))
		require.ErrorIs(t, err, domain.ErrInsufficientSafeToSpend)

		// Delete non-zero vault must fail
		err = svc.DeleteVault(ctx, deviceID, created.ID)
		require.ErrorIs(t, err, domain.ErrVaultNonZeroBalance)

		// Withdraw full balance then delete
		withdrawn, err := svc.WithdrawFromVault(ctx, deviceID, created.ID, decimal.NewFromInt(600000))
		require.NoError(t, err)
		assert.True(t, withdrawn.CurrentBalance.Equal(decimal.Zero))

		err = svc.DeleteVault(ctx, deviceID, created.ID)
		require.NoError(t, err)
	})

	t.Run("locked vault denies withdrawal", func(t *testing.T) {
		lockedVault, err := svc.CreateVault(ctx, &domain.Vault{
			DeviceID:       deviceID,
			AccountID:      accountID,
			Name:           "Tax Reserve",
			CurrentBalance: decimal.NewFromInt(200000),
			IsLocked:       true,
		})
		require.NoError(t, err)

		_, err = svc.WithdrawFromVault(ctx, deviceID, lockedVault.ID, decimal.NewFromInt(50000))
		require.ErrorIs(t, err, domain.ErrVaultLocked)
	})

	t.Run("list vaults returns accurate safe-to-spend summary", func(t *testing.T) {
		summary, totalCount, err := svc.ListVaultsByAccount(ctx, deviceID, accountID, 20, 0)
		require.NoError(t, err)
		assert.Equal(t, 1, totalCount)
		assert.True(t, summary.AccountBalance.Equal(decimal.NewFromInt(1000000)))
		assert.True(t, summary.TotalAllocated.Equal(decimal.NewFromInt(200000)))
		assert.True(t, summary.SafeToSpend.Equal(decimal.NewFromInt(800000)))
		assert.False(t, summary.IsOverAllocated)
	})
}

func TestVaultService_ConcurrentAllocationInvariant(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	vaultRepo := fakes.NewInMemoryVaultRepository()
	txMgr := &fakes.SerializedTxManager{}
	svc := service.NewVaultService(vaultRepo, accRepo, txMgr)

	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accountID,
		Name:     "Joint Account",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(500000),
	}))

	v, err := svc.CreateVault(ctx, &domain.Vault{
		DeviceID:  deviceID,
		AccountID: accountID,
		Name:      "Concurrent Goal",
	})
	require.NoError(t, err)

	// 10 parallel goroutines each try to allocate 200,000 on a 500,000 balance.
	// Only 2 should succeed (total = 400,000 <= 500,000); 8 must fail with ErrInsufficientSafeToSpend.
	const workers = 10
	allocAmount := decimal.NewFromInt(200000)

	var wg sync.WaitGroup
	var successCount atomic.Int32
	var insufficientCount atomic.Int32

	for range workers {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, allocErr := svc.AllocateToVault(ctx, deviceID, v.ID, allocAmount)
			if allocErr == nil {
				successCount.Add(1)
			} else if errors.Is(allocErr, domain.ErrInsufficientSafeToSpend) {
				insufficientCount.Add(1)
			} else {
				t.Errorf("unexpected error: %v", allocErr)
			}
		}()
	}
	wg.Wait()

	assert.Equal(t, int32(2), successCount.Load())
	assert.Equal(t, int32(8), insufficientCount.Load())

	finalVault, err := vaultRepo.GetByID(ctx, v.ID)
	require.NoError(t, err)
	assert.True(t, finalVault.CurrentBalance.Equal(decimal.NewFromInt(400000)))
}
