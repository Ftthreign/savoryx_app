package log

import (
	"io"
	"log/slog"
	"strings"
)

// RedactedValue is the canonical replacement string emitted whenever a
// sensitive financial or credential attribute is passed to slog.
const RedactedValue = "[REDACTED]"

var sensitiveExactKeys = map[string]struct{}{
	"amount":          {},
	"balance":         {},
	"merchant":        {},
	"note":            {},
	"notes":           {},
	"device_secret":   {},
	"secret":          {},
	"token":           {},
	"authorization":   {},
	"password":        {},
	"passphrase":      {},
	"pin":             {},
	"signature":       {},
	"x_signature":     {},
	"card_number":     {},
	"account_number":  {},
	"difference":      {},
	"purchase_price":  {},
	"reflection_note": {},
}

var sensitiveKeyTokens = []string{
	"amount",
	"balance",
	"merchant",
	"secret",
	"token",
	"password",
	"passphrase",
	"signature",
	"authorization",
	"note",
}

// IsSensitiveKey reports whether key represents a financial detail or secret
// that must never appear in server logs per AGENTS.md section 4.2.
func IsSensitiveKey(key string) bool {
	normalized := normalizeKey(key)
	if normalized == "" {
		return false
	}
	if _, exact := sensitiveExactKeys[normalized]; exact {
		return true
	}

	parts := strings.Split(normalized, "_")
	for _, part := range parts {
		for _, tok := range sensitiveKeyTokens {
			if part == tok || part == tok+"s" {
				return true
			}
		}
	}
	return false
}

// ReplaceSensitiveAttr is a slog.HandlerOptions.ReplaceAttr function that
// recursively redacts financial and secret attributes while preserving
// technical operational metadata (method, path, status, duration_ms, device_id).
func ReplaceSensitiveAttr(_ []string, a slog.Attr) slog.Attr {
	return maskAttr(a)
}

func maskAttr(a slog.Attr) slog.Attr {
	if IsSensitiveKey(a.Key) {
		return slog.String(a.Key, RedactedValue)
	}
	if a.Value.Kind() == slog.KindGroup {
		groupAttrs := a.Value.Group()
		masked := make([]any, len(groupAttrs))
		for i, ga := range groupAttrs {
			masked[i] = maskAttr(ga)
		}
		return slog.Group(a.Key, masked...)
	}
	return a
}

func NewMaskedJSONHandler(w io.Writer, opts *slog.HandlerOptions) *slog.JSONHandler {
	effective := slog.HandlerOptions{
		Level: slog.LevelInfo,
	}
	var customReplace func([]string, slog.Attr) slog.Attr
	if opts != nil {
		effective = *opts
		customReplace = opts.ReplaceAttr
	}

	effective.ReplaceAttr = func(groups []string, a slog.Attr) slog.Attr {
		masked := ReplaceSensitiveAttr(groups, a)
		if customReplace != nil {
			masked = customReplace(groups, masked)
			masked = ReplaceSensitiveAttr(groups, masked)
		}
		return masked
	}

	return slog.NewJSONHandler(w, &effective)
}

// NewMaskedLogger creates a structured JSON slog.Logger with financial masking enabled.
func NewMaskedLogger(w io.Writer, level slog.Level) *slog.Logger {
	return slog.New(NewMaskedJSONHandler(w, &slog.HandlerOptions{
		Level: level,
	}))
}

func normalizeKey(key string) string {
	trimmed := strings.TrimSpace(key)
	if trimmed == "" {
		return ""
	}
	var b strings.Builder
	b.Grow(len(trimmed) + 4)
	for i, r := range trimmed {
		switch {
		case r == '-' || r == '.' || r == ' ':
			b.WriteByte('_')
		case r >= 'A' && r <= 'Z':
			if i > 0 {
				prev := trimmed[i-1]
				if prev >= 'a' && prev <= 'z' {
					b.WriteByte('_')
				}
			}
			b.WriteByte(byte(r + ('a' - 'A')))
		default:
			b.WriteRune(r)
		}
	}
	return b.String()
}
