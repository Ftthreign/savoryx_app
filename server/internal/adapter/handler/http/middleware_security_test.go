package http_test

import (
	"bytes"
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strconv"
	"testing"
	"time"

	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/mocks"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestVerifyHMACSignature(t *testing.T) {
	t.Parallel()

	const testSecret = "savoryx-super-secret-hmac-key-2026"

	echoBodyHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		body, err := io.ReadAll(r.Body)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write(body)
	})

	t.Run("GET requests bypass HMAC verification without headers", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		req := httptest.NewRequest(http.MethodGet, "/api/v1/accounts", nil)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
	})

	t.Run("unconfigured empty secret returns 500 on mutation", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature("   ")(echoBodyHandler)
		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewBufferString(`{"name":"Cash"}`))
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusInternalServerError, rec.Code)
		var env httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "internal_error", env.Error.Code)
	})

	t.Run("missing X-Signature or X-Timestamp header returns 401 missing_signature", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)

		// Missing both
		req1 := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewBufferString(`{"name":"Cash"}`))
		rec1 := httptest.NewRecorder()
		handler.ServeHTTP(rec1, req1)
		assert.Equal(t, http.StatusUnauthorized, rec1.Code)
		var env1 httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec1.Body.Bytes(), &env1))
		assert.Equal(t, "missing_signature", env1.Error.Code)

		// Missing X-Timestamp
		req2 := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewBufferString(`{"name":"Cash"}`))
		req2.Header.Set("X-Signature", "deadbeef")
		rec2 := httptest.NewRecorder()
		handler.ServeHTTP(rec2, req2)
		assert.Equal(t, http.StatusUnauthorized, rec2.Code)
		var env2 httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec2.Body.Bytes(), &env2))
		assert.Equal(t, "missing_signature", env2.Error.Code)
	})

	t.Run("invalid X-Timestamp format returns 401 invalid_timestamp", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewBufferString(`{"name":"Cash"}`))
		req.Header.Set("X-Timestamp", "not-a-timestamp")
		req.Header.Set("X-Signature", "deadbeef")
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusUnauthorized, rec.Code)
		var env httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "invalid_timestamp", env.Error.Code)
	})

	t.Run("expired and future timestamps beyond 60s return 401 clock_skew_exceeded", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{"name":"BCA","balance":"100000.00"}`)

		// 90 seconds in the past
		expiredTS := time.Now().UTC().Add(-90 * time.Second).Format(time.RFC3339)
		sigPast := httpAdapter.ComputeHMACSignature(testSecret, expiredTS, http.MethodPost, "/api/v1/accounts", payload)
		reqPast := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewReader(payload))
		reqPast.Header.Set("X-Timestamp", expiredTS)
		reqPast.Header.Set("X-Signature", sigPast)
		recPast := httptest.NewRecorder()
		handler.ServeHTTP(recPast, reqPast)
		assert.Equal(t, http.StatusUnauthorized, recPast.Code)
		serverTimePast := recPast.Header().Get("X-Server-Time")
		require.NotEmpty(t, serverTimePast, "X-Server-Time must be set on clock skew rejection")
		_, parsePastErr := time.Parse(time.RFC3339Nano, serverTimePast)
		assert.NoError(t, parsePastErr)
		var envPast httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recPast.Body.Bytes(), &envPast))
		assert.Equal(t, "clock_skew_exceeded", envPast.Error.Code)

		// 120 seconds in the future
		futureTS := time.Now().UTC().Add(120 * time.Second).Format(time.RFC3339)
		sigFuture := httpAdapter.ComputeHMACSignature(testSecret, futureTS, http.MethodPost, "/api/v1/accounts", payload)
		reqFuture := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewReader(payload))
		reqFuture.Header.Set("X-Timestamp", futureTS)
		reqFuture.Header.Set("X-Signature", sigFuture)
		recFuture := httptest.NewRecorder()
		handler.ServeHTTP(recFuture, reqFuture)
		assert.Equal(t, http.StatusUnauthorized, recFuture.Code)
		serverTimeFuture := recFuture.Header().Get("X-Server-Time")
		require.NotEmpty(t, serverTimeFuture, "X-Server-Time must be set on clock skew rejection")
		_, parseFutureErr := time.Parse(time.RFC3339Nano, serverTimeFuture)
		assert.NoError(t, parseFutureErr)
		var envFuture httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recFuture.Body.Bytes(), &envFuture))
		assert.Equal(t, "clock_skew_exceeded", envFuture.Error.Code)
	})

	t.Run("valid canonical HMAC-SHA256 signature succeeds and preserves request body", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{"name":"BCA Primary","type":"BANK","currency":"IDR","balance":"2500000.00"}`)
		ts := time.Now().UTC().Format(time.RFC3339)
		sig := httpAdapter.ComputeHMACSignature(testSecret, ts, http.MethodPost, "/api/v1/accounts", payload)

		req := httptest.NewRequest(http.MethodPost, "/api/v1/accounts", bytes.NewReader(payload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", sig)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, string(payload), rec.Body.String(), "downstream handler must receive full request body")
	})

	t.Run("valid signature with unix epoch seconds and sha256= prefix succeeds", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{"balance":"750000.00"}`)
		ts := strconv.FormatInt(time.Now().UTC().Unix(), 10)
		sig := httpAdapter.ComputeHMACSignature(testSecret, ts, http.MethodPut, "/api/v1/accounts/123/balance", payload)

		req := httptest.NewRequest(http.MethodPut, "/api/v1/accounts/123/balance", bytes.NewReader(payload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", "sha256="+sig)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, string(payload), rec.Body.String())
	})

	t.Run("tampered payload body is rejected with 401 invalid_signature", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		originalPayload := []byte(`{"amount":"50000.00"}`)
		tamperedPayload := []byte(`{"amount":"99999999.00"}`)
		ts := time.Now().UTC().Format(time.RFC3339)
		sig := httpAdapter.ComputeHMACSignature(testSecret, ts, http.MethodPost, "/api/v1/transactions", originalPayload)

		req := httptest.NewRequest(http.MethodPost, "/api/v1/transactions", bytes.NewReader(tamperedPayload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", sig)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusUnauthorized, rec.Code)
		var env httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "invalid_signature", env.Error.Code)
	})

	t.Run("tampered HTTP method or path is rejected with 401 invalid_signature", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{}`)
		ts := time.Now().UTC().Format(time.RFC3339)
		sig := httpAdapter.ComputeHMACSignature(testSecret, ts, http.MethodPut, "/api/v1/accounts/acc-1", payload)

		// Attacker replays signature on DELETE /api/v1/accounts/acc-2
		req := httptest.NewRequest(http.MethodDelete, "/api/v1/accounts/acc-2", bytes.NewReader(payload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", sig)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusUnauthorized, rec.Code)
		var env httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "invalid_signature", env.Error.Code)
	})

	t.Run("valid pipe-delimited canonical HMAC-SHA256 signature succeeds", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.RequireValidHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{"last_pulled_at":"2026-11-10T00:00:00Z"}`)
		ts := time.Now().UTC().Format(time.RFC3339Nano)
		sig := httpAdapter.ComputePipeHMACSignature(testSecret, ts, http.MethodPost, "/api/v1/sync/pull", payload)

		req := httptest.NewRequest(http.MethodPost, "/api/v1/sync/pull", bytes.NewReader(payload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", sig)
		rec := httptest.NewRecorder()

		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusOK, rec.Code)
		assert.Equal(t, string(payload), rec.Body.String())
	})

	t.Run("X-Device-ID validation rejects malformed, zero, and mismatched device IDs", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.VerifyHMACSignature(testSecret)(echoBodyHandler)
		payload := []byte(`{"accounts":[]}`)
		ts := time.Now().UTC().Format(time.RFC3339)
		sig := httpAdapter.ComputePipeHMACSignature(testSecret, ts, http.MethodPost, "/api/v1/sync/push", payload)

		authDeviceID := domain.NewUUIDv7()
		otherDeviceID := domain.NewUUIDv7()

		// Malformed X-Device-ID
		reqInvalid := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqInvalid = reqInvalid.WithContext(httpAdapter.WithDeviceID(reqInvalid.Context(), authDeviceID))
		reqInvalid.Header.Set("X-Device-ID", "not-a-uuid")
		reqInvalid.Header.Set("X-Timestamp", ts)
		reqInvalid.Header.Set("X-Signature", sig)
		recInvalid := httptest.NewRecorder()
		handler.ServeHTTP(recInvalid, reqInvalid)
		assert.Equal(t, http.StatusUnauthorized, recInvalid.Code)
		var envInvalid httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recInvalid.Body.Bytes(), &envInvalid))
		assert.Equal(t, "invalid_device_id", envInvalid.Error.Code)

		// Zero UUID in X-Device-ID
		reqZero := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqZero = reqZero.WithContext(httpAdapter.WithDeviceID(reqZero.Context(), authDeviceID))
		reqZero.Header.Set("X-Device-ID", domain.NilUUID.String())
		reqZero.Header.Set("X-Timestamp", ts)
		reqZero.Header.Set("X-Signature", sig)
		recZero := httptest.NewRecorder()
		handler.ServeHTTP(recZero, reqZero)
		assert.Equal(t, http.StatusUnauthorized, recZero.Code)
		var envZero httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recZero.Body.Bytes(), &envZero))
		assert.Equal(t, "invalid_device_id", envZero.Error.Code)

		// Spoofed X-Device-ID differing from authenticated token context
		reqMismatch := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqMismatch = reqMismatch.WithContext(httpAdapter.WithDeviceID(reqMismatch.Context(), authDeviceID))
		reqMismatch.Header.Set("X-Device-ID", otherDeviceID.String())
		reqMismatch.Header.Set("X-Timestamp", ts)
		reqMismatch.Header.Set("X-Signature", sig)
		recMismatch := httptest.NewRecorder()
		handler.ServeHTTP(recMismatch, reqMismatch)
		assert.Equal(t, http.StatusUnauthorized, recMismatch.Code)
		var envMismatch httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recMismatch.Body.Bytes(), &envMismatch))
		assert.Equal(t, "device_id_mismatch", envMismatch.Error.Code)

		// Matching X-Device-ID succeeds
		reqMatch := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqMatch = reqMatch.WithContext(httpAdapter.WithDeviceID(reqMatch.Context(), authDeviceID))
		reqMatch.Header.Set("X-Device-ID", authDeviceID.String())
		reqMatch.Header.Set("X-Timestamp", ts)
		reqMatch.Header.Set("X-Signature", sig)
		recMatch := httptest.NewRecorder()
		handler.ServeHTTP(recMatch, reqMatch)
		assert.Equal(t, http.StatusOK, recMatch.Code)
		assert.Equal(t, string(payload), recMatch.Body.String())
	})
}

func TestCORS_SyncHeaders(t *testing.T) {
	t.Parallel()

	handler := httpAdapter.CORS(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
	}))

	req := httptest.NewRequest(http.MethodOptions, "/api/v1/sync/push", nil)
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, req)

	assert.Equal(t, http.StatusNoContent, rec.Code)
	assert.Contains(t, rec.Header().Get("Access-Control-Allow-Headers"), "X-Device-ID")
	assert.Contains(t, rec.Header().Get("Access-Control-Allow-Headers"), "X-Timestamp")
	assert.Contains(t, rec.Header().Get("Access-Control-Allow-Headers"), "X-Signature")
	assert.Contains(t, rec.Header().Get("Access-Control-Expose-Headers"), "X-Server-Time")
	assert.Contains(t, rec.Header().Get("Access-Control-Expose-Headers"), "Retry-After")
}

type mockDeviceSecretResolver struct {
	secrets map[domain.UUID]string
	revoked map[domain.UUID]bool
}

func (m *mockDeviceSecretResolver) ResolveDeviceSecret(_ context.Context, deviceID domain.UUID) (string, error) {
	if m.revoked[deviceID] {
		return "", domain.ErrDeviceRevoked
	}
	s, ok := m.secrets[deviceID]
	if !ok {
		return "", domain.ErrUnauthorized
	}
	return s, nil
}

func TestVerifyHMACSignature_LegacyRejectedAndPerDeviceBound(t *testing.T) {
	t.Parallel()

	echoBodyHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
	})

	t.Run("legacy HMAC signature without method and path is rejected", func(t *testing.T) {
		t.Parallel()

		const secret = "legacy-test-secret"
		handler := httpAdapter.VerifyHMACSignature(secret)(echoBodyHandler)
		payload := []byte(`{"amount":"50000"}`)
		ts := time.Now().UTC().Format(time.RFC3339)

		mac := hmac.New(sha256.New, []byte(secret))
		_, _ = mac.Write([]byte(ts))
		_, _ = mac.Write(payload)
		legacySig := hex.EncodeToString(mac.Sum(nil))

		req := httptest.NewRequest(http.MethodPost, "/api/v1/transactions", bytes.NewReader(payload))
		req.Header.Set("X-Timestamp", ts)
		req.Header.Set("X-Signature", legacySig)
		rec := httptest.NewRecorder()
		handler.ServeHTTP(rec, req)

		assert.Equal(t, http.StatusUnauthorized, rec.Code)
		var env httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(rec.Body.Bytes(), &env))
		assert.Equal(t, "invalid_signature", env.Error.Code)
	})

	t.Run("per-device secret resolver enforces device-bound secret and rejects revoked devices", func(t *testing.T) {
		t.Parallel()

		deviceA := domain.NewUUIDv7()
		deviceB := domain.NewUUIDv7()
		deviceRevoked := domain.NewUUIDv7()

		resolver := &mockDeviceSecretResolver{
			secrets: map[domain.UUID]string{
				deviceA: "secret-device-A",
				deviceB: "secret-device-B",
			},
			revoked: map[domain.UUID]bool{
				deviceRevoked: true,
			},
		}

		handler := httpAdapter.VerifyHMACSignatureWithResolver("", resolver)(echoBodyHandler)
		payload := []byte(`{"accounts":[]}`)
		ts := time.Now().UTC().Format(time.RFC3339)

		// Device A signing with Device A's secret succeeds
		sigA := httpAdapter.ComputePipeHMACSignature("secret-device-A", ts, http.MethodPost, "/api/v1/sync/push", payload)
		reqOK := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqOK = reqOK.WithContext(httpAdapter.WithDeviceID(reqOK.Context(), deviceA))
		reqOK.Header.Set("X-Device-ID", deviceA.String())
		reqOK.Header.Set("X-Timestamp", ts)
		reqOK.Header.Set("X-Signature", sigA)
		recOK := httptest.NewRecorder()
		handler.ServeHTTP(recOK, reqOK)
		assert.Equal(t, http.StatusOK, recOK.Code)

		// Device A signing with Device B's secret fails
		sigB := httpAdapter.ComputePipeHMACSignature("secret-device-B", ts, http.MethodPost, "/api/v1/sync/push", payload)
		reqMismatch := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqMismatch = reqMismatch.WithContext(httpAdapter.WithDeviceID(reqMismatch.Context(), deviceA))
		reqMismatch.Header.Set("X-Device-ID", deviceA.String())
		reqMismatch.Header.Set("X-Timestamp", ts)
		reqMismatch.Header.Set("X-Signature", sigB)
		recMismatch := httptest.NewRecorder()
		handler.ServeHTTP(recMismatch, reqMismatch)
		assert.Equal(t, http.StatusUnauthorized, recMismatch.Code)

		// Revoked device returns 401 device_revoked
		reqRev := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(payload))
		reqRev = reqRev.WithContext(httpAdapter.WithDeviceID(reqRev.Context(), deviceRevoked))
		reqRev.Header.Set("X-Device-ID", deviceRevoked.String())
		reqRev.Header.Set("X-Timestamp", ts)
		reqRev.Header.Set("X-Signature", sigA)
		recRev := httptest.NewRecorder()
		handler.ServeHTTP(recRev, reqRev)
		assert.Equal(t, http.StatusUnauthorized, recRev.Code)
		var envRev httpAdapter.ErrorEnvelope
		require.NoError(t, json.Unmarshal(recRev.Body.Bytes(), &envRev))
		assert.Equal(t, "device_revoked", envRev.Error.Code)
	})
}

func TestHardeningBE3_BodyLimits_CORS_Swagger_And_503(t *testing.T) {
	t.Parallel()

	echoOK := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
	})

	t.Run("VerifyHMACSignature rejects >64KB regular payload with 413 and allows 128KB on /sync/push", func(t *testing.T) {
		t.Parallel()

		const secret = "test-secret-413"
		handler := httpAdapter.VerifyHMACSignature(secret)(echoOK)
		ts := time.Now().UTC().Format(time.RFC3339)

		// >64KB on regular route -> 413 payload_too_large
		oversizedRegular := bytes.Repeat([]byte("a"), int(httpAdapter.MaxRequestBodyBytes)+10)
		sigReg := httpAdapter.ComputePipeHMACSignature(secret, ts, http.MethodPost, "/api/v1/transactions", oversizedRegular)
		reqReg := httptest.NewRequest(http.MethodPost, "/api/v1/transactions", bytes.NewReader(oversizedRegular))
		reqReg.Header.Set("X-Timestamp", ts)
		reqReg.Header.Set("X-Signature", sigReg)
		recReg := httptest.NewRecorder()
		handler.ServeHTTP(recReg, reqReg)
		assert.Equal(t, http.StatusRequestEntityTooLarge, recReg.Code)

		// 128KB on /api/v1/sync/push -> allowed (up to 512KB)
		syncPayload := bytes.Repeat([]byte("b"), 128*1024)
		sigPush := httpAdapter.ComputePipeHMACSignature(secret, ts, http.MethodPost, "/api/v1/sync/push", syncPayload)
		reqPush := httptest.NewRequest(http.MethodPost, "/api/v1/sync/push", bytes.NewReader(syncPayload))
		reqPush.Header.Set("X-Timestamp", ts)
		reqPush.Header.Set("X-Signature", sigPush)
		recPush := httptest.NewRecorder()
		handler.ServeHTTP(recPush, reqPush)
		assert.Equal(t, http.StatusOK, recPush.Code)
	})

	t.Run("CORSWithOrigins restricts Access-Control-Allow-Origin to allowlist", func(t *testing.T) {
		t.Parallel()

		handler := httpAdapter.CORSWithOrigins([]string{"https://app.savoryx.id"})(echoOK)

		reqAllowed := httptest.NewRequest(http.MethodOptions, "/api/v1/ping", nil)
		reqAllowed.Header.Set("Origin", "https://app.savoryx.id")
		recAllowed := httptest.NewRecorder()
		handler.ServeHTTP(recAllowed, reqAllowed)
		assert.Equal(t, "https://app.savoryx.id", recAllowed.Header().Get("Access-Control-Allow-Origin"))

		reqBlocked := httptest.NewRequest(http.MethodOptions, "/api/v1/ping", nil)
		reqBlocked.Header.Set("Origin", "https://evil.example")
		recBlocked := httptest.NewRecorder()
		handler.ServeHTTP(recBlocked, reqBlocked)
		assert.Empty(t, recBlocked.Header().Get("Access-Control-Allow-Origin"))
	})

	t.Run("Production router disables Swagger/OpenAPI and returns 503 when DB/TokenManager unavailable", func(t *testing.T) {
		t.Parallel()

		logger := slog.New(slog.NewJSONHandler(io.Discard, nil))
		r := httpAdapter.SetupRouter(logger, &mocks.MockHealthService{Status: "degraded"}, "1.0.0", "production")

		recSwagger := httptest.NewRecorder()
		r.ServeHTTP(recSwagger, httptest.NewRequest(http.MethodGet, "/swagger", nil))
		assert.Equal(t, http.StatusNotFound, recSwagger.Code)

		recDocs := httptest.NewRecorder()
		r.ServeHTTP(recDocs, httptest.NewRequest(http.MethodGet, "/docs/openapi.yaml", nil))
		assert.Equal(t, http.StatusNotFound, recDocs.Code)

		recDBDown := httptest.NewRecorder()
		r.ServeHTTP(recDBDown, httptest.NewRequest(http.MethodGet, "/api/v1/accounts", nil))
		assert.Equal(t, http.StatusServiceUnavailable, recDBDown.Code)
	})
}
