package http_test

import (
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

func TestAnalyticsHandler_Endpoints(t *testing.T) {
	t.Parallel()

	ctx := context.Background()
	accRepo := fakes.NewInMemoryAccountRepository()
	catRepo := fakes.NewInMemoryCategoryRepository()
	txRepo := fakes.NewInMemoryTransactionRepository()

	accID := domain.NewUUIDv7()
	require.NoError(t, accRepo.Create(ctx, &domain.Account{
		ID:       accID,
		Name:     "Main Bank",
		Type:     domain.AccountTypeBank,
		Currency: "IDR",
		Balance:  decimal.NewFromInt(12000000),
	}))

	catNeeds := domain.NewUUIDv7()
	catWants := domain.NewUUIDv7()
	require.NoError(t, catRepo.Create(ctx, &domain.Category{ID: catNeeds, Name: "Groceries", Icon: "cart", Color: "#8DB355", IsWants: false}))
	require.NoError(t, catRepo.Create(ctx, &domain.Category{ID: catWants, Name: "Cinema", Icon: "film", Color: "#D90000", IsWants: true}))

	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		Type:               domain.TransactionTypeIncome,
		Amount:             decimal.NewFromInt(8000000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(8000000),
		TransactionDate:    time.Date(2026, 12, 1, 9, 0, 0, 0, time.UTC),
	}))
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		CategoryID:         &catNeeds,
		Type:               domain.TransactionTypeExpense,
		Amount:             decimal.NewFromInt(1500000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(1500000),
		TransactionDate:    time.Date(2026, 12, 4, 12, 0, 0, 0, time.UTC),
	}))
	require.NoError(t, txRepo.Create(ctx, &domain.Transaction{
		ID:                 domain.NewUUIDv7(),
		AccountID:          accID,
		CategoryID:         &catWants,
		Type:               domain.TransactionTypeExpense,
		Amount:             decimal.NewFromInt(500000),
		Currency:           "IDR",
		ExchangeRateToBase: decimal.NewFromInt(1),
		BaseAmount:         decimal.NewFromInt(500000),
		TransactionDate:    time.Date(2026, 12, 6, 19, 0, 0, 0, time.UTC),
	}))

	analyticsRepo := fakes.NewInMemoryAnalyticsRepository(txRepo, catRepo, accRepo)
	analyticsSvc := service.NewAnalyticsService(analyticsRepo)
	fixedNow := time.Date(2026, 12, 10, 10, 0, 0, 0, time.UTC)
	handler := httpAdapter.NewAnalyticsHandler(
		analyticsSvc,
		httpAdapter.WithAnalyticsHandlerClock(func() time.Time { return fixedNow }),
	)

	deviceID := domain.NewUUIDv7()
	r := chi.NewRouter()
	r.Use(func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
			next.ServeHTTP(w, req.WithContext(httpAdapter.WithDeviceID(req.Context(), deviceID)))
		})
	})
	r.Route("/api/v1/analytics", func(analytics chi.Router) {
		analytics.Get("/breakdown", handler.GetBreakdown)
		analytics.Get("/trends", handler.GetTrends)
		analytics.Get("/velocity", handler.GetVelocity)
	})

	t.Run("GET breakdown returns category slices and Needs vs Wants ratio", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/breakdown?start_date=2026-12-01&end_date=2026-12-31", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				StartDate         string `json:"start_date"`
				EndDate           string `json:"end_date"`
				TotalExpense      string `json:"total_expense"`
				NeedsTotal        string `json:"needs_total"`
				WantsTotal        string `json:"wants_total"`
				NeedsPercentageBP int64  `json:"needs_percentage_basis_points"`
				WantsPercentageBP int64  `json:"wants_percentage_basis_points"`
				Items             []struct {
					CategoryName string `json:"category_name"`
					TotalAmount  string `json:"total_amount"`
					PercentageBP int64  `json:"percentage_basis_points"`
				} `json:"items"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "2026-12-01", env.Data.StartDate)
		assert.Equal(t, "2026-12-31", env.Data.EndDate)
		assert.Equal(t, "2000000.00", env.Data.TotalExpense)
		assert.Equal(t, "1500000.00", env.Data.NeedsTotal)
		assert.Equal(t, "500000.00", env.Data.WantsTotal)
		assert.Equal(t, int64(7500), env.Data.NeedsPercentageBP)
		assert.Equal(t, int64(2500), env.Data.WantsPercentageBP)
		require.Len(t, env.Data.Items, 2)
		assert.Equal(t, "Groceries", env.Data.Items[0].CategoryName)
	})

	t.Run("GET breakdown defaults to current month and rejects partial/inverted dates", func(t *testing.T) {
		reqDefault := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/breakdown", nil)
		recDefault := httptest.NewRecorder()
		r.ServeHTTP(recDefault, reqDefault)
		require.Equal(t, http.StatusOK, recDefault.Code)

		reqHalf := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/breakdown?start_date=2026-12-01", nil)
		recHalf := httptest.NewRecorder()
		r.ServeHTTP(recHalf, reqHalf)
		require.Equal(t, http.StatusBadRequest, recHalf.Code)

		reqBadFmt := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/breakdown?start_date=2026/12/01&end_date=2026-12-31", nil)
		recBadFmt := httptest.NewRecorder()
		r.ServeHTTP(recBadFmt, reqBadFmt)
		require.Equal(t, http.StatusBadRequest, recBadFmt.Code)

		reqInv := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/breakdown?start_date=2026-12-31&end_date=2026-12-01", nil)
		recInv := httptest.NewRecorder()
		r.ServeHTTP(recInv, reqInv)
		require.Equal(t, http.StatusBadRequest, recInv.Code)
	})

	t.Run("GET trends returns N monthly points and validates months bounds", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/trends?months=3", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				Months       int    `json:"months"`
				TotalIncome  string `json:"total_income"`
				TotalExpense string `json:"total_expense"`
				NetChange    string `json:"net_change"`
				Points       []struct {
					Period string `json:"period"`
				} `json:"points"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, 3, env.Data.Months)
		assert.Equal(t, "8000000.00", env.Data.TotalIncome)
		assert.Equal(t, "2000000.00", env.Data.TotalExpense)
		assert.Equal(t, "6000000.00", env.Data.NetChange)
		require.Len(t, env.Data.Points, 3)

		reqDefault := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/trends", nil)
		recDefault := httptest.NewRecorder()
		r.ServeHTTP(recDefault, reqDefault)
		require.Equal(t, http.StatusOK, recDefault.Code)

		reqBad := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/trends?months=25", nil)
		recBad := httptest.NewRecorder()
		r.ServeHTTP(recBad, reqBad)
		require.Equal(t, http.StatusBadRequest, recBad.Code)
	})

	t.Run("GET velocity returns cashflow projections and validates period", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/velocity?period=2026-12", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		require.Equal(t, http.StatusOK, rec.Code)

		var env struct {
			Data struct {
				Period                 string `json:"period"`
				CurrentNetWorth        string `json:"current_net_worth"`
				PriorQuarterNetWorth   string `json:"prior_quarter_net_worth"`
				NetWorthVelocityBP     int64  `json:"net_worth_velocity_basis_points"`
				SavingsRateBP          int64  `json:"savings_rate_basis_points"`
				AverageDailySpend      string `json:"average_daily_spend"`
				ProjectedMonthEndSpend string `json:"projected_month_end_spend"`
				ElapsedDays            int    `json:"elapsed_days"`
				TotalDays              int    `json:"total_days"`
			} `json:"data"`
		}
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "2026-12", env.Data.Period)
		assert.Equal(t, "12000000.00", env.Data.CurrentNetWorth)
		assert.Equal(t, "6000000.00", env.Data.PriorQuarterNetWorth)
		assert.Equal(t, int64(10000), env.Data.NetWorthVelocityBP)
		assert.Equal(t, int64(7500), env.Data.SavingsRateBP)
		assert.Equal(t, 10, env.Data.ElapsedDays)
		assert.Equal(t, 31, env.Data.TotalDays)
		assert.Equal(t, "200000.00", env.Data.AverageDailySpend)
		assert.Equal(t, "6200000.00", env.Data.ProjectedMonthEndSpend)

		reqBad := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/velocity?period=2026-13", nil)
		recBad := httptest.NewRecorder()
		r.ServeHTTP(recBad, reqBad)
		require.Equal(t, http.StatusBadRequest, recBad.Code)
	})
}

func TestAnalyticsRoutes_RouterIntegration(t *testing.T) {
	t.Parallel()

	logger := slog.New(slog.NewTextHandler(io.Discard, nil))
	analyticsRepo := fakes.NewInMemoryAnalyticsRepository(nil, nil, nil)
	analyticsSvc := service.NewAnalyticsService(analyticsRepo)

	t.Run("returns 503 Service Unavailable without TokenManager", func(t *testing.T) {
		router := httpAdapter.SetupRouter(logger, nil, "1.0.0", "test", httpAdapter.WithAnalyticsService(analyticsSvc))
		req := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/velocity", nil)
		rec := httptest.NewRecorder()
		router.ServeHTTP(rec, req)
		require.Equal(t, http.StatusServiceUnavailable, rec.Code)
	})

	t.Run("enforces PASETO auth on mounted analytics routes", func(t *testing.T) {
		tokenMgr, err := security.NewPasetoTokenManager("")
		require.NoError(t, err)

		router := httpAdapter.SetupRouter(
			logger,
			nil,
			"1.0.0",
			"test",
			httpAdapter.WithTokenManager(tokenMgr),
			httpAdapter.WithAnalyticsService(analyticsSvc),
		)

		unauthReq := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/trends?months=6", nil)
		unauthRec := httptest.NewRecorder()
		router.ServeHTTP(unauthRec, unauthReq)
		require.Equal(t, http.StatusUnauthorized, unauthRec.Code)

		token, err := tokenMgr.GenerateDeviceToken(domain.NewUUIDv7(), time.Hour)
		require.NoError(t, err)

		authReq := httptest.NewRequest(http.MethodGet, "/api/v1/analytics/trends?months=6", nil)
		authReq.Header.Set("Authorization", "Bearer "+token)
		authRec := httptest.NewRecorder()
		router.ServeHTTP(authRec, authReq)
		require.Equal(t, http.StatusOK, authRec.Code)
	})
}
