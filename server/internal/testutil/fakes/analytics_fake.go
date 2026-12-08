package fakes

import (
	"context"
	"sort"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/shopspring/decimal"
)

// InMemoryAnalyticsRepository computes analytics aggregations over in-memory ledger fakes
// or serves explicitly seeded fixtures for deterministic unit tests.
type InMemoryAnalyticsRepository struct {
	mu           sync.RWMutex
	txRepo       port.TransactionRepository
	categoryRepo port.CategoryRepository
	accountRepo  port.AccountRepository

	SeededBreakdown []*domain.CategorySpendingRow
	SeededTrends    []*domain.MonthlyTrendRow
	SeededCashflow  *domain.PeriodCashflowTotals
	SeededNetWorth  *decimal.Decimal
}

// NewInMemoryAnalyticsRepository constructs an InMemoryAnalyticsRepository.
// Pass nil repositories to rely purely on seeded fixture fields.
func NewInMemoryAnalyticsRepository(
	txRepo port.TransactionRepository,
	categoryRepo port.CategoryRepository,
	accountRepo port.AccountRepository,
) *InMemoryAnalyticsRepository {
	return &InMemoryAnalyticsRepository{
		txRepo:       txRepo,
		categoryRepo: categoryRepo,
		accountRepo:  accountRepo,
	}
}

func (r *InMemoryAnalyticsRepository) GetCategorySpendingBreakdown(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) ([]*domain.CategorySpendingRow, error) {
	r.mu.RLock()
	if r.SeededBreakdown != nil {
		out := make([]*domain.CategorySpendingRow, 0, len(r.SeededBreakdown))
		for _, row := range r.SeededBreakdown {
			cp := *row
			out = append(out, &cp)
		}
		r.mu.RUnlock()
		return out, nil
	}
	r.mu.RUnlock()

	if r.txRepo == nil {
		return []*domain.CategorySpendingRow{}, nil
	}

	txs, err := r.listAllTransactions(ctx)
	if err != nil {
		return nil, err
	}
	catMap, err := r.loadCategoriesMap(ctx)
	if err != nil {
		return nil, err
	}

	type groupKey struct {
		hasCat bool
		catID  domain.UUID
	}
	agg := make(map[groupKey]*domain.CategorySpendingRow)

	for _, tx := range txs {
		if tx == nil || tx.DeletedAt != nil || tx.Type != domain.TransactionTypeExpense {
			continue
		}
		if !inWindow(tx.TransactionDate, startInclusive, endExclusive) {
			continue
		}

		var key groupKey
		var catPtr *domain.UUID
		name, icon, color, isWants := "Uncategorized", "circle", "#9CA3AF", false
		if tx.CategoryID != nil && !tx.CategoryID.IsZero() {
			key = groupKey{hasCat: true, catID: *tx.CategoryID}
			u := *tx.CategoryID
			catPtr = &u
			if cat, ok := catMap[u]; ok && cat.DeletedAt == nil {
				name = cat.Name
				icon = cat.Icon
				color = cat.Color
				isWants = cat.IsWants
			}
		}

		entry, exists := agg[key]
		if !exists {
			entry = &domain.CategorySpendingRow{
				CategoryID:   catPtr,
				CategoryName: name,
				Icon:         icon,
				ColorHex:     color,
				IsWants:      isWants,
				TotalAmount:  decimal.Zero,
			}
			agg[key] = entry
		}
		entry.TotalAmount = entry.TotalAmount.Add(tx.BaseAmount)
		entry.TransactionCount++
	}

	out := make([]*domain.CategorySpendingRow, 0, len(agg))
	for _, entry := range agg {
		out = append(out, entry)
	}
	sort.Slice(out, func(i, j int) bool {
		if !out[i].TotalAmount.Equal(out[j].TotalAmount) {
			return out[i].TotalAmount.GreaterThan(out[j].TotalAmount)
		}
		return out[i].CategoryName < out[j].CategoryName
	})
	return out, nil
}

func (r *InMemoryAnalyticsRepository) GetMonthlyTrendAnalytics(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) ([]*domain.MonthlyTrendRow, error) {
	r.mu.RLock()
	if r.SeededTrends != nil {
		out := make([]*domain.MonthlyTrendRow, 0, len(r.SeededTrends))
		for _, row := range r.SeededTrends {
			cp := *row
			out = append(out, &cp)
		}
		r.mu.RUnlock()
		return out, nil
	}
	r.mu.RUnlock()

	if r.txRepo == nil {
		return []*domain.MonthlyTrendRow{}, nil
	}

	txs, err := r.listAllTransactions(ctx)
	if err != nil {
		return nil, err
	}

	byMonth := make(map[time.Time]*domain.MonthlyTrendRow)
	for _, tx := range txs {
		if tx == nil || tx.DeletedAt != nil {
			continue
		}
		if tx.Type != domain.TransactionTypeIncome && tx.Type != domain.TransactionTypeExpense {
			continue
		}
		if !inWindow(tx.TransactionDate, startInclusive, endExclusive) {
			continue
		}

		ts := tx.TransactionDate.UTC()
		monthStart := time.Date(ts.Year(), ts.Month(), 1, 0, 0, 0, 0, time.UTC)
		entry, ok := byMonth[monthStart]
		if !ok {
			entry = &domain.MonthlyTrendRow{
				MonthStart:   monthStart,
				IncomeTotal:  decimal.Zero,
				ExpenseTotal: decimal.Zero,
			}
			byMonth[monthStart] = entry
		}
		if tx.Type == domain.TransactionTypeIncome {
			entry.IncomeTotal = entry.IncomeTotal.Add(tx.BaseAmount)
		} else {
			entry.ExpenseTotal = entry.ExpenseTotal.Add(tx.BaseAmount)
		}
		entry.TransactionCount++
	}

	out := make([]*domain.MonthlyTrendRow, 0, len(byMonth))
	for _, entry := range byMonth {
		out = append(out, entry)
	}
	sort.Slice(out, func(i, j int) bool {
		return out[i].MonthStart.Before(out[j].MonthStart)
	})
	return out, nil
}

func (r *InMemoryAnalyticsRepository) GetPeriodCashflowTotals(
	ctx context.Context,
	startInclusive, endExclusive time.Time,
) (*domain.PeriodCashflowTotals, error) {
	r.mu.RLock()
	if r.SeededCashflow != nil {
		cp := *r.SeededCashflow
		r.mu.RUnlock()
		return &cp, nil
	}
	r.mu.RUnlock()

	totals := &domain.PeriodCashflowTotals{
		IncomeTotal:       decimal.Zero,
		ExpenseTotal:      decimal.Zero,
		NeedsExpenseTotal: decimal.Zero,
		WantsExpenseTotal: decimal.Zero,
	}
	if r.txRepo == nil {
		return totals, nil
	}

	txs, err := r.listAllTransactions(ctx)
	if err != nil {
		return nil, err
	}
	catMap, err := r.loadCategoriesMap(ctx)
	if err != nil {
		return nil, err
	}

	for _, tx := range txs {
		if tx == nil || tx.DeletedAt != nil {
			continue
		}
		if tx.Type != domain.TransactionTypeIncome && tx.Type != domain.TransactionTypeExpense {
			continue
		}
		if !inWindow(tx.TransactionDate, startInclusive, endExclusive) {
			continue
		}

		totals.TransactionCount++
		if tx.Type == domain.TransactionTypeIncome {
			totals.IncomeTotal = totals.IncomeTotal.Add(tx.BaseAmount)
			continue
		}

		totals.ExpenseTotal = totals.ExpenseTotal.Add(tx.BaseAmount)
		isWants := false
		if tx.CategoryID != nil {
			if cat, ok := catMap[*tx.CategoryID]; ok && cat.DeletedAt == nil {
				isWants = cat.IsWants
			}
		}
		if isWants {
			totals.WantsExpenseTotal = totals.WantsExpenseTotal.Add(tx.BaseAmount)
		} else {
			totals.NeedsExpenseTotal = totals.NeedsExpenseTotal.Add(tx.BaseAmount)
		}
	}

	return totals, nil
}

func (r *InMemoryAnalyticsRepository) GetTotalActiveAccountBalance(ctx context.Context) (decimal.Decimal, error) {
	r.mu.RLock()
	if r.SeededNetWorth != nil {
		val := *r.SeededNetWorth
		r.mu.RUnlock()
		return val, nil
	}
	r.mu.RUnlock()

	if r.accountRepo == nil {
		return decimal.Zero, nil
	}
	accs, err := r.accountRepo.List(ctx, 10000, 0)
	if err != nil {
		return decimal.Zero, err
	}
	sum := decimal.Zero
	for _, acc := range accs {
		if acc != nil && acc.DeletedAt == nil {
			sum = sum.Add(acc.Balance)
		}
	}
	return sum, nil
}

func (r *InMemoryAnalyticsRepository) listAllTransactions(ctx context.Context) ([]*domain.Transaction, error) {
	total, err := r.txRepo.Count(ctx)
	if err != nil {
		return nil, err
	}
	if total <= 0 {
		return nil, nil
	}
	return r.txRepo.List(ctx, total+10, 0)
}

func (r *InMemoryAnalyticsRepository) loadCategoriesMap(ctx context.Context) (map[domain.UUID]*domain.Category, error) {
	if r.categoryRepo == nil {
		return map[domain.UUID]*domain.Category{}, nil
	}
	cats, err := r.categoryRepo.List(ctx, 10000, 0)
	if err != nil {
		return nil, err
	}
	m := make(map[domain.UUID]*domain.Category, len(cats))
	for _, c := range cats {
		if c != nil {
			m[c.ID] = c
		}
	}
	return m, nil
}

func inWindow(ts, startInclusive, endExclusive time.Time) bool {
	u := ts.UTC()
	return !u.Before(startInclusive.UTC()) && u.Before(endExclusive.UTC())
}

var _ port.AnalyticsRepository = (*InMemoryAnalyticsRepository)(nil)
