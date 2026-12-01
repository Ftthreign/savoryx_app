package http_test

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/go-chi/chi/v5"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestVaultHandler_Endpoints(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	vaultRepo := fakes.NewInMemoryVaultRepository()
	vaultSvc := service.NewVaultService(vaultRepo, accRepo, &fakes.SerializedTxManager{})
	handler := httpAdapter.NewVaultHandler(vaultSvc)

	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accountID,
		Name:     "Main Bank",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(1000000),
	}))

	r := chi.NewRouter()
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
			next.ServeHTTP(w, req.WithContext(httpAdapter.WithDeviceID(req.Context(), deviceID)))
		})
	})
	r.Get("/api/v1/accounts/{accountId}/vaults", handler.ListVaultsByAccount)
	r.Post("/api/v1/accounts/{accountId}/vaults", handler.CreateVault)
	r.Post("/api/v1/vaults/{id}/allocate", handler.AllocateToVault)
	r.Post("/api/v1/vaults/{id}/withdraw", handler.WithdrawFromVault)
	r.Delete("/api/v1/vaults/{id}", handler.DeleteVault)

	var createdVaultID string

	t.Run("POST create vault returns 201 Created with Location header", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"name":          "Emergency Fund",
			"target_amount": "5000000.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts/"+accountID.String()+"/vaults", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusCreated, rec.Code)
		assert.Contains(t, rec.Header().Get("Location"), "/api/v1/vaults/")

		var env struct {
			Data struct {
				ID   string `json:"id"`
				Name string `json:"name"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "Emergency Fund", env.Data.Name)
		createdVaultID = env.Data.ID
	})

	t.Run("POST allocate within safe-to-spend returns 200 OK", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{"amount": "600000.00"})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/vaults/"+createdVaultID+"/allocate", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
	})

	t.Run("POST allocate exceeding safe-to-spend returns 422 Unprocessable Entity", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{"amount": "500000.00"})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/vaults/"+createdVaultID+"/allocate", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusUnprocessableEntity, rec.Code)
	})

	t.Run("GET list vaults returns summary with safe_to_spend", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/accounts/"+accountID.String()+"/vaults", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		var env struct {
			Data struct {
				AccountBalance string `json:"account_balance"`
				TotalAllocated string `json:"total_allocated"`
				SafeToSpend    string `json:"safe_to_spend"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "1000000.00", env.Data.AccountBalance)
		assert.Equal(t, "600000.00", env.Data.TotalAllocated)
		assert.Equal(t, "400000.00", env.Data.SafeToSpend)
	})

	t.Run("DELETE non-zero vault returns 409 Conflict", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodDelete, "/api/v1/vaults/"+createdVaultID, nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusConflict, rec.Code)
	})

	t.Run("POST withdraw full balance then DELETE returns 204 No Content", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{"amount": "600000.00"})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/vaults/"+createdVaultID+"/withdraw", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusOK, rec.Code)

		delReq := httptest.NewRequest(http.MethodDelete, "/api/v1/vaults/"+createdVaultID, nil)
		delRec := httptest.NewRecorder()
		r.ServeHTTP(delRec, delReq)
		require.Equal(t, http.StatusNoContent, delRec.Code)
	})
}
