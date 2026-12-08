package service

import (
	"context"
	"fmt"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

// AnalyticsServiceOption customizes AnalyticsService behavior.
type AnalyticsServiceOption func(*analyticsService)

// WithAnalyticsCache attaches a thread-safe per-device analytics cache for read-through queries.
func WithAnalyticsCache(cache port.AnalyticsCache) AnalyticsServiceOption {
	return func(s *analyticsService) {
		if cache != nil {
			s.cache = cache
		}
	}
}

type analyticsService struct {
	repo  port.AnalyticsRepository
	cache port.AnalyticsCache
}

// NewAnalyticsService constructs an AnalyticsService backed by port.AnalyticsRepository.
func NewAnalyticsService(
	repo port.AnalyticsRepository,
	opts ...AnalyticsServiceOption,
) port.AnalyticsService {
	svc := &analyticsService{
		repo: repo,
	}
	for _, opt := range opts {
		if opt != nil {
			opt(svc)
		}
	}
	return svc
}

func svcAnalyticsErr() oops.OopsErrorBuilder {
	return oops.In("analytics_service")
}

func (s *analyticsService) GetCategoryBreakdown(
	ctx context.Context,
	deviceID domain.UUID,
	startInclusive, endExclusive time.Time,
) (*domain.CategoryBreakdown, error) {
	if deviceID.IsZero() {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_DEVICE").
			Wrap(domain.ErrInvalidInput)
	}
	if err := domain.ValidateAnalyticsDateRange(startInclusive, endExclusive); err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_DATE_RANGE").
			Wrap(err)
	}

	startUTC := startInclusive.UTC()
	endUTC := endExclusive.UTC()
	cacheKey := fmt.Sprintf("breakdown:%s:%s", startUTC.Format(time.RFC3339), endUTC.Format(time.RFC3339))

	if s.cache != nil {
		if cached, ok := s.cache.GetBreakdown(ctx, deviceID, cacheKey); ok {
			return cached, nil
		}
	}

	rows, err := s.repo.GetCategorySpendingBreakdown(ctx, startUTC, endUTC)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_BREAKDOWN_QUERY").
			Wrapf(err, "failed to load category spending breakdown")
	}

	totalExpense := decimal.Zero
	needsTotal := decimal.Zero
	wantsTotal := decimal.Zero

	for _, row := range rows {
		if row == nil {
			continue
		}
		totalExpense = totalExpense.Add(row.TotalAmount)
		if row.IsWants {
			wantsTotal = wantsTotal.Add(row.TotalAmount)
		} else {
			needsTotal = needsTotal.Add(row.TotalAmount)
		}
	}

	items := make([]*domain.CategorySpendingItem, 0, len(rows))
	for _, row := range rows {
		if row == nil {
			continue
		}
		items = append(items, &domain.CategorySpendingItem{
			CategoryID:       row.CategoryID,
			CategoryName:     row.CategoryName,
			Icon:             row.Icon,
			ColorHex:         row.ColorHex,
			IsWants:          row.IsWants,
			TotalAmount:      row.TotalAmount,
			PercentageBP:     domain.ComputeBasisPoints(row.TotalAmount, totalExpense),
			TransactionCount: row.TransactionCount,
		})
	}

	breakdown := &domain.CategoryBreakdown{
		StartDate:         startUTC,
		EndDate:           endUTC,
		TotalExpense:      totalExpense,
		NeedsTotal:        needsTotal,
		WantsTotal:        wantsTotal,
		NeedsPercentageBP: domain.ComputeBasisPoints(needsTotal, totalExpense),
		WantsPercentageBP: domain.ComputeBasisPoints(wantsTotal, totalExpense),
		Items:             items,
	}

	if s.cache != nil {
		s.cache.SetBreakdown(ctx, deviceID, cacheKey, breakdown)
	}
	return breakdown, nil
}

func (s *analyticsService) GetMonthlyTrends(
	ctx context.Context,
	deviceID domain.UUID,
	months int,
	referenceDate time.Time,
) (*domain.MonthlyTrendSummary, error) {
	if deviceID.IsZero() {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_DEVICE").
			Wrap(domain.ErrInvalidInput)
	}
	if err := domain.ValidateAnalyticsMonthsWindow(months); err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_MONTHS").
			Wrap(err)
	}

	refUTC := referenceDate.UTC()
	if referenceDate.IsZero() {
		refUTC = time.Now().UTC()
	}

	endMonthStart := time.Date(refUTC.Year(), refUTC.Month(), 1, 0, 0, 0, 0, time.UTC)
	startInclusive := endMonthStart.AddDate(0, -(months - 1), 0)
	endExclusive := endMonthStart.AddDate(0, 1, 0)
	cacheKey := fmt.Sprintf("trends:%s:%d", startInclusive.Format("2006-01"), months)

	if s.cache != nil {
		if cached, ok := s.cache.GetTrends(ctx, deviceID, cacheKey); ok {
			return cached, nil
		}
	}

	rows, err := s.repo.GetMonthlyTrendAnalytics(ctx, startInclusive, endExclusive)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_TRENDS_QUERY").
			Wrapf(err, "failed to load monthly trend analytics")
	}

	byPeriod := make(map[string]*domain.MonthlyTrendRow, len(rows))
	for _, row := range rows {
		if row == nil {
			continue
		}
		periodKey := row.MonthStart.UTC().Format("2006-01")
		byPeriod[periodKey] = row
	}

	points := make([]*domain.MonthlyTrendPoint, 0, months)
	totalIncome := decimal.Zero
	totalExpense := decimal.Zero

	for i := 0; i < months; i++ {
		period := startInclusive.AddDate(0, i, 0).Format("2006-01")
		income := decimal.Zero
		expense := decimal.Zero
		var txCount int64

		if row, ok := byPeriod[period]; ok {
			income = row.IncomeTotal
			expense = row.ExpenseTotal
			txCount = row.TransactionCount
		}

		net := income.Sub(expense)
		totalIncome = totalIncome.Add(income)
		totalExpense = totalExpense.Add(expense)

		points = append(points, &domain.MonthlyTrendPoint{
			Period:           period,
			IncomeTotal:      income,
			ExpenseTotal:     expense,
			NetCashflow:      net,
			SavingsRateBP:    domain.ComputeBasisPoints(net, income),
			TransactionCount: txCount,
		})
	}

	summary := &domain.MonthlyTrendSummary{
		Months:       months,
		Points:       points,
		TotalIncome:  totalIncome,
		TotalExpense: totalExpense,
		NetChange:    totalIncome.Sub(totalExpense),
	}

	if s.cache != nil {
		s.cache.SetTrends(ctx, deviceID, cacheKey, summary)
	}
	return summary, nil
}

func (s *analyticsService) GetFinancialVelocity(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
	referenceDate time.Time,
) (*domain.FinancialVelocity, error) {
	if deviceID.IsZero() {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_DEVICE").
			Wrap(domain.ErrInvalidInput)
	}

	refUTC := referenceDate.UTC()
	if referenceDate.IsZero() {
		refUTC = time.Now().UTC()
	}

	resolvedPeriod := period
	if resolvedPeriod == "" {
		resolvedPeriod = refUTC.Format("2006-01")
	}
	periodStart, err := parseBudgetPeriodUTC(resolvedPeriod)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_INVALID_PERIOD").
			Wrap(err)
	}

	periodEnd := periodStart.AddDate(0, 1, 0)
	refDay := time.Date(refUTC.Year(), refUTC.Month(), refUTC.Day(), 0, 0, 0, 0, time.UTC)
	cacheKey := fmt.Sprintf("velocity:%s:%s", resolvedPeriod, refDay.Format("2006-01-02"))

	if s.cache != nil {
		if cached, ok := s.cache.GetVelocity(ctx, deviceID, cacheKey); ok {
			return cached, nil
		}
	}

	monthCashflow, err := s.repo.GetPeriodCashflowTotals(ctx, periodStart, periodEnd)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_MONTH_CASHFLOW").
			Wrapf(err, "failed to load month cashflow totals")
	}
	if monthCashflow == nil {
		monthCashflow = &domain.PeriodCashflowTotals{}
	}

	// Trailing 3-month quarter window ending at periodEnd.
	quarterStart := periodStart.AddDate(0, -2, 0)
	quarterCashflow, err := s.repo.GetPeriodCashflowTotals(ctx, quarterStart, periodEnd)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_QUARTER_CASHFLOW").
			Wrapf(err, "failed to load quarter cashflow totals")
	}
	if quarterCashflow == nil {
		quarterCashflow = &domain.PeriodCashflowTotals{}
	}

	currentNetWorth, err := s.repo.GetTotalActiveAccountBalance(ctx)
	if err != nil {
		return nil, svcAnalyticsErr().
			Code("ERR_ANALYTICS_NET_WORTH").
			Wrapf(err, "failed to load current net worth")
	}

	quarterNet := quarterCashflow.IncomeTotal.Sub(quarterCashflow.ExpenseTotal)
	priorQuarterNetWorth := currentNetWorth.Sub(quarterNet)

	totalDays := periodEnd.Add(-24 * time.Hour).Day()
	var elapsedDays int
	switch {
	case refDay.Before(periodStart):
		elapsedDays = 0
	case !refDay.Before(periodEnd):
		elapsedDays = totalDays
	default:
		elapsedDays = refDay.Day()
	}

	avgDailySpend := decimal.Zero
	projectedSpend := decimal.Zero
	if elapsedDays > 0 {
		avgDailySpend = monthCashflow.ExpenseTotal.Div(decimal.NewFromInt(int64(elapsedDays))).Truncate(2)
		projectedSpend = avgDailySpend.Mul(decimal.NewFromInt(int64(totalDays))).Truncate(2)
	}

	velocity := &domain.FinancialVelocity{
		Period:                 resolvedPeriod,
		CurrentNetWorth:        currentNetWorth,
		PriorQuarterNetWorth:   priorQuarterNetWorth,
		NetWorthVelocityBP:     domain.ComputeBasisPoints(quarterNet, priorQuarterNetWorth),
		SavingsRateBP:          domain.ComputeBasisPoints(monthCashflow.IncomeTotal.Sub(monthCashflow.ExpenseTotal), monthCashflow.IncomeTotal),
		NeedsPercentageBP:      domain.ComputeBasisPoints(monthCashflow.NeedsExpenseTotal, monthCashflow.ExpenseTotal),
		WantsPercentageBP:      domain.ComputeBasisPoints(monthCashflow.WantsExpenseTotal, monthCashflow.ExpenseTotal),
		AverageDailySpend:      avgDailySpend,
		ProjectedMonthEndSpend: projectedSpend,
		ElapsedDays:            elapsedDays,
		TotalDays:              totalDays,
	}

	if s.cache != nil {
		s.cache.SetVelocity(ctx, deviceID, cacheKey, velocity)
	}
	return velocity, nil
}
