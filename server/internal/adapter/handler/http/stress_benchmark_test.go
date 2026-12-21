package http_test

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"slices"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	logAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/log"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type noopPinger struct{}

func (noopPinger) Ping(_ context.Context) error { return nil }

func TestHighLoadStress_1000Requests_Sub50msP99(t *testing.T) {
	logger := logAdapter.NewMaskedLogger(io.Discard, slog.LevelError)
	healthSvc := service.NewHealthService(noopPinger{})
	router := httpAdapter.SetupRouter(logger, healthSvc, "1.0.0", "test")

	const (
		totalRequests = 1000
		workers       = 50
	)

	latencies := make([]time.Duration, totalRequests)
	var failedCount atomic.Int64
	var wg sync.WaitGroup
	perWorker := totalRequests / workers

	startAll := time.Now()
	for w := 0; w < workers; w++ {
		wg.Add(1)
		go func(workerID int) {
			defer wg.Done()
			base := workerID * perWorker
			for i := 0; i < perWorker; i++ {
				reqStart := time.Now()
				req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
				rec := httptest.NewRecorder()
				router.ServeHTTP(rec, req)
				latencies[base+i] = time.Since(reqStart)
				if rec.Code != http.StatusOK {
					failedCount.Add(1)
				}
			}
		}(w)
	}
	wg.Wait()
	elapsed := time.Since(startAll)

	require.Zero(t, failedCount.Load(), "all 1,000 concurrent requests must succeed")

	slices.Sort(latencies)
	p50 := latencies[totalRequests*50/100]
	p95 := latencies[totalRequests*95/100]
	p99 := latencies[totalRequests*99/100]
	rps := float64(totalRequests) / elapsed.Seconds()

	t.Logf("Stress 1,000 reqs (%d workers): throughput=%.0f req/s, p50=%s, p95=%s, p99=%s",
		workers, rps, p50, p95, p99)

	assert.Less(t, p99, 50*time.Millisecond, "p99 latency must stay below 50ms under 1,000 req burst")
}

func BenchmarkHighLoadHTTPPipeline(b *testing.B) {
	logger := logAdapter.NewMaskedLogger(io.Discard, slog.LevelError)
	healthSvc := service.NewHealthService(noopPinger{})
	router := httpAdapter.SetupRouter(logger, healthSvc, "1.0.0", "test")

	b.ReportAllocs()
	b.ResetTimer()
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
			rec := httptest.NewRecorder()
			router.ServeHTTP(rec, req)
			if rec.Code != http.StatusOK {
				b.Fatalf("unexpected status %d", rec.Code)
			}
		}
	})
}
