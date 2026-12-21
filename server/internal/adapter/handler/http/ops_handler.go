package http

import (
	"fmt"
	"net/http"
	"strings"
	"sync/atomic"
	"time"

	"github.com/go-chi/chi/v5/middleware"
)

// PoolStatsSnapshot captures a point-in-time view of pgxpool connection metrics
// without coupling the HTTP adapter directly to pgxpool internals.
type PoolStatsSnapshot struct {
	AcquiredConns int32
	IdleConns     int32
	TotalConns    int32
	MaxConns      int32
}

// PoolStatsProvider returns current DB pool metrics or nil if DB is uninitialized.
type PoolStatsProvider func() *PoolStatsSnapshot

var latencyBucketBounds = []float64{0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1.0}

// MetricsRegistry tracks HTTP request rates, latency histograms, in-flight
// requests, and database pool gauges using lock-free atomics for Prometheus
// text exposition (0.0.4) with zero external dependency bloat.
type MetricsRegistry struct {
	status2xx atomic.Uint64
	status3xx atomic.Uint64
	status4xx atomic.Uint64
	status5xx atomic.Uint64

	inFlight atomic.Int64

	// Cumulative latency histogram buckets matching latencyBucketBounds + +Inf.
	buckets         [9]atomic.Uint64
	durationSumUsec atomic.Uint64
	durationCount   atomic.Uint64

	poolStats PoolStatsProvider
}

// NewMetricsRegistry creates a Prometheus-compatible metrics collector.
func NewMetricsRegistry(poolStats PoolStatsProvider) *MetricsRegistry {
	return &MetricsRegistry{poolStats: poolStats}
}

// Middleware records status class, in-flight count, and request latency for
// every HTTP request served by the router.
func (m *MetricsRegistry) Middleware() func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.URL.Path == "/metrics" {
				next.ServeHTTP(w, r)
				return
			}

			m.inFlight.Add(1)
			start := time.Now()
			ww := middleware.NewWrapResponseWriter(w, r.ProtoMajor)

			defer func() {
				elapsed := time.Since(start)
				m.inFlight.Add(-1)
				status := ww.Status()
				if status == 0 {
					status = http.StatusOK
				}
				m.record(status, elapsed)
			}()

			next.ServeHTTP(ww, r)
		})
	}
}

func (m *MetricsRegistry) record(status int, elapsed time.Duration) {
	switch {
	case status >= 200 && status < 300:
		m.status2xx.Add(1)
	case status >= 300 && status < 400:
		m.status3xx.Add(1)
	case status >= 400 && status < 500:
		m.status4xx.Add(1)
	default:
		m.status5xx.Add(1)
	}

	secs := elapsed.Seconds()
	for i, bound := range latencyBucketBounds {
		if secs <= bound {
			m.buckets[i].Add(1)
		}
	}
	m.buckets[len(latencyBucketBounds)].Add(1) // +Inf

	usec := elapsed.Microseconds()
	if usec > 0 {
		m.durationSumUsec.Add(uint64(usec))
	}
	m.durationCount.Add(1)
}

// RenderPrometheus formats all collected metrics in Prometheus text exposition 0.0.4.
func (m *MetricsRegistry) RenderPrometheus() string {
	var b strings.Builder
	b.Grow(1024)

	b.WriteString("# HELP savoryx_http_requests_total Total HTTP requests partitioned by status class.\n")
	b.WriteString("# TYPE savoryx_http_requests_total counter\n")
	fmt.Fprintf(&b, "savoryx_http_requests_total{status_class=\"2xx\"} %d\n", m.status2xx.Load())
	fmt.Fprintf(&b, "savoryx_http_requests_total{status_class=\"3xx\"} %d\n", m.status3xx.Load())
	fmt.Fprintf(&b, "savoryx_http_requests_total{status_class=\"4xx\"} %d\n", m.status4xx.Load())
	fmt.Fprintf(&b, "savoryx_http_requests_total{status_class=\"5xx\"} %d\n", m.status5xx.Load())

	b.WriteString("# HELP savoryx_http_requests_in_flight Current number of active HTTP requests.\n")
	b.WriteString("# TYPE savoryx_http_requests_in_flight gauge\n")
	fmt.Fprintf(&b, "savoryx_http_requests_in_flight %d\n", m.inFlight.Load())

	b.WriteString("# HELP savoryx_http_request_duration_seconds HTTP request latency histogram in seconds.\n")
	b.WriteString("# TYPE savoryx_http_request_duration_seconds histogram\n")
	for i, bound := range latencyBucketBounds {
		fmt.Fprintf(&b, "savoryx_http_request_duration_seconds_bucket{le=\"%.3f\"} %d\n", bound, m.buckets[i].Load())
	}
	fmt.Fprintf(&b, "savoryx_http_request_duration_seconds_bucket{le=\"+Inf\"} %d\n", m.buckets[len(latencyBucketBounds)].Load())
	fmt.Fprintf(&b, "savoryx_http_request_duration_seconds_sum %.6f\n", float64(m.durationSumUsec.Load())/1e6)
	fmt.Fprintf(&b, "savoryx_http_request_duration_seconds_count %d\n", m.durationCount.Load())

	if m.poolStats != nil {
		if stats := m.poolStats(); stats != nil {
			b.WriteString("# HELP savoryx_db_pool_acquired_conns Currently acquired PostgreSQL connections.\n")
			b.WriteString("# TYPE savoryx_db_pool_acquired_conns gauge\n")
			fmt.Fprintf(&b, "savoryx_db_pool_acquired_conns %d\n", stats.AcquiredConns)

			b.WriteString("# HELP savoryx_db_pool_idle_conns Currently idle PostgreSQL connections.\n")
			b.WriteString("# TYPE savoryx_db_pool_idle_conns gauge\n")
			fmt.Fprintf(&b, "savoryx_db_pool_idle_conns %d\n", stats.IdleConns)

			b.WriteString("# HELP savoryx_db_pool_total_conns Total open PostgreSQL connections in pool.\n")
			b.WriteString("# TYPE savoryx_db_pool_total_conns gauge\n")
			fmt.Fprintf(&b, "savoryx_db_pool_total_conns %d\n", stats.TotalConns)

			b.WriteString("# HELP savoryx_db_pool_max_conns Configured maximum PostgreSQL pool connections.\n")
			b.WriteString("# TYPE savoryx_db_pool_max_conns gauge\n")
			fmt.Fprintf(&b, "savoryx_db_pool_max_conns %d\n", stats.MaxConns)
		}
	}

	return b.String()
}

// OpsHandler serves operational readiness and Prometheus metrics endpoints.
type OpsHandler struct {
	healthHandler *HealthHandler
	metrics       *MetricsRegistry
}

// NewOpsHandler constructs an OpsHandler backed by healthHandler and metrics.
func NewOpsHandler(healthHandler *HealthHandler, metrics *MetricsRegistry) *OpsHandler {
	return &OpsHandler{
		healthHandler: healthHandler,
		metrics:       metrics,
	}
}

// Ready handles GET /ready by delegating to the database readiness probe.
func (h *OpsHandler) Ready(w http.ResponseWriter, r *http.Request) {
	h.healthHandler.Readiness(w, r)
}

// Metrics handles GET /metrics in Prometheus text exposition format 0.0.4.
func (h *OpsHandler) Metrics(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "text/plain; version=0.0.4; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte(h.metrics.RenderPrometheus()))
}
