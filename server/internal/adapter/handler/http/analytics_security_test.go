package http

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strconv"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/security"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/ftthreign/savoryx_app/server/internal/testutil"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type analyticsSecurityEnv struct {
	router http.Handler
	tm     port.TokenManager
	clock  *fxFakeClock
}

func newAnalyticsSecurityEnv(t *testing.T, opts ...RouterOption) *analyticsSecurityEnv {
	t.Helper()

	tm, err := security.NewPasetoTokenManager("")
	require.NoError(t, err)

	clock := newFXFakeClock()
	analyticsRepo := fakes.NewInMemoryAnalyticsRepository(nil, nil, nil)
	analyticsSvc := service.NewAnalyticsService(analyticsRepo)

	routerOpts := []RouterOption{
		WithTokenManager(tm),
		WithAnalyticsService(analyticsSvc),
	}
	routerOpts = append(routerOpts, opts...)

	router := SetupRouter(
		testutil.DiscardLogger(),
		nil,
		"1.0.0",
		"test",
		routerOpts...,
	)

	return &analyticsSecurityEnv{router: router, tm: tm, clock: clock}
}

func (e *analyticsSecurityEnv) token(t *testing.T, deviceID domain.UUID) string {
	t.Helper()
	tok, err := e.tm.GenerateDeviceToken(deviceID, time.Hour)
	require.NoError(t, err)
	return tok
}

func (e *analyticsSecurityEnv) get(path, token string) *httptest.ResponseRecorder {
	req := httptest.NewRequest(http.MethodGet, path, nil)
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	e.router.ServeHTTP(rec, req)
	return rec
}

func TestAnalyticsSecurity_UnauthenticatedAndInvalidTokensRejected(t *testing.T) {
	t.Parallel()

	env := newAnalyticsSecurityEnv(t)
	paths := []string{
		"/api/v1/analytics/breakdown",
		"/api/v1/analytics/trends?months=12",
		"/api/v1/analytics/velocity",
	}

	for _, p := range paths {
		t.Run("missing token "+p, func(t *testing.T) {
			rec := env.get(p, "")
			require.Equal(t, http.StatusUnauthorized, rec.Code)
		})
		t.Run("invalid token "+p, func(t *testing.T) {
			rec := env.get(p, "v4.local.tampered-invalid-token")
			require.Equal(t, http.StatusUnauthorized, rec.Code)
		})
	}
}

func TestAnalyticsSecurity_DefaultLimitIs30PerMinute(t *testing.T) {
	t.Parallel()

	assert.Equal(t, 30, DefaultAnalyticsRateLimitPerMinute)

	env := newAnalyticsSecurityEnv(t) // uses default DefaultAnalyticsRateLimitPerMinute = 30 limiter
	tok := env.token(t, domain.NewUUIDv7())

	for i := 0; i < 30; i++ {
		rec := env.get("/api/v1/analytics/velocity", tok)
		require.Equal(t, http.StatusOK, rec.Code, "expected request %d within 30 rpm budget to pass", i+1)
	}

	rec := env.get("/api/v1/analytics/velocity", tok)
	require.Equal(t, http.StatusTooManyRequests, rec.Code)
	retryAfter := rec.Header().Get("Retry-After")
	require.NotEmpty(t, retryAfter)
	sec, err := strconv.Atoi(retryAfter)
	require.NoError(t, err)
	assert.GreaterOrEqual(t, sec, 1)

	var errBody ErrorEnvelope
	require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &errBody))
	assert.Equal(t, "rate_limit_exceeded", errBody.Error.Code)
}

func TestAnalyticsSecurity_QuotaSharedAcrossEndpointsAndIsolatedPerDevice(t *testing.T) {
	t.Parallel()

	clock := newFXFakeClock()
	limiter := NewRateLimiter(DefaultAnalyticsRateLimitPerMinute, WithClock(clock.Now))
	env := newAnalyticsSecurityEnv(t, WithAnalyticsRateLimiter(limiter))
	env.clock = clock

	devA := env.token(t, domain.NewUUIDv7())
	devB := env.token(t, domain.NewUUIDv7())

	paths := []string{
		"/api/v1/analytics/breakdown",
		"/api/v1/analytics/trends?months=6",
		"/api/v1/analytics/velocity",
	}

	// Exhaust 30 tokens for Device A across all 3 analytics endpoints.
	for i := 0; i < 30; i++ {
		rec := env.get(paths[i%len(paths)], devA)
		require.Equal(t, http.StatusOK, rec.Code)
	}

	// 31st request from Device A is rate-limited.
	blocked := env.get("/api/v1/analytics/breakdown", devA)
	require.Equal(t, http.StatusTooManyRequests, blocked.Code)

	// Device B keeps an independent 30 req/min quota.
	allowedB := env.get("/api/v1/analytics/breakdown", devB)
	require.Equal(t, http.StatusOK, allowedB.Code)

	// Advancing clock refills Device A bucket.
	env.clock.Advance(4 * time.Second)
	refilledA := env.get("/api/v1/analytics/trends", devA)
	require.Equal(t, http.StatusOK, refilledA.Code)
}
