package main

import (
	"errors"
	"fmt"
	"strings"

	"github.com/caarlos0/env/v10"
)

const devFallbackPasetoKeyHex = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"

type Config struct {
	AppEnv             string `env:"APP_ENV" envDefault:"development"`
	Port               int    `env:"PORT" envDefault:"8080"`
	DatabaseURL        string `env:"DATABASE_URL" envDefault:"postgres://savoryx_user:savoryx_secret@127.0.0.1:5433/savoryx_db?sslmode=disable"`
	HMACSecretKey      string `env:"HMAC_SECRET_KEY"`
	PasetoSymmetricKey string `env:"PASETO_SYMMETRIC_KEY"`
	CORSAllowedOrigins string `env:"CORS_ALLOWED_ORIGINS" envDefault:"*"`
	TLSCertFile        string `env:"TLS_CERT_FILE"`
	TLSKeyFile         string `env:"TLS_KEY_FILE"`
	BackupStorageDir   string `env:"BACKUP_STORAGE_DIR" envDefault:"/var/lib/savoryx/backups"`
}

func LoadConfig() (*Config, error) {
	cfg := &Config{}
	if err := env.Parse(cfg); err != nil {
		return nil, fmt.Errorf("failed to parse environment config: %w", err)
	}
	if err := cfg.Validate(); err != nil {
		return nil, err
	}
	return cfg, nil
}

// Validate enforces fail-fast security invariants, preventing ephemeral keys in production.
func (c *Config) Validate() error {
	if strings.EqualFold(strings.TrimSpace(c.AppEnv), "production") {
		if strings.TrimSpace(c.PasetoSymmetricKey) == "" {
			return errors.New("PASETO_SYMMETRIC_KEY must be configured in production")
		}
	}
	hasCert := strings.TrimSpace(c.TLSCertFile) != ""
	hasKey := strings.TrimSpace(c.TLSKeyFile) != ""
	if hasCert != hasKey {
		return errors.New("TLS_CERT_FILE and TLS_KEY_FILE must both be set when enabling TLS")
	}
	return nil
}

// TLSEnabled reports whether both TLS certificate and private key paths are configured.
func (c *Config) TLSEnabled() bool {
	return strings.TrimSpace(c.TLSCertFile) != "" && strings.TrimSpace(c.TLSKeyFile) != ""
}

// EffectivePasetoSymmetricKey returns the configured 256-bit hex key or a deterministic dev key.
func (c *Config) EffectivePasetoSymmetricKey() string {
	trimmed := strings.TrimSpace(c.PasetoSymmetricKey)
	if trimmed != "" {
		return trimmed
	}
	return devFallbackPasetoKeyHex
}

// ParsedCORSOrigins splits CORS_ALLOWED_ORIGINS into a trimmed slice of origins.
func (c *Config) ParsedCORSOrigins() []string {
	parts := strings.Split(c.CORSAllowedOrigins, ",")
	origins := make([]string, 0, len(parts))
	for _, p := range parts {
		if trimmed := strings.TrimSpace(p); trimmed != "" {
			origins = append(origins, trimmed)
		}
	}
	return origins
}
