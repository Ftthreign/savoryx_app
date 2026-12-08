package http_test

import (
	"bytes"
	"context"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/security"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/go-chi/chi/v5"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestDebtHandler_Endpoints(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	debtRepo := fakes.NewInMemoryDebtRepository()
	txRepo := fakes.NewInMemoryTransactionRepository()
	debtSvc := service.NewDebtService(debtRepo, accRepo, txRepo, &fakes.SerializedTxManager{})
	handler := httpAdapter.NewDebtHandler(debtSvc)

	deviceID := domain.NewUUIDv7()
	accountID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accountID,
		Name:     "Main Bank",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(100000),
	}))

	r := chi.NewRouter()
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
			next.ServeHTTP(w, req.WithContext(httpAdapter.WithDeviceID(req.Context(), deviceID)))
		})
	})
	r.Route("/api/v1/debts", func(debts chi.Router) {
		debts.Get("/", handler.ListDebts)
		debts.Post("/", handler.CreateDebt)
		debts.Post("/{id}/settle", handler.SettleDebt)
		debts.Delete("/{id}", handler.DeleteDebt)
	})

	var createdLentID string
	var createdBorrowedID string

	t.Run("POST create LENT debt returns 201 Created with Location header", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"person_name":  "Andi",
			"type":         "LENT",
			"total_amount": "150000.00",
			"due_date":     "2026-12-31",
			"notes":        "Dinner split",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/debts", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusCreated, rec.Code)
		assert.Contains(t, rec.Header().Get("Location"), "/api/v1/debts/")

		var env struct {
			Data struct {
				ID              string `json:"id"`
				PersonName      string `json:"person_name"`
				Type            string `json:"type"`
				TotalAmount     string `json:"total_amount"`
				RemainingAmount string `json:"remaining_amount"`
				IsSettled       bool   `json:"is_settled"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "Andi", env.Data.PersonName)
		assert.Equal(t, "LENT", env.Data.Type)
		assert.Equal(t, "150000.00", env.Data.TotalAmount)
		assert.Equal(t, "150000.00", env.Data.RemainingAmount)
		assert.False(t, env.Data.IsSettled)
		createdLentID = env.Data.ID
	})

	t.Run("POST create BORROWED debt returns 201 Created", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"person_name":  "Siti",
			"type":         "BORROWED",
			"total_amount": "500000.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/debts", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusCreated, rec.Code)
		var env struct {
			Data struct {
				ID string `json:"id"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		createdBorrowedID = env.Data.ID
	})

	t.Run("POST create invalid debt payload returns 400 Bad Request", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"person_name":  "",
			"type":         "INVALID",
			"total_amount": "-10",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/debts", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusBadRequest, rec.Code)
	})

	t.Run("GET list debts supports type filter and PaginationMeta", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/debts?type=LENT&include_settled=false&limit=10&offset=0", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		var env struct {
			Data []struct {
				ID   string `json:"id"`
				Type string `json:"type"`
			} `json:"data"`
			Meta httpAdapter.PaginationMeta `json:"meta"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		require.Len(t, env.Data, 1)
		assert.Equal(t, createdLentID, env.Data[0].ID)
		assert.Equal(t, 1, env.Meta.Total)
		assert.Equal(t, 10, env.Meta.Limit)
		assert.Equal(t, 0, env.Meta.Offset)
	})

	t.Run("GET list debts rejects invalid query parameters", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/debts?type=OTHER", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusBadRequest, rec.Code)

		req2 := httptest.NewRequest(http.MethodGet, "/api/v1/debts?include_settled=maybe", nil)
		rec2 := httptest.NewRecorder()
		r.ServeHTTP(rec2, req2)
		require.Equal(t, http.StatusBadRequest, rec2.Code)
	})

	t.Run("POST partial then full settlement returns 200 OK and 409 Conflict on re-settle", func(t *testing.T) {
		// Partial LENT settlement (50,000 of 150,000)
		partialBody, _ := json.Marshal(map[string]any{
			"account_id": accountID.String(),
			"amount":     "50000.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/debts/"+createdLentID+"/settle", bytes.NewReader(partialBody))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusOK, rec.Code)

		// Over-settlement returns 422 Unprocessable Entity
		overBody, _ := json.Marshal(map[string]any{
			"account_id": accountID.String(),
			"amount":     "200000.00",
		})
		overReq := httptest.NewRequest(http.MethodPost, "/api/v1/debts/"+createdLentID+"/settle", bytes.NewReader(overBody))
		overReq.Header.Set("Content-Type", "application/json")
		overRec := httptest.NewRecorder()
		r.ServeHTTP(overRec, overReq)
		require.Equal(t, http.StatusUnprocessableEntity, overRec.Code)

		// Full settlement omitting amount settles remaining 100,000
		fullBody, _ := json.Marshal(map[string]any{
			"account_id": accountID.String(),
		})
		fullReq := httptest.NewRequest(http.MethodPost, "/api/v1/debts/"+createdLentID+"/settle", bytes.NewReader(fullBody))
		fullReq.Header.Set("Content-Type", "application/json")
		fullRec := httptest.NewRecorder()
		r.ServeHTTP(fullRec, fullReq)
		require.Equal(t, http.StatusOK, fullRec.Code)

		var env struct {
			Data struct {
				SettledAmount string `json:"settled_amount"`
				Debt          struct {
					RemainingAmount string `json:"remaining_amount"`
					IsSettled       bool   `json:"is_settled"`
				} `json:"debt"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(fullRec.Body.Bytes(), &env))
		assert.Equal(t, "100000.00", env.Data.SettledAmount)
		assert.Equal(t, "0.00", env.Data.Debt.RemainingAmount)
		assert.True(t, env.Data.Debt.IsSettled)

		// Re-settling already settled debt returns 409 Conflict
		againReq := httptest.NewRequest(http.MethodPost, "/api/v1/debts/"+createdLentID+"/settle", bytes.NewReader(fullBody))
		againReq.Header.Set("Content-Type", "application/json")
		againRec := httptest.NewRecorder()
		r.ServeHTTP(againRec, againReq)
		require.Equal(t, http.StatusConflict, againRec.Code)
	})

	t.Run("POST settle BORROWED with insufficient balance returns 422 Unprocessable Entity", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"account_id": accountID.String(),
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/debts/"+createdBorrowedID+"/settle", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusUnprocessableEntity, rec.Code)
	})

	t.Run("DELETE debt returns 204 No Content and second delete returns 404 Not Found", func(t *testing.T) {
		delReq := httptest.NewRequest(http.MethodDelete, "/api/v1/debts/"+createdBorrowedID, nil)
		delRec := httptest.NewRecorder()
		r.ServeHTTP(delRec, delReq)
		require.Equal(t, http.StatusNoContent, delRec.Code)

		againReq := httptest.NewRequest(http.MethodDelete, "/api/v1/debts/"+createdBorrowedID, nil)
		againRec := httptest.NewRecorder()
		r.ServeHTTP(againRec, againReq)
		require.Equal(t, http.StatusNotFound, againRec.Code)
	})
}

func TestDebtRoutes_RouterIntegration(t *testing.T) {
	t.Parallel()

	logger := slog.New(slog.NewTextHandler(io.Discard, nil))
	accRepo := fakes.NewInMemoryAccountRepository()
	debtRepo := fakes.NewInMemoryDebtRepository()
	txRepo := fakes.NewInMemoryTransactionRepository()
	debtSvc := service.NewDebtService(debtRepo, accRepo, txRepo, &fakes.SerializedTxManager{})

	t.Run("returns 503 Service Unavailable in degraded mode without TokenManager", func(t *testing.T) {
		router := httpAdapter.SetupRouter(logger, nil, "1.0.0", "test", httpAdapter.WithDebtService(debtSvc))
		req := httptest.NewRequest(http.MethodGet, "/api/v1/debts", nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)
		require.Equal(t, http.StatusServiceUnavailable, rec.Code)
	})

	t.Run("enforces authentication and HMAC on mounted debt endpoints", func(t *testing.T) {
		tokenMgr, err := security.NewPasetoTokenManager("")
		require.NoError(t, err)

		router := httpAdapter.SetupRouter(
			logger,
			nil,
			"1.0.0",
			"test",
			httpAdapter.WithTokenManager(tokenMgr),
			httpAdapter.WithHMACSecretKey("debt-test-hmac-secret"),
			httpAdapter.WithDebtService(debtSvc),
		)

		// Unauthenticated request -> 401
		req := httptest.NewRequest(http.MethodGet, "/api/v1/debts", nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)
		require.Equal(t, http.StatusUnauthorized, rec.Code)

		// Authenticated GET -> 200
		token, err := tokenMgr.GenerateDeviceToken(domain.NewUUIDv7(), time.Hour)
		require.NoError(t, err)
		authReq := httptest.NewRequest(http.MethodGet, "/api/v1/debts", nil)
		authReq.Header.Set("Authorization", "Bearer "+token)
		authRec := httptest.NewRecorder()
		router.ServeHTTP(authRec, authReq)
		require.Equal(t, http.StatusOK, authRec.Code)

		// Authenticated POST without HMAC signature -> 401
		body, _ := json.Marshal(map[string]any{
			"person_name":  "Rina",
			"type":         "LENT",
			"total_amount": "50000",
		})
		postReq := httptest.NewRequest(http.MethodPost, "/api/v1/debts", bytes.NewReader(body))
		postReq.Header.Set("Authorization", "Bearer "+token)
		postReq.Header.Set("Content-Type", "application/json")
		postRec := httptest.NewRecorder()
		router.ServeHTTP(postRec, postReq)
		require.Equal(t, http.StatusUnauthorized, postRec.Code)
	})
}
