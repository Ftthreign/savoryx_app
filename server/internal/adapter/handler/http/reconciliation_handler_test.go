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

func TestReconciliationHandler_Endpoints(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	txRepo := fakes.NewInMemoryTransactionRepository()
	vaultRepo := fakes.NewInMemoryVaultRepository()
	recRepo := fakes.NewInMemoryReconciliationRepository()
	recSvc := service.NewReconciliationService(recRepo, accRepo, txRepo, vaultRepo, &fakes.SerializedTxManager{})
	handler := httpAdapter.NewReconciliationHandler(recSvc)

	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accountID,
		Name:     "Cash Wallet",
		Type:     domain.AccountTypeCash,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(1000000),
	}))

	r := chi.NewRouter()
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
			next.ServeHTTP(w, req.WithContext(httpAdapter.WithDeviceID(req.Context(), deviceID)))
		})
	})
	r.Post("/api/v1/accounts/{id}/reconcile", handler.ReconcileAccount)
	r.Get("/api/v1/accounts/{id}/reconciliations", handler.ListReconciliationLogs)

	t.Run("POST reconcile deficit returns 200 OK with adjustment transaction", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"physical_balance": "950000.00",
			"notes":            "Monthly physical cash count",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts/"+accountID.String()+"/reconcile", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				PreviousBalance       string `json:"previous_balance"`
				PhysicalBalance       string `json:"physical_balance"`
				Difference            string `json:"difference"`
				AdjustmentTransaction *struct {
					Type   string `json:"type"`
					Amount string `json:"amount"`
				} `json:"adjustment_transaction"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "1000000.00", env.Data.PreviousBalance)
		assert.Equal(t, "950000.00", env.Data.PhysicalBalance)
		assert.Equal(t, "-50000.00", env.Data.Difference)
		require.NotNil(t, env.Data.AdjustmentTransaction)
		assert.Equal(t, "RECONCILIATION_ADJUSTMENT", env.Data.AdjustmentTransaction.Type)
		assert.Equal(t, "50000.00", env.Data.AdjustmentTransaction.Amount)
	})

	t.Run("POST reconcile negative physical_balance returns 400 Bad Request", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"physical_balance": "-100.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts/"+accountID.String()+"/reconcile", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusBadRequest, rec.Code)
	})

	t.Run("GET reconciliation logs returns 200 OK with pagination meta", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/accounts/"+accountID.String()+"/reconciliations", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		var env struct {
			Data []map[string]any `json:"data"`
			Meta struct {
				Total int `json:"total"`
			} `json:"meta"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, 1, env.Meta.Total)
		assert.Len(t, env.Data, 1)
	})
}
