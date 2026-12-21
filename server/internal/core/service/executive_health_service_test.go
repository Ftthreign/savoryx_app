package service_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type stubExecutiveAnalyticsRepo struct {
	annualIncome  decimal.Decimal
	annualExpense decimal.Decimal
	quarterIncome decimal.Decimal
	quarterExp    decimal.Decimal
	breakdown     []*domain.CategorySpendingRow
	netWorth      decimal.Decimal
	callCount     int
}

func (s *stubExecutiveAnalyticsRepo) GetCategorySpendingBreakdown(
	_ context.Context,
	_, _ time.Time,
) ([]*domain.CategorySpendingRow, error) {
	return s.breakdown, nil
}

func (s *stubExecutiveAnalyticsRepo) GetMonthlyTrendAnalytics(
	_ context.Context,
	_, _ time.Time,
) ([]*domain.MonthlyTrendRow, error) {
	return nil, nil
}

func (s *stubExecutiveAnalyticsRepo) GetPeriodCashflowTotals(
	_ context.Context,
	_, _ time.Time,
) (*domain.PeriodCashflowTotals, error) {
	s.callCount++
	if s.callCount == 1 {
		return &domain.PeriodCashflowTotals{
			IncomeTotal:  s.annualIncome,
			ExpenseTotal: s.annualExpense,
		}, nil
	}
	return &domain.PeriodCashflowTotals{
		IncomeTotal:  s.quarterIncome,
		ExpenseTotal: s.quarterExp,
	}, nil
}

func (s *stubExecutiveAnalyticsRepo) GetTotalActiveAccountBalance(_ context.Context) (decimal.Decimal, error) {
	return s.netWorth, nil
}

func TestExecutiveHealthService_GradeProfilesAndZeroGuards(t *testing.T) {
	ref := time.Date(2026, 12, 21, 0, 0, 0, 0, time.UTC)
	deviceID := domain.NewUUIDv7()

	t.Run("Grade A surplus profile with strong runway and velocity", func(t *testing.T) {
		repo := &stubExecutiveAnalyticsRepo{
			annualIncome:  decimal.NewFromInt(120000000),
			annualExpense: decimal.NewFromInt(72000000), // 40% savings ratio, 6M/month avg expense
			quarterIncome: decimal.NewFromInt(30000000),
			quarterExp:    decimal.NewFromInt(18000000), // +12M net in quarter
			netWorth:      decimal.NewFromInt(60000000), // 10 months runway, prev netWorth=48M => +25% velocity
			breakdown: []*domain.CategorySpendingRow{
				{CategoryName: "Groceries", IsWants: false, TotalAmount: decimal.NewFromInt(54000000)},
				{CategoryName: "Dining", IsWants: true, TotalAmount: decimal.NewFromInt(18000000)},
			},
		}

		svc := service.NewExecutiveHealthService(repo)
		report, svcErr := svc.GetExecutiveHealthCard(context.Background(), deviceID, ref)
		require.NoError(t, svcErr)

		assert.Equal(t, "2026-12", report.PeriodLabel)
		assert.Equal(t, domain.HealthGradeA, report.Grade)
		assert.Equal(t, 100, report.OverallScore)
		assert.Equal(t, "40.00", report.AnnualSavingsRatioPct.StringFixed(2))
		assert.Equal(t, "75.00", report.MandatoryExpenseRatioPct.StringFixed(2))
		assert.Equal(t, "25.00", report.DiscretionaryExpenseRatioPct.StringFixed(2))
		assert.Equal(t, "10.00", report.EmergencyRunwayMonths.StringFixed(2))
		assert.Equal(t, "25.00", report.QuarterlyNetWorthVelocityPct.StringFixed(2))
	})

	t.Run("Grade D deficit spending profile", func(t *testing.T) {
		repo := &stubExecutiveAnalyticsRepo{
			annualIncome:  decimal.NewFromInt(60000000),
			annualExpense: decimal.NewFromInt(72000000), // -20% savings ratio
			quarterIncome: decimal.NewFromInt(15000000),
			quarterExp:    decimal.NewFromInt(18000000),
			netWorth:      decimal.NewFromInt(2000000), // < 1 month runway
			breakdown: []*domain.CategorySpendingRow{
				{CategoryName: "Rent", IsWants: false, TotalAmount: decimal.NewFromInt(24000000)},
				{CategoryName: "Luxury", IsWants: true, TotalAmount: decimal.NewFromInt(48000000)},
			},
		}

		svc := service.NewExecutiveHealthService(repo)
		report, svcErr := svc.GetExecutiveHealthCard(context.Background(), deviceID, ref)
		require.NoError(t, svcErr)

		assert.Equal(t, domain.HealthGradeD, report.Grade)
		assert.Less(t, report.OverallScore, 50)
	})

	t.Run("Zero activity empty ledger guards division by zero cleanly", func(t *testing.T) {
		repo := &stubExecutiveAnalyticsRepo{
			annualIncome:  decimal.Zero,
			annualExpense: decimal.Zero,
			quarterIncome: decimal.Zero,
			quarterExp:    decimal.Zero,
			netWorth:      decimal.Zero,
		}

		svc := service.NewExecutiveHealthService(repo)
		report, svcErr := svc.GetExecutiveHealthCard(context.Background(), deviceID, ref)
		require.NoError(t, svcErr)

		assert.Equal(t, "0.00", report.AnnualSavingsRatioPct.StringFixed(2))
		assert.Equal(t, "0.00", report.EmergencyRunwayMonths.StringFixed(2))
		assert.Equal(t, "0.00", report.QuarterlyNetWorthVelocityPct.StringFixed(2))
	})
}
