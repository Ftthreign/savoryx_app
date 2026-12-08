package cache_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/cache"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

func BenchmarkMemoryAnalyticsCache_GetBreakdownHit(b *testing.B) {
	ctx := context.Background()
	c := cache.NewMemoryAnalyticsCache(15 * time.Minute)
	devID := domain.NewUUIDv7()
	catID := domain.NewUUIDv7()

	c.SetBreakdown(ctx, devID, "2026-12-01:2027-01-01", &domain.CategoryBreakdown{
		TotalExpense: decimal.NewFromInt(5000000),
		Items: []*domain.CategorySpendingItem{
			{CategoryID: &catID, CategoryName: "Food", TotalAmount: decimal.NewFromInt(2500000), PercentageBP: 5000},
			{CategoryID: &catID, CategoryName: "Transport", TotalAmount: decimal.NewFromInt(2500000), PercentageBP: 5000},
		},
	})

	for b.Loop() {
		_, _ = c.GetBreakdown(ctx, devID, "2026-12-01:2027-01-01")
	}
}

func BenchmarkMemoryAnalyticsCache_GetTrendsHit(b *testing.B) {
	ctx := context.Background()
	c := cache.NewMemoryAnalyticsCache(15 * time.Minute)
	devID := domain.NewUUIDv7()

	points := make([]*domain.MonthlyTrendPoint, 0, 12)
	for i := 0; i < 12; i++ {
		points = append(points, &domain.MonthlyTrendPoint{
			Period:       "2026-12",
			IncomeTotal:  decimal.NewFromInt(10000000),
			ExpenseTotal: decimal.NewFromInt(6000000),
			NetCashflow:  decimal.NewFromInt(4000000),
		})
	}
	c.SetTrends(ctx, devID, "months:12", &domain.MonthlyTrendSummary{
		Months: 12,
		Points: points,
	})

	for b.Loop() {
		_, _ = c.GetTrends(ctx, devID, "months:12")
	}
}
