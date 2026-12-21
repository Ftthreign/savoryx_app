package log_test

import (
	"bytes"
	"encoding/json"
	"io/fs"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"testing"

	logAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/log"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestMaskedLogger_RedactsFinancialAndSecretFields(t *testing.T) {
	var buf bytes.Buffer
	logger := logAdapter.NewMaskedLogger(&buf, slog.LevelInfo)

	logger.Info("http request completed",
		slog.String("method", "POST"),
		slog.String("path", "/api/v1/transactions"),
		slog.Int("status", 201),
		slog.Int64("duration_ms", 12),
		slog.String("device_id", "dev-123"),
		slog.String("amount", "150000"),
		slog.String("balance", "8500000"),
		slog.String("merchant", "Kopi Kenangan"),
		slog.String("notes", "Belanja harian"),
		slog.String("device_secret", "super-secret-hmac-key"),
		slog.String("token", "v4.local.sensitive-token"),
		slog.String("Authorization", "Bearer abc123"),
		slog.String("CurrentBalance", "999999"),
		slog.String("X-Signature", "deadbeef"),
		slog.Group("payload",
			slog.String("id", "tx-01"),
			slog.String("base_amount", "150000"),
			slog.String("note", "Rahasia"),
		),
	)

	raw := buf.String()
	// Sensitive values must NEVER appear anywhere in raw log output
	for _, forbidden := range []string{
		"150000",
		"8500000",
		"Kopi Kenangan",
		"Belanja harian",
		"super-secret-hmac-key",
		"v4.local.sensitive-token",
		"Bearer abc123",
		"999999",
		"deadbeef",
		"Rahasia",
	} {
		assert.NotContains(t, raw, forbidden, "sensitive value leaked into log output")
	}

	var entry map[string]any
	require.NoError(t, json.Unmarshal(buf.Bytes(), &entry))

	// Technical operational metadata must remain intact
	assert.Equal(t, "POST", entry["method"])
	assert.Equal(t, "/api/v1/transactions", entry["path"])
	assert.Equal(t, float64(201), entry["status"])
	assert.Equal(t, float64(12), entry["duration_ms"])
	assert.Equal(t, "dev-123", entry["device_id"])

	// All sensitive attributes must be replaced with [REDACTED]
	for _, key := range []string{
		"amount", "balance", "merchant", "notes", "device_secret",
		"token", "Authorization", "CurrentBalance", "X-Signature",
	} {
		assert.Equal(t, logAdapter.RedactedValue, entry[key], "key %s should be redacted", key)
	}

	payload, ok := entry["payload"].(map[string]any)
	require.True(t, ok, "nested group should remain a JSON object")
	assert.Equal(t, "tx-01", payload["id"])
	assert.Equal(t, logAdapter.RedactedValue, payload["base_amount"])
	assert.Equal(t, logAdapter.RedactedValue, payload["note"])
}

func TestStaticAudit_NoFmtPrintInProductionAPICode(t *testing.T) {
	roots := []string{
		filepath.Join("..", "..", "..", "cmd", "api"),
		filepath.Join("..", "..", "..", "internal"),
	}

	var violations []string
	for _, root := range roots {
		err := filepath.WalkDir(root, func(path string, d fs.DirEntry, err error) error {
			if err != nil {
				return err
			}
			if d.IsDir() || !strings.HasSuffix(d.Name(), ".go") || strings.HasSuffix(d.Name(), "_test.go") {
				return nil
			}
			content, readErr := os.ReadFile(path)
			if readErr != nil {
				return readErr
			}
			text := string(content)
			for _, bad := range []string{"fmt.Print(", "fmt.Printf(", "fmt.Println("} {
				if strings.Contains(text, bad) {
					violations = append(violations, path+": contains "+bad)
				}
			}
			return nil
		})
		require.NoError(t, err)
	}

	assert.Empty(t, violations, "production API code must use masked slog instead of fmt.Print*")
}
