package http

import (
	"bytes"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/testutil"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/mocks"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestSecurityHardening_HeadersCORSBodyLimitAndTimeout(t *testing.T) {
	mockHealth := &mocks.MockHealthService{Status: "healthy", Err: nil}
	r := SetupRouter(
		testutil.DiscardLogger(),
		mockHealth,
		"1.0.0",
		"production",
		WithCORSAllowedOrigins([]string{"https://app.savoryx.io"}),
	)

	t.Run("Injects HSTS, CSP, nosniff, DENY, and strict CORS", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
		req.Header.Set("Origin", "https://app.savoryx.io")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, "max-age=31536000; includeSubDomains", rec.Header().Get("Strict-Transport-Security"))
		assert.Equal(t, "nosniff", rec.Header().Get("X-Content-Type-Options"))
		assert.Equal(t, "DENY", rec.Header().Get("X-Frame-Options"))
		assert.Equal(t, "default-src 'none'; frame-ancestors 'none'", rec.Header().Get("Content-Security-Policy"))
		assert.Equal(t, "https://app.savoryx.io", rec.Header().Get("Access-Control-Allow-Origin"))
	})

	t.Run("Does not reflect disallowed CORS origin", func(t *testing.T) {
		req := httptest.NewRequest(http.MethodGet, "/healthz", nil)
		req.Header.Set("Origin", "https://evil.example.com")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		assert.Empty(t, rec.Header().Get("Access-Control-Allow-Origin"))
	})

	t.Run("Rejects request body exceeding 1 MB with 413", func(t *testing.T) {
		oversized := bytes.Repeat([]byte("a"), int(DefaultMaxRequestBodyBytes)+128)
		req := httptest.NewRequest(http.MethodPost, "/api/v1/auth/register-device", bytes.NewReader(oversized))
		req.Header.Set("Content-Type", "application/json")
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusRequestEntityTooLarge, rec.Code)
	})

	t.Run("Enforces 15-second context deadline on routes", func(t *testing.T) {
		var deadline time.Time
		var hasDeadline bool

		r.Get("/_test_deadline", func(w http.ResponseWriter, req *http.Request) {
			deadline, hasDeadline = req.Context().Deadline()
			w.WriteHeader(http.StatusOK)
		})

		req := httptest.NewRequest(http.MethodGet, "/_test_deadline", nil)
		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)

		require.Equal(t, http.StatusOK, rec.Code)
		require.True(t, hasDeadline, "request context must have a deadline")
		remaining := time.Until(deadline)
		assert.LessOrEqual(t, remaining, DefaultRequestTimeout+time.Second)
	})
}
