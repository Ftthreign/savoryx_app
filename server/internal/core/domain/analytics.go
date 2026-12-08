package domain

import (
	"fmt"
	"time"

	"github.com/shopspring/decimal"
)

const (
	// AnalyticsMaxDateRangeDays caps query windows (~5 years) to prevent unbounded scans.
	AnalyticsMaxDateRangeDays = 1826
	// AnalyticsMinMonthsWindow defines the minimum multi-month trend window.
	AnalyticsMinMonthsWindow = 1
	// AnalyticsMaxMonthsWindow caps multi-month trends at 24 months.
	AnalyticsMaxMonthsWindow = 24
	// AnalyticsBasisPointsScale represents 100.00% as integer basis points (10,000 bps).
	AnalyticsBasisPointsScale int64 = 10000
)

type CategorySpendingRow struct {
	CategoryID       *UUID           `json:"category_id,omitempty"`
	CategoryName     string          `json:"category_name"`
	Icon             string          `json:"icon"`
	ColorHex         string          `json:"color_hex"`
	IsWants          bool            `json:"is_wants"`
	TotalAmount      decimal.Decimal `json:"total_amount"`
	TransactionCount int64           `json:"transaction_count"`
}

type MonthlyTrendRow struct {
	MonthStart       time.Time       `json:"month_start"`
	IncomeTotal      decimal.Decimal `json:"income_total"`
	ExpenseTotal     decimal.Decimal `json:"expense_total"`
	TransactionCount int64           `json:"transaction_count"`
}

type PeriodCashflowTotals struct {
	IncomeTotal       decimal.Decimal `json:"income_total"`
	ExpenseTotal      decimal.Decimal `json:"expense_total"`
	NeedsExpenseTotal decimal.Decimal `json:"needs_expense_total"`
	WantsExpenseTotal decimal.Decimal `json:"wants_expense_total"`
	TransactionCount  int64           `json:"transaction_count"`
}

type CategorySpendingItem struct {
	CategoryID       *UUID           `json:"category_id,omitempty"`
	CategoryName     string          `json:"category_name"`
	Icon             string          `json:"icon"`
	ColorHex         string          `json:"color_hex"`
	IsWants          bool            `json:"is_wants"`
	TotalAmount      decimal.Decimal `json:"total_amount"`
	PercentageBP     int64           `json:"percentage_basis_points"`
	TransactionCount int64           `json:"transaction_count"`
}

type CategoryBreakdown struct {
	StartDate         time.Time               `json:"start_date"`
	EndDate           time.Time               `json:"end_date"`
	TotalExpense      decimal.Decimal         `json:"total_expense"`
	NeedsTotal        decimal.Decimal         `json:"needs_total"`
	WantsTotal        decimal.Decimal         `json:"wants_total"`
	NeedsPercentageBP int64                   `json:"needs_percentage_basis_points"`
	WantsPercentageBP int64                   `json:"wants_percentage_basis_points"`
	Items             []*CategorySpendingItem `json:"items"`
}

type MonthlyTrendPoint struct {
	Period           string          `json:"period"`
	IncomeTotal      decimal.Decimal `json:"income_total"`
	ExpenseTotal     decimal.Decimal `json:"expense_total"`
	NetCashflow      decimal.Decimal `json:"net_cashflow"`
	SavingsRateBP    int64           `json:"savings_rate_basis_points"`
	TransactionCount int64           `json:"transaction_count"`
}

type MonthlyTrendSummary struct {
	Months       int                  `json:"months"`
	Points       []*MonthlyTrendPoint `json:"points"`
	TotalIncome  decimal.Decimal      `json:"total_income"`
	TotalExpense decimal.Decimal      `json:"total_expense"`
	NetChange    decimal.Decimal      `json:"net_change"`
}

type FinancialVelocity struct {
	Period                 string          `json:"period"`
	CurrentNetWorth        decimal.Decimal `json:"current_net_worth"`
	PriorQuarterNetWorth   decimal.Decimal `json:"prior_quarter_net_worth"`
	NetWorthVelocityBP     int64           `json:"net_worth_velocity_basis_points"`
	SavingsRateBP          int64           `json:"savings_rate_basis_points"`
	NeedsPercentageBP      int64           `json:"needs_percentage_basis_points"`
	WantsPercentageBP      int64           `json:"wants_percentage_basis_points"`
	AverageDailySpend      decimal.Decimal `json:"average_daily_spend"`
	ProjectedMonthEndSpend decimal.Decimal `json:"projected_month_end_spend"`
	ElapsedDays            int             `json:"elapsed_days"`
	TotalDays              int             `json:"total_days"`
}

func ValidateAnalyticsDateRange(startInclusive, endExclusive time.Time) error {
	if startInclusive.IsZero() || endExclusive.IsZero() {
		return fmt.Errorf("%w: start and end timestamps are required", ErrInvalidDateRange)
	}
	if !endExclusive.After(startInclusive) {
		return fmt.Errorf("%w: end must be after start", ErrInvalidDateRange)
	}
	maxSpan := time.Duration(AnalyticsMaxDateRangeDays) * 24 * time.Hour
	if endExclusive.Sub(startInclusive) > maxSpan {
		return fmt.Errorf("%w: date range exceeds %d days", ErrInvalidDateRange, AnalyticsMaxDateRangeDays)
	}
	return nil
}

func ValidateAnalyticsMonthsWindow(months int) error {
	if months < AnalyticsMinMonthsWindow || months > AnalyticsMaxMonthsWindow {
		return fmt.Errorf("%w: got %d", ErrInvalidMonthsWindow, months)
	}
	return nil
}

func ComputeBasisPoints(numerator, denominator decimal.Decimal) int64 {
	if !denominator.IsPositive() {
		return 0
	}
	return numerator.
		Mul(decimal.NewFromInt(AnalyticsBasisPointsScale)).
		Div(denominator).
		IntPart()
}
