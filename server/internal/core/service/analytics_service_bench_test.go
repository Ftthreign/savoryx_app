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
)

func BenchmarkAnalyticsService_GetCategoryBreakdownCached(b *testing.B) {
	ctx := context.Background()
	deviceID := domain.NewUUIDv7()
	catID := domain.NewUUIDv7()
	repo := fakes.NewInMemoryAnalyticsRepository(nil, nil, nil)
	repo.SeededBreakdown = []*domain.CategorySpendingRow{
		{
			CategoryID:       &catID,
			CategoryName:     "Food",
			TotalAmount:      decimal.NewFromInt(1250000),
			TransactionCount: 25,
		},
	}

	svc := service.NewAnalyticsService(
		repo,
		service.WithAnalyticsCache(cache.NewMemoryAnalyticsCache(cache.DefaultAnalyticsCacheTTL)),
	)

	start := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	end := time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC)

	// Warm cache before loop.
	if _, err := svc.GetCategoryBreakdown(ctx, deviceID, start, end); err != nil {
		b.Fatalf("warmup failed: %v", err)
	}

	for b.Loop() {
		_, _ = svc.GetCategoryBreakdown(ctx, deviceID, start, end)
	}
}
