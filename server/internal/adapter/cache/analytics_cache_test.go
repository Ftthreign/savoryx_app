package cache_test

import (
	"context"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/cache"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestMemoryAnalyticsCache_PerDeviceIsolationAndDefensiveClone(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	c := cache.NewMemoryAnalyticsCache(cache.DefaultAnalyticsCacheTTL)
	dev1 := domain.NewUUIDv7()
	dev2 := domain.NewUUIDv7()
	catID := domain.NewUUIDv7()

	original := &domain.CategoryBreakdown{
		TotalExpense:      decimal.NewFromInt(500000),
		NeedsTotal:        decimal.NewFromInt(300000),
		WantsTotal:        decimal.NewFromInt(200000),
		NeedsPercentageBP: 6000,
		WantsPercentageBP: 4000,
		Items: []*domain.CategorySpendingItem{
			{
				CategoryID:       &catID,
				CategoryName:     "Groceries",
				TotalAmount:      decimal.NewFromInt(300000),
				PercentageBP:     6000,
				TransactionCount: 4,
			},
		},
	}

	c.SetBreakdown(ctx, dev1, "2026-12-01:2027-01-01", original)

	// Mutate original slice/items after Set to confirm cache isolation.
	original.Items[0].CategoryName = "Tampered"

	// Other device must miss.
	_, foundDev2 := c.GetBreakdown(ctx, dev2, "2026-12-01:2027-01-01")
	assert.False(t, foundDev2)

	// Same device hits and retains unmutated deep clone.
	got, foundDev1 := c.GetBreakdown(ctx, dev1, "2026-12-01:2027-01-01")
	require.True(t, foundDev1)
	require.Len(t, got.Items, 1)
	assert.Equal(t, "Groceries", got.Items[0].CategoryName)

	// Mutating returned object must not affect subsequent reads.
	got.Items[0].CategoryName = "MutatedRead"
	got2, ok2 := c.GetBreakdown(ctx, dev1, "2026-12-01:2027-01-01")
	require.True(t, ok2)
	assert.Equal(t, "Groceries", got2.Items[0].CategoryName)
}

func TestMemoryAnalyticsCache_TTLExpiryAndInvalidation(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	now := time.Date(2026, 12, 8, 12, 0, 0, 0, time.UTC)
	var mu sync.Mutex
	clock := func() time.Time {
		mu.Lock()
		defer mu.Unlock()
		return now
	}
	advance := func(d time.Duration) {
		mu.Lock()
		defer mu.Unlock()
		now = now.Add(d)
	}

	c := cache.NewMemoryAnalyticsCache(15*time.Minute, cache.WithAnalyticsClock(clock))
	dev1 := domain.NewUUIDv7()
	dev2 := domain.NewUUIDv7()

	trend := &domain.MonthlyTrendSummary{
		Months:       12,
		TotalIncome:  decimal.NewFromInt(12000000),
		TotalExpense: decimal.NewFromInt(6000000),
		NetChange:    decimal.NewFromInt(6000000),
		Points: []*domain.MonthlyTrendPoint{
			{Period: "2026-12", IncomeTotal: decimal.NewFromInt(1000000), ExpenseTotal: decimal.NewFromInt(500000)},
		},
	}
	vel := &domain.FinancialVelocity{
		Period:        "2026-12",
		SavingsRateBP: 5000,
	}

	c.SetTrends(ctx, dev1, "months:12", trend)
	c.SetTrends(ctx, dev2, "months:12", trend)
	c.SetVelocity(ctx, dev1, "period:2026-12", vel)

	// Before expiry -> hit
	advance(14 * time.Minute)
	_, ok := c.GetTrends(ctx, dev1, "months:12")
	assert.True(t, ok)

	// Invalidating dev1 clears dev1 without touching dev2
	require.NoError(t, c.InvalidateDevice(ctx, dev1))
	_, okDev1Trend := c.GetTrends(ctx, dev1, "months:12")
	_, okDev1Vel := c.GetVelocity(ctx, dev1, "period:2026-12")
	_, okDev2Trend := c.GetTrends(ctx, dev2, "months:12")
	assert.False(t, okDev1Trend)
	assert.False(t, okDev1Vel)
	assert.True(t, okDev2Trend)

	// Advance past 15m TTL -> dev2 expires automatically
	advance(2 * time.Minute)
	_, okDev2Expired := c.GetTrends(ctx, dev2, "months:12")
	assert.False(t, okDev2Expired)
}

func TestMemoryAnalyticsCache_ConcurrentRaceSafety(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	c := cache.NewMemoryAnalyticsCache(15 * time.Minute)
	devID := domain.NewUUIDv7()

	const workers = 16
	const iterations = 50
	var wg sync.WaitGroup
	wg.Add(workers)

	for w := 0; w < workers; w++ {
		go func(workerIdx int) {
			defer wg.Done()
			key := fmt.Sprintf("months:%d", (workerIdx%4)+1)
			for i := 0; i < iterations; i++ {
				c.SetTrends(ctx, devID, key, &domain.MonthlyTrendSummary{
					Months: 12,
					Points: []*domain.MonthlyTrendPoint{
						{Period: "2026-12", IncomeTotal: decimal.NewFromInt(int64(i + 1))},
					},
				})
				c.GetTrends(ctx, devID, key)
				if i%10 == 0 {
					assert.NoError(t, c.InvalidateDevice(ctx, devID))
				}
			}
		}(w)
	}

	wg.Wait()
}
