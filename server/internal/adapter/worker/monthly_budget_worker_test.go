package worker_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/worker"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestIsMonthEndUTC(t *testing.T) {
	tests := []struct {
		name     string
		ts       time.Time
		expected bool
	}{
		{"Jan 31 UTC is month end", time.Date(2026, 1, 31, 23, 59, 0, 0, time.UTC), true},
		{"Jan 30 UTC is not month end", time.Date(2026, 1, 30, 23, 59, 0, 0, time.UTC), false},
		{"Feb 28 non-leap UTC is month end", time.Date(2025, 2, 28, 23, 59, 0, 0, time.UTC), true},
		{"Feb 28 leap year UTC is not month end", time.Date(2024, 2, 28, 23, 59, 0, 0, time.UTC), false},
		{"Feb 29 leap year UTC is month end", time.Date(2024, 2, 29, 23, 59, 0, 0, time.UTC), true},
		{"Apr 30 UTC is month end", time.Date(2026, 4, 30, 23, 59, 0, 0, time.UTC), true},
		{"Apr 29 UTC is not month end", time.Date(2026, 4, 29, 23, 59, 0, 0, time.UTC), false},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			assert.Equal(t, tc.expected, worker.IsMonthEndUTC(tc.ts))
		})
	}
}

func TestMonthlyBudgetWorker_FinalizeMonth(t *testing.T) {
	ctx := context.Background()

	t.Run("skips non-month-end dates", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo, &fakes.SerializedTxManager{})
		deviceID := domain.NewUUIDv7()
		catID := domain.NewUUIDv7()

		_, err := repo.Upsert(ctx, &domain.Budget{
			ID:              domain.NewUUIDv7(),
			DeviceID:        deviceID,
			CategoryID:      catID,
			Period:          "2026-01",
			AllocatedAmount: decimal.NewFromInt(1000),
			SpentAmount:     decimal.NewFromInt(400),
			IsActive:        true,
		})
		require.NoError(t, err)

		w := worker.NewMonthlyBudgetWorker(
			repo,
			svc,
			worker.WithMonthlyClock(func() time.Time {
				return time.Date(2026, 1, 30, 23, 59, 0, 0, time.UTC)
			}),
		)

		require.NoError(t, w.FinalizeMonth(ctx))

		nextBudgets, err := repo.ListByPeriod(ctx, deviceID, "2026-02")
		require.NoError(t, err)
		assert.Empty(t, nextBudgets)
	})

	t.Run("finalizes Jan 31 safely into 2026-02 idempotently across multiple devices", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo, &fakes.SerializedTxManager{})

		dev1 := domain.NewUUIDv7()
		dev2 := domain.NewUUIDv7()
		catFood := domain.NewUUIDv7()
		catRent := domain.NewUUIDv7()

		// dev1: +300 surplus
		_, err := repo.Upsert(ctx, &domain.Budget{
			ID:              domain.NewUUIDv7(),
			DeviceID:        dev1,
			CategoryID:      catFood,
			Period:          "2026-01",
			AllocatedAmount: decimal.NewFromInt(1000),
			SpentAmount:     decimal.NewFromInt(700),
			IsActive:        true,
		})
		require.NoError(t, err)

		// dev2: -250 deficit
		_, err = repo.Upsert(ctx, &domain.Budget{
			ID:              domain.NewUUIDv7(),
			DeviceID:        dev2,
			CategoryID:      catRent,
			Period:          "2026-01",
			AllocatedAmount: decimal.NewFromInt(2000),
			SpentAmount:     decimal.NewFromInt(2250),
			IsActive:        true,
		})
		require.NoError(t, err)

		w := worker.NewMonthlyBudgetWorker(
			repo,
			svc,
			worker.WithMonthlyClock(func() time.Time {
				return time.Date(2026, 1, 31, 23, 59, 0, 0, time.UTC)
			}),
		)

		// Run twice to assert idempotency.
		require.NoError(t, w.FinalizeMonth(ctx))
		require.NoError(t, w.FinalizeMonth(ctx))

		feb1, err := repo.ListByPeriod(ctx, dev1, "2026-02")
		require.NoError(t, err)
		require.Len(t, feb1, 1)
		assert.Equal(t, "1000", feb1[0].AllocatedAmount.String())
		assert.Equal(t, "300", feb1[0].RolloverAmount.String())

		feb2, err := repo.ListByPeriod(ctx, dev2, "2026-02")
		require.NoError(t, err)
		require.Len(t, feb2, 1)
		assert.Equal(t, "2000", feb2[0].AllocatedAmount.String())
		assert.Equal(t, "-250", feb2[0].RolloverAmount.String())

		// Ensure Jan 31 AddDate overflow into 2026-03 did NOT occur.
		mar1, err := repo.ListByPeriod(ctx, dev1, "2026-03")
		require.NoError(t, err)
		assert.Empty(t, mar1)
	})
}

func TestMonthlyBudgetWorker_Lifecycle(t *testing.T) {
	t.Run("start and graceful stop", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo)
		w := worker.NewMonthlyBudgetWorker(repo, svc)

		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()

		require.NoError(t, w.Start(ctx))
		assert.True(t, w.IsRunning())

		// Calling Start while already running is idempotent.
		require.NoError(t, w.Start(ctx))
		assert.True(t, w.IsRunning())

		select {
		case <-w.Stop():
		case <-time.After(2 * time.Second):
			t.Fatal("timed out waiting for worker Stop")
		}
		assert.False(t, w.IsRunning())

		// Calling Stop when already stopped returns already-closed channel.
		select {
		case <-w.Stop():
		case <-time.After(500 * time.Millisecond):
			t.Fatal("expected immediate return on second Stop")
		}
	})

	t.Run("rejects invalid cron schedule", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo)
		w := worker.NewMonthlyBudgetWorker(repo, svc, worker.WithMonthlySchedule("not-a-cron"))

		err := w.Start(context.Background())
		assert.Error(t, err)
		assert.False(t, w.IsRunning())
	})

	t.Run("stops cleanly when parent context cancels", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo)
		w := worker.NewMonthlyBudgetWorker(repo, svc)

		ctx, cancel := context.WithCancel(context.Background())
		require.NoError(t, w.Start(ctx))
		assert.True(t, w.IsRunning())

		cancel()
		require.Eventually(t, func() bool {
			return !w.IsRunning()
		}, 2*time.Second, 20*time.Millisecond)
	})
}
