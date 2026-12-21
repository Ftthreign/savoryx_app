package http

import (
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/ftthreign/savoryx_app/server/internal/testutil"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/mocks"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestOpsEndpoints_ReadyAndPrometheusMetrics(t *testing.T) {
	mockHealth := &mocks.MockHealthService{Status: "healthy", Err: nil}
	r := SetupRouter(
		testutil.DiscardLogger(),
		mockHealth,
		"1.0.0",
		"test",
		WithPoolStatsProvider(func() *PoolStatsSnapshot {
			return &PoolStatsSnapshot{
				AcquiredConns: 4,
				IdleConns:     6,
				TotalConns:    10,
				MaxConns:      50,
			}
		}),
	)

	// 1. GET /ready returns 200 when DB is healthy
	readyReq := httptest.NewRequest(http.MethodGet, "/ready", nil)
	readyRec := httptest.NewRecorder()
	r.ServeHTTP(readyRec, readyReq)
	assert.Equal(t, http.StatusOK, readyRec.Code)

	// 2. Trigger a 404 to verify 4xx status class counter
	notFoundReq := httptest.NewRequest(http.MethodGet, "/does-not-exist", nil)
	notFoundRec := httptest.NewRecorder()
	r.ServeHTTP(notFoundRec, notFoundReq)
	assert.Equal(t, http.StatusNotFound, notFoundRec.Code)

	// 3. GET /metrics exposes Prometheus text 0.0.4 format with HTTP & DB pool metrics
	metricsReq := httptest.NewRequest(http.MethodGet, "/metrics", nil)
	metricsRec := httptest.NewRecorder()
	r.ServeHTTP(metricsRec, metricsReq)

	require.Equal(t, http.StatusOK, metricsRec.Code)
	assert.Equal(t, "text/plain; version=0.0.4; charset=utf-8", metricsRec.Header().Get("Content-Type"))

	body := metricsRec.Body.String()
	assert.Contains(t, body, `savoryx_http_requests_total{status_class="2xx"} 1`)
	assert.Contains(t, body, `savoryx_http_requests_total{status_class="4xx"} 1`)
	assert.Contains(t, body, `savoryx_http_request_duration_seconds_count 2`)
	assert.Contains(t, body, `savoryx_db_pool_acquired_conns 4`)
	assert.Contains(t, body, `savoryx_db_pool_idle_conns 6`)
	assert.Contains(t, body, `savoryx_db_pool_total_conns 10`)
	assert.Contains(t, body, `savoryx_db_pool_max_conns 50`)
}

func TestOpsEndpoints_ReadyReturns503WhenDBUnavailable(t *testing.T) {
	mockHealth := &mocks.MockHealthService{Status: "degraded", Err: errors.New("connection refused")}
	r := SetupRouter(testutil.DiscardLogger(), mockHealth, "1.0.0", "test")

	req := httptest.NewRequest(http.MethodGet, "/ready", nil)
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	assert.Equal(t, http.StatusServiceUnavailable, rec.Code)
}
