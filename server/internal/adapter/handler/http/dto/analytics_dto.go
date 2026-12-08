package dto

import (
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
)

// CategorySpendingItemResponse represents a single category slice in HTTP analytics responses.
type CategorySpendingItemResponse struct {
	CategoryID       *string `json:"category_id,omitempty"`
	CategoryName     string  `json:"category_name"`
	Icon             string  `json:"icon"`
	ColorHex         string  `json:"color_hex"`
	IsWants          bool    `json:"is_wants"`
	TotalAmount      string  `json:"total_amount"`
	PercentageBP     int64   `json:"percentage_basis_points"`
	TransactionCount int64   `json:"transaction_count"`
}

// CategoryBreakdownResponse represents aggregated category expenses and Needs vs Wants ratio.
type CategoryBreakdownResponse struct {
	StartDate         string                         `json:"start_date"`
	EndDate           string                         `json:"end_date"`
	TotalExpense      string                         `json:"total_expense"`
	NeedsTotal        string                         `json:"needs_total"`
	WantsTotal        string                         `json:"wants_total"`
	NeedsPercentageBP int64                          `json:"needs_percentage_basis_points"`
	WantsPercentageBP int64                          `json:"wants_percentage_basis_points"`
	Items             []CategorySpendingItemResponse `json:"items"`
}

// MonthlyTrendPointResponse represents one UTC calendar month in multi-month trend responses.
type MonthlyTrendPointResponse struct {
	Period           string `json:"period"`
	IncomeTotal      string `json:"income_total"`
	ExpenseTotal     string `json:"expense_total"`
	NetCashflow      string `json:"net_cashflow"`
	SavingsRateBP    int64  `json:"savings_rate_basis_points"`
	TransactionCount int64  `json:"transaction_count"`
}

// MonthlyTrendSummaryResponse holds multi-month cashflow trends and period aggregates.
type MonthlyTrendSummaryResponse struct {
	Months       int                         `json:"months"`
	TotalIncome  string                      `json:"total_income"`
	TotalExpense string                      `json:"total_expense"`
	NetChange    string                      `json:"net_change"`
	Points       []MonthlyTrendPointResponse `json:"points"`
}

// FinancialVelocityResponse summarizes savings velocity, Net Worth growth, and spend projection.
type FinancialVelocityResponse struct {
	Period                 string `json:"period"`
	CurrentNetWorth        string `json:"current_net_worth"`
	PriorQuarterNetWorth   string `json:"prior_quarter_net_worth"`
	NetWorthVelocityBP     int64  `json:"net_worth_velocity_basis_points"`
	SavingsRateBP          int64  `json:"savings_rate_basis_points"`
	NeedsPercentageBP      int64  `json:"needs_percentage_basis_points"`
	WantsPercentageBP      int64  `json:"wants_percentage_basis_points"`
	AverageDailySpend      string `json:"average_daily_spend"`
	ProjectedMonthEndSpend string `json:"projected_month_end_spend"`
	ElapsedDays            int    `json:"elapsed_days"`
	TotalDays              int    `json:"total_days"`
}

// ToCategoryBreakdownResponse maps domain.CategoryBreakdown to CategoryBreakdownResponse.
func ToCategoryBreakdownResponse(b *domain.CategoryBreakdown) CategoryBreakdownResponse {
	items := make([]CategorySpendingItemResponse, 0, len(b.Items))
	for _, item := range b.Items {
		if item == nil {
			continue
		}
		var catID *string
		if item.CategoryID != nil && !item.CategoryID.IsZero() {
			s := item.CategoryID.String()
			catID = &s
		}
		items = append(items, CategorySpendingItemResponse{
			CategoryID:       catID,
			CategoryName:     item.CategoryName,
			Icon:             item.Icon,
			ColorHex:         item.ColorHex,
			IsWants:          item.IsWants,
			TotalAmount:      item.TotalAmount.StringFixed(2),
			PercentageBP:     item.PercentageBP,
			TransactionCount: item.TransactionCount,
		})
	}

	inclusiveEnd := b.EndDate.Add(-time.Nanosecond).UTC().Format("2006-01-02")
	return CategoryBreakdownResponse{
		StartDate:         b.StartDate.UTC().Format("2006-01-02"),
		EndDate:           inclusiveEnd,
		TotalExpense:      b.TotalExpense.StringFixed(2),
		NeedsTotal:        b.NeedsTotal.StringFixed(2),
		WantsTotal:        b.WantsTotal.StringFixed(2),
		NeedsPercentageBP: b.NeedsPercentageBP,
		WantsPercentageBP: b.WantsPercentageBP,
		Items:             items,
	}
}

// ToMonthlyTrendSummaryResponse maps domain.MonthlyTrendSummary to MonthlyTrendSummaryResponse.
func ToMonthlyTrendSummaryResponse(s *domain.MonthlyTrendSummary) MonthlyTrendSummaryResponse {
	points := make([]MonthlyTrendPointResponse, 0, len(s.Points))
	for _, pt := range s.Points {
		if pt == nil {
			continue
		}
		points = append(points, MonthlyTrendPointResponse{
			Period:           pt.Period,
			IncomeTotal:      pt.IncomeTotal.StringFixed(2),
			ExpenseTotal:     pt.ExpenseTotal.StringFixed(2),
			NetCashflow:      pt.NetCashflow.StringFixed(2),
			SavingsRateBP:    pt.SavingsRateBP,
			TransactionCount: pt.TransactionCount,
		})
	}

	return MonthlyTrendSummaryResponse{
		Months:       s.Months,
		TotalIncome:  s.TotalIncome.StringFixed(2),
		TotalExpense: s.TotalExpense.StringFixed(2),
		NetChange:    s.NetChange.StringFixed(2),
		Points:       points,
	}
}

// ToFinancialVelocityResponse maps domain.FinancialVelocity to FinancialVelocityResponse.
func ToFinancialVelocityResponse(v *domain.FinancialVelocity) FinancialVelocityResponse {
	return FinancialVelocityResponse{
		Period:                 v.Period,
		CurrentNetWorth:        v.CurrentNetWorth.StringFixed(2),
		PriorQuarterNetWorth:   v.PriorQuarterNetWorth.StringFixed(2),
		NetWorthVelocityBP:     v.NetWorthVelocityBP,
		SavingsRateBP:          v.SavingsRateBP,
		NeedsPercentageBP:      v.NeedsPercentageBP,
		WantsPercentageBP:      v.WantsPercentageBP,
		AverageDailySpend:      v.AverageDailySpend.StringFixed(2),
		ProjectedMonthEndSpend: v.ProjectedMonthEndSpend.StringFixed(2),
		ElapsedDays:            v.ElapsedDays,
		TotalDays:              v.TotalDays,
	}
}
