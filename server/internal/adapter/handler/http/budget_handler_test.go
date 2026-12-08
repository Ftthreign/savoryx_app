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

func TestBudgetHandler_Endpoints(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	budgetRepo := fakes.NewInMemoryBudgetRepository()
	refDate := time.Date(2026, 4, 15, 10, 0, 0, 0, time.UTC)
	budgetSvc := service.NewBudgetServiceWithOptions(
		budgetRepo,
		&fakes.SerializedTxManager{},
		service.WithBudgetClock(func() time.Time { return refDate }),
	)
	handler := httpAdapter.NewBudgetHandler(budgetSvc)

	deviceID := domain.NewUUIDv7()
	catFoodID := domain.NewUUIDv7()

	r := chi.NewRouter()
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
			next.ServeHTTP(w, req.WithContext(httpAdapter.WithDeviceID(req.Context(), deviceID)))
		})
	})
	r.Route("/api/v1/budgets", func(budgets chi.Router) {
		budgets.Get("/", handler.ListBudgetsByPeriod)
		budgets.Post("/", handler.UpsertBudget)
		budgets.Post("/rollover", handler.ApplyRollover)
	})

	// Seed March 2026 budget with 200.00 spent out of 1000.00 -> +800.00 surplus
	_, err := budgetRepo.Upsert(ctx, &domain.Budget{
		ID:              domain.NewUUIDv7(),
		DeviceID:        deviceID,
		CategoryID:      catFoodID,
		Period:          "2026-03",
		AllocatedAmount: decimal.NewFromInt(1000),
		SpentAmount:     decimal.NewFromInt(200),
		RolloverAmount:  decimal.Zero,
		IsActive:        true,
	})
	require.NoError(t, err)

	t.Run("POST upsert budget creates April budget and returns 200 OK", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"category_id":      catFoodID.String(),
			"period":           "2026-04",
			"allocated_amount": "3000.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/budgets", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				Period             string `json:"period"`
				AllocatedAmount    string `json:"allocated_amount"`
				EffectiveAllocated string `json:"effective_allocated"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "2026-04", env.Data.Period)
		assert.Equal(t, "3000.00", env.Data.AllocatedAmount)
		assert.Equal(t, "3000.00", env.Data.EffectiveAllocated)
	})

	t.Run("POST upsert budget rejects invalid period and negative allocated amount", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"category_id":      catFoodID.String(),
			"period":           "2026/13",
			"allocated_amount": "100.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/budgets", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusBadRequest, rec.Code)

		negBody, _ := json.Marshal(map[string]any{
			"category_id":      catFoodID.String(),
			"period":           "2026-04",
			"allocated_amount": "-10.00",
		})
		negReq := httptest.NewRequest(http.MethodPost, "/api/v1/budgets", bytes.NewReader(negBody))
		negReq.Header.Set("Content-Type", "application/json")
		negRec := httptest.NewRecorder()
		r.ServeHTTP(negRec, negReq)
		require.Equal(t, http.StatusBadRequest, negRec.Code)
	})

	t.Run("POST rollover carries capped surplus from 2026-03 to 2026-04", func(t *testing.T) {
		body, _ := json.Marshal(map[string]any{
			"target_period":   "2026-04",
			"prior_period":    "2026-03",
			"max_surplus_cap": "500.00",
		})
		req := httptest.NewRequest(http.MethodPost, "/api/v1/budgets/rollover", bytes.NewReader(body))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				TargetPeriod         string `json:"target_period"`
				PriorPeriod          string `json:"prior_period"`
				TotalRolloverApplied string `json:"total_rollover_applied"`
				UpdatedBudgets       []struct {
					RolloverAmount     string `json:"rollover_amount"`
					EffectiveAllocated string `json:"effective_allocated"`
				} `json:"updated_budgets"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "2026-04", env.Data.TargetPeriod)
		assert.Equal(t, "2026-03", env.Data.PriorPeriod)
		assert.Equal(t, "500.00", env.Data.TotalRolloverApplied)
		require.Len(t, env.Data.UpdatedBudgets, 1)
		assert.Equal(t, "500.00", env.Data.UpdatedBudgets[0].RolloverAmount)
		assert.Equal(t, "3500.00", env.Data.UpdatedBudgets[0].EffectiveAllocated)
	})

	t.Run("POST rollover rejects negative max_surplus_cap and same period", func(t *testing.T) {
		negBody, _ := json.Marshal(map[string]any{
			"target_period":   "2026-04",
			"max_surplus_cap": "-50.00",
		})
		negReq := httptest.NewRequest(http.MethodPost, "/api/v1/budgets/rollover", bytes.NewReader(negBody))
		negReq.Header.Set("Content-Type", "application/json")
		negRec := httptest.NewRecorder()
		r.ServeHTTP(negRec, negReq)
		require.Equal(t, http.StatusBadRequest, negRec.Code)

		sameBody, _ := json.Marshal(map[string]any{
			"target_period": "2026-04",
			"prior_period":  "2026-04",
		})
		sameReq := httptest.NewRequest(http.MethodPost, "/api/v1/budgets/rollover", bytes.NewReader(sameBody))
		sameReq.Header.Set("Content-Type", "application/json")
		sameRec := httptest.NewRecorder()
		r.ServeHTTP(sameRec, sameReq)
		require.Equal(t, http.StatusBadRequest, sameRec.Code)
	})

	t.Run("GET budgets by period returns DailyRunway summary", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/budgets?period=2026-04", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				Period               string `json:"period"`
				EffectiveBudget      string `json:"effective_budget"`
				RemainingBudget      string `json:"remaining_budget"`
				DailySafeToSpend     string `json:"daily_safe_to_spend"`
				TotalRolloverApplied string `json:"total_rollover_applied"`
				RemainingDays        int    `json:"remaining_days"`
				PaceStatus           string `json:"pace_status"`
				Budgets              []struct {
					RolloverAmount string `json:"rollover_amount"`
				} `json:"budgets"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "2026-04", env.Data.Period)
		assert.Equal(t, "3500.00", env.Data.EffectiveBudget)
		assert.Equal(t, "3500.00", env.Data.RemainingBudget)
		assert.Equal(t, "500.00", env.Data.TotalRolloverApplied)
		assert.Equal(t, 16, env.Data.RemainingDays)
		assert.Equal(t, "218.75", env.Data.DailySafeToSpend)
		assert.Equal(t, string(domain.PaceStatusOnTrack), env.Data.PaceStatus)
		require.Len(t, env.Data.Budgets, 1)
		assert.Equal(t, "500.00", env.Data.Budgets[0].RolloverAmount)
	})

	t.Run("GET budgets without period defaults to current month and rejects malformed period", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/budgets", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusOK, rec.Code)

		badReq := httptest.NewRequest(http.MethodGet, "/api/v1/budgets?period=bad", nil)
		badRec := httptest.NewRecorder()
		r.ServeHTTP(badRec, badReq)
		require.Equal(t, http.StatusBadRequest, badRec.Code)
	})
}

func TestBudgetRoutes_RouterIntegration(t *testing.T) {
	t.Parallel()

	logger := slog.New(slog.NewTextHandler(io.Discard, nil))
	budgetRepo := fakes.NewInMemoryBudgetRepository()
	budgetSvc := service.NewBudgetService(budgetRepo, &fakes.SerializedTxManager{})

	t.Run("returns 503 Service Unavailable without TokenManager", func(t *testing.T) {
		router := httpAdapter.SetupRouter(logger, nil, "1.0.0", "test", httpAdapter.WithBudgetService(budgetSvc))
		req := httptest.NewRequest(http.MethodGet, "/api/v1/budgets?period=2026-04", nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)
		require.Equal(t, http.StatusServiceUnavailable, rec.Code)
	})

	t.Run("enforces authentication and HMAC on mounted budget endpoints", func(t *testing.T) {
		tokenMgr, err := security.NewPasetoTokenManager("")
		require.NoError(t, err)

		router := httpAdapter.SetupRouter(
			logger,
			nil,
			"1.0.0",
			"test",
			httpAdapter.WithTokenManager(tokenMgr),
			httpAdapter.WithHMACSecretKey("budget-test-hmac-secret"),
			httpAdapter.WithBudgetService(budgetSvc),
		)

		req := httptest.NewRequest(http.MethodGet, "/api/v1/budgets?period=2026-04", nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)
		require.Equal(t, http.StatusUnauthorized, rec.Code)

		token, err := tokenMgr.GenerateDeviceToken(domain.NewUUIDv7(), time.Hour)
		require.NoError(t, err)
		authReq := httptest.NewRequest(http.MethodGet, "/api/v1/budgets?period=2026-04", nil)
		authReq.Header.Set("Authorization", "Bearer "+token)
		authRec := httptest.NewRecorder()
		router.ServeHTTP(authRec, authReq)
		require.Equal(t, http.StatusOK, authRec.Code)

		body, _ := json.Marshal(map[string]any{
			"category_id":      domain.NewUUIDv7().String(),
			"period":           "2026-04",
			"allocated_amount": "1000.00",
		})
		postReq := httptest.NewRequest(http.MethodPost, "/api/v1/budgets", bytes.NewReader(body))
		postReq.Header.Set("Authorization", "Bearer "+token)
		postReq.Header.Set("Content-Type", "application/json")
		postRec := httptest.NewRecorder()
		router.ServeHTTP(postRec, postReq)
		require.Equal(t, http.StatusUnauthorized, postRec.Code)
	})
}
