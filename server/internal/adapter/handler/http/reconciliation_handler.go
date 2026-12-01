package http

import (
	"net/http"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http/dto"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/go-chi/chi/v5"
)

type ReconciliationHandler struct {
	reconciliationService port.ReconciliationService
}

func NewReconciliationHandler(reconciliationService port.ReconciliationService) *ReconciliationHandler {
	return &ReconciliationHandler{
		reconciliationService: reconciliationService,
	}
}

func (h *ReconciliationHandler) ReconcileAccount(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	accountID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || accountID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Account ID must be a valid UUID")
		return
	}

	var req dto.ReconcileAccountRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	physicalBalance, notes, err := req.Validate()
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	result, err := h.reconciliationService.ReconcileAccount(r.Context(), deviceID, accountID, physicalBalance, notes)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToReconcileAccountResponse(result))
}

func (h *ReconciliationHandler) ListReconciliationLogs(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	accountID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || accountID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Account ID must be a valid UUID")
		return
	}

	limit, offset := ParsePaginationParams(r)
	logs, total, err := h.reconciliationService.ListReconciliationLogs(r.Context(), deviceID, accountID, limit, offset)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	meta := PaginationMeta{
		Total:  total,
		Limit:  limit,
		Offset: offset,
	}
	WriteJSONWithMeta(w, http.StatusOK, dto.ToReconciliationLogResponseList(logs), meta)
}
