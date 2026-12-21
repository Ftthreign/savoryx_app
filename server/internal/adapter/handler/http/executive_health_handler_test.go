package http

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type stubExecutiveHealthService struct {
	report *domain.ExecutiveHealthReport
	err    error
}

func (s *stubExecutiveHealthService) GetExecutiveHealthCard(
	_ context.Context,
	_ domain.UUID,
	_ time.Time,
) (*domain.ExecutiveHealthReport, error) {
	return s.report, s.err
}

func TestExecutiveHealthHandler_GetHealthCard(t *testing.T) {
	deviceID := domain.NewUUIDv7()

	svc := &stubExecutiveHealthService{
		report: &domain.ExecutiveHealthReport{
			PeriodLabel:                  "2026-12",
			OverallScore:                 92,
			Grade:                        domain.HealthGradeA,
			AnnualSavingsRatioPct:        decimal.RequireFromString("32.50"),
			QuarterlyNetWorthVelocityPct: decimal.RequireFromString("14.20"),
			MandatoryExpenseRatioPct:     decimal.RequireFromString("72.00"),
			DiscretionaryExpenseRatioPct: decimal.RequireFromString("28.00"),
			EmergencyRunwayMonths:        decimal.RequireFromString("6.40"),
			TotalAnnualIncome:            decimal.RequireFromString("120000000"),
			TotalAnnualExpense:           decimal.RequireFromString("81000000"),
			CurrentNetWorth:              decimal.RequireFromString("43200000"),
			SavingsScore:                 35,
			BalanceScore:                 25,
			RunwayScore:                  25,
			VelocityScore:                15,
			Summary:                      "Prima",
		},
	}

	handler := NewExecutiveHealthHandler(svc)

	t.Run("200 OK returns decimal-formatted JSON envelope", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/health-card", nil)
		ctx := WithDeviceID(req.Context(), deviceID)
		req = req.WithContext(ctx)
		rec := httptest.NewRecorder()

		handler.GetHealthCard(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		var env ResponseEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))

		data, ok := env.Data.(map[string]any)
		require.True(t, ok)
		assert.Equal(t, "A", data["grade"])
		assert.Equal(t, float64(92), data["overall_score"])
		assert.Equal(t, "32.50", data["annual_savings_ratio_pct"])
		assert.Equal(t, "6.40", data["emergency_runway_months"])
	})

	t.Run("401 Unauthorized without authenticated device context", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/health-card", nil)
		rec := httptest.NewRecorder()

		handler.GetHealthCard(rec, req)
		assert.Equal(t, http.StatusUnauthorized, rec.Code)
	})
}
