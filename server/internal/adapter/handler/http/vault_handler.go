package http

import (
	"fmt"
	"net/http"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http/dto"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/go-chi/chi/v5"
)

type VaultHandler struct {
	vaultService port.VaultService
}

func NewVaultHandler(vaultService port.VaultService) *VaultHandler {
	return &VaultHandler{
		vaultService: vaultService,
	}
}

func (h *VaultHandler) ListVaultsByAccount(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	accountID, err := domain.ParseUUID(chi.URLParam(r, "accountId"))
	if err != nil || accountID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Account ID must be a valid UUID")
		return
	}

	limit, offset := ParsePaginationParams(r)
	summary, total, err := h.vaultService.ListVaultsByAccount(r.Context(), deviceID, accountID, limit, offset)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	meta := PaginationMeta{
		Total:  total,
		Limit:  limit,
		Offset: offset,
	}
	WriteJSONWithMeta(w, http.StatusOK, dto.ToAccountVaultSummaryResponse(summary), meta)
}

func (h *VaultHandler) CreateVault(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	accountID, err := domain.ParseUUID(chi.URLParam(r, "accountId"))
	if err != nil || accountID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Account ID must be a valid UUID")
		return
	}

	var req dto.CreateVaultRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	vault, err := req.Validate(deviceID, accountID)
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	created, err := h.vaultService.CreateVault(r.Context(), vault)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	w.Header().Set("Location", fmt.Sprintf("/api/v1/vaults/%s", created.ID.String()))
	WriteJSON(w, http.StatusCreated, dto.ToVaultResponse(created))
}

func (h *VaultHandler) AllocateToVault(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	vaultID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || vaultID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Vault ID must be a valid UUID")
		return
	}

	var req dto.VaultAmountRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	amount, err := req.Validate()
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	updated, err := h.vaultService.AllocateToVault(r.Context(), deviceID, vaultID, amount)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToVaultResponse(updated))
}

func (h *VaultHandler) WithdrawFromVault(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	vaultID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || vaultID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Vault ID must be a valid UUID")
		return
	}

	var req dto.VaultAmountRequest
	if err := DecodeJSON(w, r, &req); err != nil {
		return
	}

	amount, err := req.Validate()
	if err != nil {
		WriteError(w, http.StatusBadRequest, "validation_error", err.Error())
		return
	}

	updated, err := h.vaultService.WithdrawFromVault(r.Context(), deviceID, vaultID, amount)
	if err != nil {
		WriteDomainError(w, err)
		return
	}

	WriteJSON(w, http.StatusOK, dto.ToVaultResponse(updated))
}

func (h *VaultHandler) DeleteVault(w http.ResponseWriter, r *http.Request) {
	deviceID, err := DeviceIDFromContext(r.Context())
	if err != nil {
		WriteError(w, http.StatusUnauthorized, "unauthorized", "Missing authenticated device context")
		return
	}

	vaultID, err := domain.ParseUUID(chi.URLParam(r, "id"))
	if err != nil || vaultID.IsZero() {
		WriteError(w, http.StatusBadRequest, "invalid_id", "Vault ID must be a valid UUID")
		return
	}

	if err := h.vaultService.DeleteVault(r.Context(), deviceID, vaultID); err != nil {
		WriteDomainError(w, err)
		return
	}

	w.WriteHeader(http.StatusNoContent)
}
