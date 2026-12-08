package http

import (
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http/dto"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

const defaultAnalyticsTrendsMonths = 12

// AnalyticsHandler exposes REST endpoints for financial breakdowns, trends, and velocity analytics.
type AnalyticsHandler struct {
	analyticsService port.AnalyticsService
	nowFunc          func() time.Time
}

// AnalyticsHandlerOption configures optional behavior on AnalyticsHandler.
type AnalyticsHandlerOption func(*AnalyticsHandler)

// WithAnalyticsHandlerClock overrides wall clock resolution (primarily for deterministic handler tests).
func WithAnalyticsHandlerClock(nowFn func() time.Time) AnalyticsHandlerOption {
	return func(h *AnalyticsHandler) {
		if nowFn != nil {
			h.nowFunc = nowFn
		}
	}
}

// NewAnalyticsHandler constructs an AnalyticsHandler backed by port.AnalyticsService.
func NewAnalyticsHandler(
	analyticsService port.AnalyticsService,
	opts ...AnalyticsHandlerOption,
) *AnalyticsHandler {
	h := &AnalyticsHandler{
		analyticsService: analyticsService,
		nowFunc:          func() time.Time { return time.Now().UTC() },
	}
	for _, opt := range opts {
		if opt != nil {
			opt(h)
		}
	}
	return h
}

// GetBreakdown handles GET /api/v1/analytics/breakdown?start_date=YYYY-MM-DD&end_date=YYYY-MM-DD.
func (h *AnalyticsHandler) GetBreakdown(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	rawStart := strings.TrimSpace(r.URL.Query().Get("start_date"))
	rawEnd := strings.TrimSpace(r.URL.Query().Get("end_date"))

	var startInclusive, endExclusive time.Time
	switch {
	case rawStart == "" && rawEnd == "":
		now := h.nowFunc().UTC()
		startInclusive = time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC)
		endExclusive = startInclusive.AddDate(0, 1, 0)
	case rawStart == "" || rawEnd == "":
		WriteError(w, http.StatusBadRequest, "validation_error", "Both start_date and end_date must be provided together in YYYY-MM-DD format")
		return
	default:
		parsedStart, startErr := time.Parse("2006-01-02", rawStart)
		if startErr != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", "start_date must match YYYY-MM-DD format")
			return
		}
		parsedEnd, endErr := time.Parse("2006-01-02", rawEnd)
		if endErr != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", "end_date must match YYYY-MM-DD format")
			return
		}
		startInclusive = time.Date(parsedStart.Year(), parsedStart.Month(), parsedStart.Day(), 0, 0, 0, 0, time.UTC)
		endExclusive = time.Date(parsedEnd.Year(), parsedEnd.Month(), parsedEnd.Day(), 0, 0, 0, 0, time.UTC).AddDate(0, 0, 1)
	}

	breakdown, err := h.analyticsService.GetCategoryBreakdown(r.Context(), deviceID, startInclusive, endExclusive)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToCategoryBreakdownResponse(breakdown))
}

// GetTrends handles GET /api/v1/analytics/trends?months=12.
func (h *AnalyticsHandler) GetTrends(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	months := defaultAnalyticsTrendsMonths
	if rawMonths := strings.TrimSpace(r.URL.Query().Get("months")); rawMonths != "" {
		parsed, parseErr := strconv.Atoi(rawMonths)
		if parseErr != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", "Query parameter 'months' must be a valid integer")
			return
		}
		months = parsed
	}

	summary, err := h.analyticsService.GetMonthlyTrends(r.Context(), deviceID, months, h.nowFunc().UTC())
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToMonthlyTrendSummaryResponse(summary))
}

// GetVelocity handles GET /api/v1/analytics/velocity?period=YYYY-MM.
func (h *AnalyticsHandler) GetVelocity(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	period := strings.TrimSpace(r.URL.Query().Get("period"))
	if period != "" {
		if err := domain.ValidateBudgetPeriod(period); err != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
			return
		}
	}

	velocity, err := h.analyticsService.GetFinancialVelocity(r.Context(), deviceID, period, h.nowFunc().UTC())
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToFinancialVelocityResponse(velocity))
}
