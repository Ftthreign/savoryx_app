package domain

import "github.com/shopspring/decimal"

// HealthGrade represents the objective A-D financial health grade.
type HealthGrade string

const (
	HealthGradeA HealthGrade = "A"
	HealthGradeB HealthGrade = "B"
	HealthGradeC HealthGrade = "C"
	HealthGradeD HealthGrade = "D"
)

// GradeFromScore maps an integer 0..100 score deterministically to A/B/C/D.
func GradeFromScore(score int) HealthGrade {
	switch {
	case score >= 85:
		return HealthGradeA
	case score >= 70:
		return HealthGradeB
	case score >= 50:
		return HealthGradeC
	default:
		return HealthGradeD
	}
}

// ExecutiveHealthReport aggregates deterministic financial health ratios and
// objective scoring using exact shopspring/decimal arithmetic (zero float64).
type ExecutiveHealthReport struct {
	PeriodLabel                  string
	OverallScore                 int
	Grade                        HealthGrade
	AnnualSavingsRatioPct        decimal.Decimal
	QuarterlyNetWorthVelocityPct decimal.Decimal
	MandatoryExpenseRatioPct     decimal.Decimal
	DiscretionaryExpenseRatioPct decimal.Decimal
	EmergencyRunwayMonths        decimal.Decimal
	TotalAnnualIncome            decimal.Decimal
	TotalAnnualExpense           decimal.Decimal
	CurrentNetWorth              decimal.Decimal
	SavingsScore                 int
	BalanceScore                 int
	RunwayScore                  int
	VelocityScore                int
	Summary                      string
}
