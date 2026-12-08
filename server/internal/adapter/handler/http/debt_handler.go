package http

import (
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http/dto"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/go-chi/chi/v5"
)

// DebtHandler exposes REST endpoints for peer debt management and settlement.
type DebtHandler struct {
	debtService port.DebtService
}

// NewDebtHandler constructs a DebtHandler backed by port.DebtService.
func NewDebtHandler(debtService port.DebtService) *DebtHandler {
	return &DebtHandler{
		debtService: debtService,
	}
}

// ListDebts handles GET /api/v1/debts.
func (h *DebtHandler) ListDebts(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	var typeFilter *domain.DebtType
	if rawType := strings.TrimSpace(r.URL.Query().Get("type")); rawType != "" {
		parsedType, parseErr := domain.ParseDebtType(rawType)
		if parseErr != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", "Query parameter 'type' must be LENT or BORROWED")
			return
		}
		typeFilter = &parsedType
	}

	includeSettled := false
	if rawSettled := strings.TrimSpace(r.URL.Query().Get("include_settled")); rawSettled != "" {
		parsedBool, boolErr := strconv.ParseBool(rawSettled)
		if boolErr != nil {
			WriteError(w, http.StatusBadRequest, "validation_error", "Query parameter 'include_settled' must be a boolean")
			return
		}
		includeSettled = parsedBool
	}

	limit, offset := ParsePaginationParams(r)
	debts, total, err := h.debtService.ListDebts(r.Context(), deviceID, typeFilter, includeSettled, limit, offset)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSONWithMeta(
		w,
		http.StatusOK,
		dto.ToDebtListResponse(debts),
		PaginationMeta{
			Total:  total,
			Limit:  limit,
			Offset: offset,
		},
	)
}

// CreateDebt handles POST /api/v1/debts.
func (h *DebtHandler) CreateDebt(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	var req dto.CreateDebtRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	debt, err := req.Validate(deviceID)
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	created, err := h.debtService.CreateDebt(r.Context(), debt)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	w.Header().Set("Location", fmt.Sprintf("/api/v1/debts/%s", created.ID.String()))
	WriteJSON(w, http.StatusCreated, dto.ToDebtResponse(created))
}

// SettleDebt handles POST /api/v1/debts/{id}/settle.
func (h *DebtHandler) SettleDebt(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	debtID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || debtID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Debt ID must be a valid UUID")
		return
	}

	var req dto.SettleDebtRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	accountID, amount, err := req.Validate()
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	outcome, err := h.debtService.SettleDebt(r.Context(), deviceID, debtID, accountID, amount)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToDebtSettlementResponse(outcome))
}

// DeleteDebt handles DELETE /api/v1/debts/{id}.
func (h *DebtHandler) DeleteDebt(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	debtID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || debtID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Debt ID must be a valid UUID")
		return
	}

	if err := h.debtService.DeleteDebt(r.Context(), deviceID, debtID); err != nil {
		WriteDomainError(w, err)
		return
	}

	w.WriteHeader(http.StatusNoContent)
}
