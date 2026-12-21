package http

import (
	"net/http"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

// ExecutiveHealthCardResponse is the JSON DTO for GET /api/v1/analytics/health-card.
type ExecutiveHealthCardResponse struct {
	PeriodLabel                  string `json:"period_label"`
	OverallScore                 int    `json:"overall_score"`
	Grade                        string `json:"grade"`
	AnnualSavingsRatioPct        string `json:"annual_savings_ratio_pct"`
	QuarterlyNetWorthVelocityPct string `json:"quarterly_net_worth_velocity_pct"`
	MandatoryExpenseRatioPct     string `json:"mandatory_expense_ratio_pct"`
	DiscretionaryExpenseRatioPct string `json:"discretionary_expense_ratio_pct"`
	EmergencyRunwayMonths        string `json:"emergency_runway_months"`
	TotalAnnualIncome            string `json:"total_annual_income"`
	TotalAnnualExpense           string `json:"total_annual_expense"`
	CurrentNetWorth              string `json:"current_net_worth"`
	SavingsScore                 int    `json:"savings_score"`
	BalanceScore                 int    `json:"balance_score"`
	RunwayScore                  int    `json:"runway_score"`
	VelocityScore                int    `json:"velocity_score"`
	Summary                      string `json:"summary"`
}

// ExecutiveHealthHandler serves GET /api/v1/analytics/health-card.
type ExecutiveHealthHandler struct {
	service port.ExecutiveHealthService
	nowFunc func() time.Time
}

// NewExecutiveHealthHandler constructs an ExecutiveHealthHandler.
func NewExecutiveHealthHandler(service port.ExecutiveHealthService) *ExecutiveHealthHandler {
	return &ExecutiveHealthHandler{
		service: service,
		nowFunc: func() time.Time { return time.Now().UTC() },
	}
}

// GetHealthCard handles GET /api/v1/analytics/health-card.
func (h *ExecutiveHealthHandler) GetHealthCard(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	report, err := h.service.GetExecutiveHealthCard(r.Context(), deviceID, h.nowFunc().UTC())
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, toExecutiveHealthCardResponse(report))
}

func toExecutiveHealthCardResponse(report *domain.ExecutiveHealthReport) ExecutiveHealthCardResponse {
	return ExecutiveHealthCardResponse{
		PeriodLabel:                  report.PeriodLabel,
		OverallScore:                 report.OverallScore,
		Grade:                        string(report.Grade),
		AnnualSavingsRatioPct:        report.AnnualSavingsRatioPct.StringFixed(2),
		QuarterlyNetWorthVelocityPct: report.QuarterlyNetWorthVelocityPct.StringFixed(2),
		MandatoryExpenseRatioPct:     report.MandatoryExpenseRatioPct.StringFixed(2),
		DiscretionaryExpenseRatioPct: report.DiscretionaryExpenseRatioPct.StringFixed(2),
		EmergencyRunwayMonths:        report.EmergencyRunwayMonths.StringFixed(2),
		TotalAnnualIncome:            report.TotalAnnualIncome.StringFixed(2),
		TotalAnnualExpense:           report.TotalAnnualExpense.StringFixed(2),
		CurrentNetWorth:              report.CurrentNetWorth.StringFixed(2),
		SavingsScore:                 report.SavingsScore,
		BalanceScore:                 report.BalanceScore,
		RunwayScore:                  report.RunwayScore,
		VelocityScore:                report.VelocityScore,
		Summary:                      report.Summary,
	}
}
