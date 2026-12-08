package cache

import (
	"context"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

const (
	// DefaultAnalyticsCacheTTL caches aggregated analytics responses for 15 minutes per device.
	DefaultAnalyticsCacheTTL = 15 * time.Minute
)

// AnalyticsCacheOption customizes MemoryAnalyticsCache construction.
type AnalyticsCacheOption func(*MemoryAnalyticsCache)

// WithAnalyticsClock overrides the wall clock used for TTL checks (intended for tests).
func WithAnalyticsClock(nowFn func() time.Time) AnalyticsCacheOption {
	return func(c *MemoryAnalyticsCache) {
		if nowFn != nil {
			c.nowFunc = nowFn
		}
	}
}

type analyticsCacheEntry[T any] struct {
	value     T
	expiresAt time.Time
}

// MemoryAnalyticsCache stores per-device pre-aggregated analytics metrics with TTL eviction and defensive copies.
type MemoryAnalyticsCache struct {
	mu         sync.RWMutex
	defaultTTL time.Duration
	nowFunc    func() time.Time

	breakdowns map[domain.UUID]map[string]analyticsCacheEntry[*domain.CategoryBreakdown]
	trends     map[domain.UUID]map[string]analyticsCacheEntry[*domain.MonthlyTrendSummary]
	velocities map[domain.UUID]map[string]analyticsCacheEntry[*domain.FinancialVelocity]
}

// NewMemoryAnalyticsCache creates a thread-safe in-memory analytics cache.
func NewMemoryAnalyticsCache(ttl time.Duration, opts ...AnalyticsCacheOption) *MemoryAnalyticsCache {
	if ttl <= 0 {
		ttl = DefaultAnalyticsCacheTTL
	}
	c := &MemoryAnalyticsCache{
		defaultTTL: ttl,
		nowFunc:    func() time.Time { return time.Now().UTC() },
		breakdowns: make(map[domain.UUID]map[string]analyticsCacheEntry[*domain.CategoryBreakdown]),
		trends:     make(map[domain.UUID]map[string]analyticsCacheEntry[*domain.MonthlyTrendSummary]),
		velocities: make(map[domain.UUID]map[string]analyticsCacheEntry[*domain.FinancialVelocity]),
	}
	for _, opt := range opts {
		if opt != nil {
			opt(c)
		}
	}
	return c
}

func (c *MemoryAnalyticsCache) GetBreakdown(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
) (*domain.CategoryBreakdown, bool) {
	if ctx != nil && ctx.Err() != nil {
		return nil, false
	}
	return getPartitioned(&c.mu, c.breakdowns, deviceID, cacheKey, c.nowFunc(), cloneCategoryBreakdown)
}

func (c *MemoryAnalyticsCache) SetBreakdown(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
	data *domain.CategoryBreakdown,
) {
	if (ctx != nil && ctx.Err() != nil) || deviceID.IsZero() || cacheKey == "" || data == nil {
		return
	}
	setPartitioned(&c.mu, c.breakdowns, deviceID, cacheKey, data, c.nowFunc(), c.defaultTTL, cloneCategoryBreakdown)
}

func (c *MemoryAnalyticsCache) GetTrends(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
) (*domain.MonthlyTrendSummary, bool) {
	if ctx != nil && ctx.Err() != nil {
		return nil, false
	}
	return getPartitioned(&c.mu, c.trends, deviceID, cacheKey, c.nowFunc(), cloneMonthlyTrendSummary)
}

func (c *MemoryAnalyticsCache) SetTrends(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
	data *domain.MonthlyTrendSummary,
) {
	if (ctx != nil && ctx.Err() != nil) || deviceID.IsZero() || cacheKey == "" || data == nil {
		return
	}
	setPartitioned(&c.mu, c.trends, deviceID, cacheKey, data, c.nowFunc(), c.defaultTTL, cloneMonthlyTrendSummary)
}

func (c *MemoryAnalyticsCache) GetVelocity(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
) (*domain.FinancialVelocity, bool) {
	if ctx != nil && ctx.Err() != nil {
		return nil, false
	}
	return getPartitioned(&c.mu, c.velocities, deviceID, cacheKey, c.nowFunc(), cloneFinancialVelocity)
}

func (c *MemoryAnalyticsCache) SetVelocity(
	ctx context.Context,
	deviceID domain.UUID,
	cacheKey string,
	data *domain.FinancialVelocity,
) {
	if (ctx != nil && ctx.Err() != nil) || deviceID.IsZero() || cacheKey == "" || data == nil {
		return
	}
	setPartitioned(&c.mu, c.velocities, deviceID, cacheKey, data, c.nowFunc(), c.defaultTTL, cloneFinancialVelocity)
}

func (c *MemoryAnalyticsCache) InvalidateDevice(ctx context.Context, deviceID domain.UUID) error {
	if ctx != nil {
		if err := ctx.Err(); err != nil {
			return err
		}
	}
	if deviceID.IsZero() {
		return nil
	}

	c.mu.Lock()
	delete(c.breakdowns, deviceID)
	delete(c.trends, deviceID)
	delete(c.velocities, deviceID)
	c.mu.Unlock()
	return nil
}

func (c *MemoryAnalyticsCache) InvalidateAll(ctx context.Context) error {
	if ctx != nil {
		if err := ctx.Err(); err != nil {
			return err
		}
	}

	c.mu.Lock()
	clear(c.breakdowns)
	clear(c.trends)
	clear(c.velocities)
	c.mu.Unlock()
	return nil
}

func getPartitioned[T any](
	mu *sync.RWMutex,
	store map[domain.UUID]map[string]analyticsCacheEntry[T],
	deviceID domain.UUID,
	cacheKey string,
	now time.Time,
	clone func(T) T,
) (T, bool) {
	var zero T
	if deviceID.IsZero() || cacheKey == "" {
		return zero, false
	}

	mu.RLock()
	bucket, ok := store[deviceID]
	if !ok {
		mu.RUnlock()
		return zero, false
	}
	entry, found := bucket[cacheKey]
	if !found || !now.Before(entry.expiresAt) {
		mu.RUnlock()
		return zero, false
	}
	copied := clone(entry.value)
	mu.RUnlock()
	return copied, true
}

func setPartitioned[T any](
	mu *sync.RWMutex,
	store map[domain.UUID]map[string]analyticsCacheEntry[T],
	deviceID domain.UUID,
	cacheKey string,
	value T,
	now time.Time,
	ttl time.Duration,
	clone func(T) T,
) {
	copied := clone(value)
	expiresAt := now.Add(ttl)

	mu.Lock()
	bucket, ok := store[deviceID]
	if !ok {
		bucket = make(map[string]analyticsCacheEntry[T])
		store[deviceID] = bucket
	}
	// Sweep expired keys in this device partition during writes to prevent stale growth.
	for k, existing := range bucket {
		if !now.Before(existing.expiresAt) {
			delete(bucket, k)
		}
	}
	bucket[cacheKey] = analyticsCacheEntry[T]{
		value:     copied,
		expiresAt: expiresAt,
	}
	mu.Unlock()
}

func cloneCategoryBreakdown(src *domain.CategoryBreakdown) *domain.CategoryBreakdown {
	if src == nil {
		return nil
	}
	cp := *src
	if src.Items != nil {
		cp.Items = make([]*domain.CategorySpendingItem, 0, len(src.Items))
		for _, item := range src.Items {
			if item == nil {
				continue
			}
			itemCopy := *item
			if item.CategoryID != nil {
				catID := *item.CategoryID
				itemCopy.CategoryID = &catID
			}
			cp.Items = append(cp.Items, &itemCopy)
		}
	}
	return &cp
}

func cloneMonthlyTrendSummary(src *domain.MonthlyTrendSummary) *domain.MonthlyTrendSummary {
	if src == nil {
		return nil
	}
	cp := *src
	if src.Points != nil {
		cp.Points = make([]*domain.MonthlyTrendPoint, 0, len(src.Points))
		for _, pt := range src.Points {
			if pt == nil {
				continue
			}
			ptCopy := *pt
			cp.Points = append(cp.Points, &ptCopy)
		}
	}
	return &cp
}

func cloneFinancialVelocity(src *domain.FinancialVelocity) *domain.FinancialVelocity {
	if src == nil {
		return nil
	}
	cp := *src
	return &cp
}

var _ port.AnalyticsCache = (*MemoryAnalyticsCache)(nil)
