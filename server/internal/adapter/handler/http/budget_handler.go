package http

import (
	"net/http"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http/dto"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

// BudgetHandler exposes REST endpoints for monthly rolling budgets and daily safe-to-spend runway.
type BudgetHandler struct {
	budgetService port.BudgetService
}

// NewBudgetHandler constructs a BudgetHandler backed by port.BudgetService.
func NewBudgetHandler(budgetService port.BudgetService) *BudgetHandler {
	return &BudgetHandler{
		budgetService: budgetService,
	}
}

// ListBudgetsByPeriod handles GET /api/v1/budgets?period=YYYY-MM.
func (h *BudgetHandler) ListBudgetsByPeriod(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	period := strings.TrimSpace(r.URL.Query().Get("period"))
	if period == "" {
		period = time.Now().UTC().Format("2006-01")
	} else if err := domain.ValidateBudgetPeriod(period); err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	runway, err := h.budgetService.ListBudgetsByPeriod(r.Context(), deviceID, period)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToDailyRunwayResponse(runway))
}

// UpsertBudget handles POST /api/v1/budgets.
func (h *BudgetHandler) UpsertBudget(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	var req dto.UpsertBudgetRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	budget, err := req.Validate(deviceID)
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	saved, err := h.budgetService.UpsertBudget(r.Context(), budget)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToBudgetResponse(saved))
}

// ApplyRollover handles POST /api/v1/budgets/rollover.
func (h *BudgetHandler) ApplyRollover(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	var req dto.ApplyRolloverRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	targetPeriod, priorPeriod, maxSurplusCap, err := req.Validate()
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	res, err := h.budgetService.ApplyRollover(r.Context(), deviceID, targetPeriod, priorPeriod, maxSurplusCap)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToRolloverResultResponse(res))
}
