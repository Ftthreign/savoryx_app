package service_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/cache"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestAnalyticsService_GetCategoryBreakdown(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	deviceID := domain.NewUUIDv7()
	catNeeds := domain.NewUUIDv7()
	catWants := domain.NewUUIDv7()

	start := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	end := time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC)

	t.Run("computes Needs vs Wants ratio and category basis points with read-through cache", func(t *testing.T) {
		t.Parallel()

		repo := fakes.NewInMemoryAnalyticsRepository(nil, nil, nil)
		repo.SeededBreakdown = []*domain.CategorySpendingRow{
			{
				CategoryID:       &catNeeds,
				CategoryName:     "Groceries",
				Icon:             "cart",
				ColorHex:         "#8DB355",
				IsWants:          false,
				TotalAmount:      decimal.NewFromInt(750000),
				TransactionCount: 10,
			},
			{
				CategoryID:       &catWants,
				CategoryName:     "Coffee",
				Icon:             "coffee",
				ColorHex:         "#D90000",
				IsWants:          true,
				TotalAmount:      decimal.NewFromInt(250000),
				TransactionCount: 5,
			},
		}

		c := cache.NewMemoryAnalyticsCache(cache.DefaultAnalyticsCacheTTL)
		svc := service.NewAnalyticsService(repo, service.WithAnalyticsCache(c))

		got, err := svc.GetCategoryBreakdown(ctx, deviceID, start, end)
		require.NoError(t, err)
		assert.Equal(t, "1000000", got.TotalExpense.String())
		assert.Equal(t, "750000", got.NeedsTotal.String())
		assert.Equal(t, "250000", got.WantsTotal.String())
		assert.Equal(t, int64(7500), got.NeedsPercentageBP)
		assert.Equal(t, int64(2500), got.WantsPercentageBP)
		require.Len(t, got.Items, 2)
		assert.Equal(t, int64(7500), got.Items[0].PercentageBP)
		assert.Equal(t, int64(2500), got.Items[1].PercentageBP)

		// Verify read-through hit even if repository changes underneath.
		repo.SeededBreakdown = []*domain.CategorySpendingRow{}
		cached, err := svc.GetCategoryBreakdown(ctx, deviceID, start, end)
		require.NoError(t, err)
		assert.Equal(t, "1000000", cached.TotalExpense.String())

		// After invalidation, recomputes from updated repo.
		require.NoError(t, c.InvalidateDevice(ctx, deviceID))
		fresh, err := svc.GetCategoryBreakdown(ctx, deviceID, start, end)
		require.NoError(t, err)
		assert.Equal(t, "0", fresh.TotalExpense.String())
		assert.Equal(t, int64(0), fresh.NeedsPercentageBP)
	})

	t.Run("rejects invalid device ID and invalid date range", func(t *testing.T) {
		t.Parallel()

		svc := service.NewAnalyticsService(fakes.NewInMemoryAnalyticsRepository(nil, nil, nil))

		_, err := svc.GetCategoryBreakdown(ctx, domain.UUID{}, start, end)
		assert.ErrorIs(t, err, domain.ErrInvalidInput)

		_, err = svc.GetCategoryBreakdown(ctx, deviceID, end, start)
		assert.ErrorIs(t, err, domain.ErrInvalidDateRange)
	})
}

func TestAnalyticsService_GetMonthlyTrends(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	deviceID := domain.NewUUIDv7()
	refDate := time.Date(2026, 3, 15, 0, 0, 0, 0, time.UTC)

	repo := fakes.NewInMemoryAnalyticsRepository(nil, nil, nil)
	repo.SeededTrends = []*domain.MonthlyTrendRow{
		{
			MonthStart:       time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC),
			IncomeTotal:      decimal.NewFromInt(10000000),
			ExpenseTotal:     decimal.NewFromInt(4000000),
			TransactionCount: 12,
		},
		// 2026-02 omitted intentionally to test zero gap-filling
		{
			MonthStart:       time.Date(2026, 3, 1, 0, 0, 0, 0, time.UTC),
			IncomeTotal:      decimal.NewFromInt(8000000),
			ExpenseTotal:     decimal.NewFromInt(10000000),
			TransactionCount: 18,
		},
	}

	svc := service.NewAnalyticsService(repo)

	summary, err := svc.GetMonthlyTrends(ctx, deviceID, 3, refDate)
	require.NoError(t, err)
	assert.Equal(t, 3, summary.Months)
	assert.Equal(t, "18000000", summary.TotalIncome.String())
	assert.Equal(t, "14000000", summary.TotalExpense.String())
	assert.Equal(t, "4000000", summary.NetChange.String())
	require.Len(t, summary.Points, 3)

	assert.Equal(t, "2026-01", summary.Points[0].Period)
	assert.Equal(t, int64(6000), summary.Points[0].SavingsRateBP)

	assert.Equal(t, "2026-02", summary.Points[1].Period)
	assert.Equal(t, "0", summary.Points[1].IncomeTotal.String())
	assert.Equal(t, "0", summary.Points[1].ExpenseTotal.String())
	assert.Equal(t, int64(0), summary.Points[1].SavingsRateBP)

	assert.Equal(t, "2026-03", summary.Points[2].Period)
	assert.Equal(t, "-2000000", summary.Points[2].NetCashflow.String())
	assert.Equal(t, int64(-2500), summary.Points[2].SavingsRateBP)

	_, err = svc.GetMonthlyTrends(ctx, deviceID, 25, refDate)
	assert.ErrorIs(t, err, domain.ErrInvalidMonthsWindow)
}

func TestAnalyticsService_GetFinancialVelocity(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	deviceID := domain.NewUUIDv7()

	accRepo := fakes.NewInMemoryAccountRepository()
	catRepo := fakes.NewInMemoryCategoryRepository()
	txRepo := fakes.NewInMemoryTransactionRepository()

	accID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accID,
		Name:     "Main Bank",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(12000000),
	}))

	catNeedsID := domain.NewUUIDv7()
	catWantsID := domain.NewUUIDv7()
	require.NoError(t, catRepo.Create(ctx, &domain.Category{ID: catNeedsID, Name: "Bills", Icon: "bolt", Color: "#8DB355", IsWants: false}))
	require.NoError(t, catRepo.Create(ctx, &domain.Category{ID: catWantsID, Name: "Travel", Icon: "plane", Color: "#D90000", IsWants: true}))

	// Earlier in quarter (2026-10): +4,000,000 income
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		Type:               domain.TransactionTypeIncome,
		Amount:             decimal.NewFromInt(4000000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(4000000),
		TransactionDate:    time.Date(2026, 10, 5, 10, 0, 0, 0, time.UTC),
	}))

	// Target month (2026-12): +6,000,000 income, -1,500,000 needs, -1,500,000 wants (net month +3,000,000, quarter net +7,000,000 -> prior net worth = 5,000,000)
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		Type:               domain.TransactionTypeIncome,
		Amount:             decimal.NewFromInt(6000000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(6000000),
		TransactionDate:    time.Date(2026, 12, 1, 10, 0, 0, 0, time.UTC),
	}))
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		CategoryID:         &catNeedsID,
		Type:               domain.TransactionTypeExpense,
		Amount:             decimal.NewFromInt(1500000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(1500000),
		TransactionDate:    time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC),
	}))
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		CategoryID:         &catWantsID,
		Type:               domain.TransactionTypeExpense,
		Amount:             decimal.NewFromInt(1500000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(1500000),
		TransactionDate:    time.Date(2026, 12, 8, 10, 0, 0, 0, time.UTC),
	}))

	repo := fakes.NewInMemoryAnalyticsRepository(txRepo, catRepo, accRepo)
	svc := service.NewAnalyticsService(repo)

	refDate := time.Date(2026, 12, 10, 12, 0, 0, 0, time.UTC) // 10 elapsed days out of 31
	vel, err := svc.GetFinancialVelocity(ctx, deviceID, "2026-12", refDate)
	require.NoError(t, err)

	assert.Equal(t, "2026-12", vel.Period)
	assert.Equal(t, "12000000", vel.CurrentNetWorth.String())
	assert.Equal(t, "5000000", vel.PriorQuarterNetWorth.String())
	assert.Equal(t, int64(14000), vel.NetWorthVelocityBP) // 7M / 5M = +140.00% = 14000 bps
	assert.Equal(t, int64(5000), vel.SavingsRateBP)       // (6M - 3M) / 6M = 50.00% = 5000 bps
	assert.Equal(t, int64(5000), vel.NeedsPercentageBP)
	assert.Equal(t, int64(5000), vel.WantsPercentageBP)
	assert.Equal(t, 10, vel.ElapsedDays)
	assert.Equal(t, 31, vel.TotalDays)
	assert.Equal(t, "300000", vel.AverageDailySpend.String())
	assert.Equal(t, "9300000", vel.ProjectedMonthEndSpend.String())

	_, err = svc.GetFinancialVelocity(ctx, deviceID, "2026-13", refDate)
	assert.ErrorIs(t, err, domain.ErrInvalidBudgetPeriod)
}
