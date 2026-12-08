package http

import (
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"net/http"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/samber/oops"
)

type ResponseEnvelope struct {
	Data any `json:"data"`
	Meta any `json:"meta,omitempty"`
}

type PaginationMeta struct {
	Total  int `json:"total"`
	Limit  int `json:"limit"`
	Offset int `json:"offset"`
}

type ErrorDetail struct {
	Field   string `json:"field"`
	Message string `json:"message"`
	Code    string `json:"code,omitempty"`
}

type ErrorEnvelope struct {
	Error ErrorBody `json:"error"`
}

type ErrorBody struct {
	Code    string        `json:"code"`
	Message string        `json:"message"`
	Details []ErrorDetail `json:"details,omitempty"`
}

func WriteJSON(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)

	envelope := ResponseEnvelope{Data: data}
	if err := json.NewEncoder(w).Encode(envelope); err != nil {
		slog.Error("failed to encode response json", "status", status, "error", err)
	}
}

func WriteJSONWithMeta(w http.ResponseWriter, status int, data any, meta any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)

	envelope := ResponseEnvelope{Data: data, Meta: meta}
	if err := json.NewEncoder(w).Encode(envelope); err != nil {
		slog.Error("failed to encode response json with meta", "status", status, "error", err)
	}
}

func WriteError(w http.ResponseWriter, status int, code, message string) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)

	envelope := ErrorEnvelope{
		Error: ErrorBody{
			Code:    code,
			Message: message,
		},
	}
	if err := json.NewEncoder(w).Encode(envelope); err != nil {
		slog.Error("failed to encode error response json", "status", status, "code", code, "error", err)
	}
}

const (
	MaxRequestBodyBytes  int64 = 64 * 1024
	MaxSyncPushBodyBytes int64 = 512 * 1024
)

func DecodeJSON(w http.ResponseWriter, r *http.Request, dst any) error {
	return DecodeJSONWithLimit(w, r, dst, MaxRequestBodyBytes)
}

func DecodeJSONWithLimit(w http.ResponseWriter, r *http.Request, dst any, maxBytes int64) error {
	if maxBytes <= 0 {
		maxBytes = MaxRequestBodyBytes
	}
	r.Body = http.MaxBytesReader(w, r.Body, maxBytes)
	decoder := json.NewDecoder(r.Body)
	if err := decoder.Decode(dst); err != nil {
		var maxBytesErr *http.MaxBytesError
		if errors.As(err, &maxBytesErr) {
			WriteError(w, http.StatusRequestEntityTooLarge, "payload_too_large", fmt.Sprintf("Request payload exceeds maximum allowed size of %dKB", maxBytes/1024))
			return err
		}
		WriteError(w, http.StatusBadRequest, "invalid_json", "Failed to parse request JSON body")
		return err
	}
	return nil
}

func WriteDomainError(w http.ResponseWriter, err error) {
	if err == nil {
		return
	}

	statusCode := http.StatusInternalServerError
	errorCode := "internal_error"
	errorMessage := "An unexpected error occurred"

	var oopsErr oops.OopsError
	if errors.As(err, &oopsErr) {
		if code := fmt.Sprintf("%v", oopsErr.Code()); code != "" && code != "<nil>" {
			errorCode = code
		}
	}

	switch {
	case errors.Is(err, domain.ErrNotFound),
		errors.Is(err, domain.ErrAccountNotFound),
		errors.Is(err, domain.ErrCategoryNotFound),
		errors.Is(err, domain.ErrTransactionNotFound),
		errors.Is(err, domain.ErrPreferenceNotFound),
		errors.Is(err, domain.ErrDeviceNotFound),
		errors.Is(err, domain.ErrVaultNotFound),
		errors.Is(err, domain.ErrDebtNotFound),
		errors.Is(err, domain.ErrBudgetNotFound):
		statusCode = http.StatusNotFound
		if errorCode == "internal_error" {
			errorCode = "not_found"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrInsufficientBalance),
		errors.Is(err, domain.ErrInsufficientSafeToSpend),
		errors.Is(err, domain.ErrInsufficientVaultBalance),
		errors.Is(err, domain.ErrSettlementExceedsRemaining):
		statusCode = http.StatusUnprocessableEntity
		if errorCode == "internal_error" {
			errorCode = "insufficient_balance"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrVaultLocked),
		errors.Is(err, domain.ErrVaultNonZeroBalance),
		errors.Is(err, domain.ErrDebtAlreadySettled):
		statusCode = http.StatusConflict
		if errorCode == "internal_error" {
			errorCode = "state_conflict"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrDeviceRevoked):
		statusCode = http.StatusForbidden
		if errorCode == "internal_error" {
			errorCode = "forbidden"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrInvalidToken),
		errors.Is(err, domain.ErrTokenExpired),
		errors.Is(err, domain.ErrUnauthorized):
		statusCode = http.StatusUnauthorized
		if errorCode == "internal_error" {
			errorCode = "unauthorized"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrInvalidInput),
		errors.Is(err, domain.ErrInvalidBudgetPeriod),
		errors.Is(err, domain.ErrInvalidRolloverCap),
		errors.Is(err, domain.ErrInvalidDateRange),
		errors.Is(err, domain.ErrInvalidMonthsWindow):
		statusCode = http.StatusBadRequest
		if errorCode == "internal_error" {
			errorCode = "invalid_input"
		}
		errorMessage = err.Error()

	case errors.Is(err, domain.ErrConflict):
		statusCode = http.StatusConflict
		if errorCode == "internal_error" {
			errorCode = "conflict"
		}
		errorMessage = "Resource already exists or device is already registered"

	case errors.Is(err, domain.ErrDatabaseUnavailable):
		statusCode = http.StatusServiceUnavailable
		if errorCode == "internal_error" {
			errorCode = "service_unavailable"
		}
		errorMessage = "Database service is temporarily unavailable"

	default:
		statusCode = http.StatusInternalServerError
		errorCode = "internal_error"
		errorMessage = "Internal server error"
	}

	WriteError(w, statusCode, errorCode, errorMessage)
}
