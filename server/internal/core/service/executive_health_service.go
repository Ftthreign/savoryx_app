package service

import (
	"context"
	"fmt"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/shopspring/decimal"
)

var (
	decZero    = decimal.NewFromInt(0)
	decTwelve  = decimal.NewFromInt(12)
	decHundred = decimal.NewFromInt(100)
)

// ExecutiveHealthService computes deterministic executive financial health
// cards using exact decimal arithmetic (zero floating-point).
type ExecutiveHealthService struct {
	analyticsRepo port.AnalyticsRepository
}

// NewExecutiveHealthService creates an ExecutiveHealthService backed by AnalyticsRepository.
func NewExecutiveHealthService(analyticsRepo port.AnalyticsRepository) *ExecutiveHealthService {
	return &ExecutiveHealthService{analyticsRepo: analyticsRepo}
}

// GetExecutiveHealthCard aggregates 12-month savings ratio, quarterly net worth
// velocity, mandatory vs discretionary spending breakdown, and emergency fund
// runway in months.
func (s *ExecutiveHealthService) GetExecutiveHealthCard(
	ctx context.Context,
	_ domain.UUID,
	referenceDate time.Time,
) (*domain.ExecutiveHealthReport, error) {
	if s.analyticsRepo == nil {
		return nil, fmt.Errorf("%w: analytics repository not configured", domain.ErrDatabaseUnavailable)
	}

	ref := referenceDate.UTC()
	if ref.IsZero() {
		ref = time.Now().UTC()
	}

	endExclusive := time.Date(ref.Year(), ref.Month(), 1, 0, 0, 0, 0, time.UTC).AddDate(0, 1, 0)
	annualStart := endExclusive.AddDate(-1, 0, 0)
	quarterStart := endExclusive.AddDate(0, -3, 0)

	annualCashflow, err := s.analyticsRepo.GetPeriodCashflowTotals(ctx, annualStart, endExclusive)
	if err != nil {
		return nil, fmt.Errorf("failed to fetch annual cashflow totals: %w", err)
	}

	quarterCashflow, err := s.analyticsRepo.GetPeriodCashflowTotals(ctx, quarterStart, endExclusive)
	if err != nil {
		return nil, fmt.Errorf("failed to fetch quarterly cashflow totals: %w", err)
	}

	breakdownRows, err := s.analyticsRepo.GetCategorySpendingBreakdown(ctx, annualStart, endExclusive)
	if err != nil {
		return nil, fmt.Errorf("failed to fetch category spending breakdown: %w", err)
	}

	netWorth, err := s.analyticsRepo.GetTotalActiveAccountBalance(ctx)
	if err != nil {
		return nil, fmt.Errorf("failed to fetch total active account balance: %w", err)
	}

	annualIncome := decZero
	annualExpense := decZero
	if annualCashflow != nil {
		annualIncome = annualCashflow.IncomeTotal
		annualExpense = annualCashflow.ExpenseTotal
	}

	quarterNet := decZero
	if quarterCashflow != nil {
		quarterNet = quarterCashflow.IncomeTotal.Sub(quarterCashflow.ExpenseTotal)
	}

	// 1. Annual Savings Ratio (%)
	savingsRatioPct := decZero
	if annualIncome.GreaterThan(decZero) {
		savingsRatioPct = annualIncome.Sub(annualExpense).Mul(decHundred).DivRound(annualIncome, 2)
	}

	// 2. Mandatory (Needs) vs Discretionary (Wants) Breakdown (%)
	needsTotal := decZero
	wantsTotal := decZero
	for _, row := range breakdownRows {
		if row == nil {
			continue
		}
		if row.IsWants {
			wantsTotal = wantsTotal.Add(row.TotalAmount)
		} else {
			needsTotal = needsTotal.Add(row.TotalAmount)
		}
	}
	categorizedTotal := needsTotal.Add(wantsTotal)
	mandatoryPct := decZero
	discretionaryPct := decZero
	if categorizedTotal.GreaterThan(decZero) {
		mandatoryPct = needsTotal.Mul(decHundred).DivRound(categorizedTotal, 2)
		discretionaryPct = decHundred.Sub(mandatoryPct)
	}

	// 3. Emergency Fund Runway (months) = CurrentNetWorth / (AnnualExpense / 12)
	runwayMonths := decZero
	avgMonthlyExpense := annualExpense.DivRound(decTwelve, 4)
	if avgMonthlyExpense.GreaterThan(decZero) && netWorth.GreaterThan(decZero) {
		runwayMonths = netWorth.DivRound(avgMonthlyExpense, 2)
	}

	// 4. Quarterly Net Worth Velocity (%) = QuarterNet / PreviousQuarterNetWorth * 100
	velocityPct := decZero
	previousNetWorth := netWorth.Sub(quarterNet)
	if previousNetWorth.GreaterThan(decZero) {
		velocityPct = quarterNet.Mul(decHundred).DivRound(previousNetWorth, 2)
	} else if quarterNet.GreaterThan(decZero) {
		velocityPct = decHundred
	}

	// 5. Objective Deterministic Scoring (0..100)
	savingsScore := scoreSavingsRatio(savingsRatioPct)
	balanceScore := scoreDiscretionaryBalance(discretionaryPct, categorizedTotal.GreaterThan(decZero))
	runwayScore := scoreEmergencyRunway(runwayMonths)
	velocityScore := scoreNetWorthVelocity(velocityPct)

	overallScore := savingsScore + balanceScore + runwayScore + velocityScore
	if overallScore > 100 {
		overallScore = 100
	}
	if overallScore < 0 {
		overallScore = 0
	}

	grade := domain.GradeFromScore(overallScore)

	return &domain.ExecutiveHealthReport{
		PeriodLabel:                  ref.Format("2006-01"),
		OverallScore:                 overallScore,
		Grade:                        grade,
		AnnualSavingsRatioPct:        savingsRatioPct,
		QuarterlyNetWorthVelocityPct: velocityPct,
		MandatoryExpenseRatioPct:     mandatoryPct,
		DiscretionaryExpenseRatioPct: discretionaryPct,
		EmergencyRunwayMonths:        runwayMonths,
		TotalAnnualIncome:            annualIncome,
		TotalAnnualExpense:           annualExpense,
		CurrentNetWorth:              netWorth,
		SavingsScore:                 savingsScore,
		BalanceScore:                 balanceScore,
		RunwayScore:                  runwayScore,
		VelocityScore:                velocityScore,
		Summary:                      healthSummaryForGrade(grade),
	}, nil
}

func scoreSavingsRatio(pct decimal.Decimal) int {
	switch {
	case pct.GreaterThanOrEqual(decimal.NewFromInt(30)):
		return 35
	case pct.GreaterThanOrEqual(decimal.NewFromInt(20)):
		return 28
	case pct.GreaterThanOrEqual(decimal.NewFromInt(10)):
		return 18
	case pct.GreaterThan(decZero):
		return 10
	default:
		return 0
	}
}

func scoreDiscretionaryBalance(wantsPct decimal.Decimal, hasExpenses bool) int {
	if !hasExpenses {
		return 15
	}
	switch {
	case wantsPct.LessThanOrEqual(decimal.NewFromInt(30)):
		return 25
	case wantsPct.LessThanOrEqual(decimal.NewFromInt(40)):
		return 18
	case wantsPct.LessThanOrEqual(decimal.NewFromInt(55)):
		return 10
	default:
		return 4
	}
}

func scoreEmergencyRunway(months decimal.Decimal) int {
	switch {
	case months.GreaterThanOrEqual(decimal.NewFromInt(6)):
		return 25
	case months.GreaterThanOrEqual(decimal.NewFromInt(3)):
		return 18
	case months.GreaterThanOrEqual(decimal.NewFromInt(1)):
		return 10
	default:
		return 0
	}
}

func scoreNetWorthVelocity(velocityPct decimal.Decimal) int {
	switch {
	case velocityPct.GreaterThanOrEqual(decimal.NewFromInt(10)):
		return 15
	case velocityPct.GreaterThanOrEqual(decimal.NewFromInt(3)):
		return 11
	case velocityPct.GreaterThan(decZero):
		return 7
	default:
		return 0
	}
}

func healthSummaryForGrade(grade domain.HealthGrade) string {
	switch grade {
	case domain.HealthGradeA:
		return "Kesehatan finansial sangat prima dengan surplus kuat dan dana darurat aman."
	case domain.HealthGradeB:
		return "Kesehatan finansial baik; pertahankan rasio tabungan dan disiplin pengeluaran diskresioner."
	case domain.HealthGradeC:
		return "Kesehatan finansial moderat; perluasan dana darurat dan evaluasi belanja Wants disarankan."
	default:
		return "Perhatian diperlukan: arus kas tertekan atau dana darurat masih di bawah batas aman."
	}
}

var _ port.ExecutiveHealthService = (*ExecutiveHealthService)(nil)
