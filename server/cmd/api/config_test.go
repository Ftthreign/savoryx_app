package main

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestConfig_ValidatePasetoSymmetricKey(t *testing.T) {
	t.Run("production fails fast when PASETO_SYMMETRIC_KEY is empty", func(t *testing.T) {
		cfg := &Config{
			AppEnv:             "production",
			PasetoSymmetricKey: "   ",
		}
		err := cfg.Validate()
		require.Error(t, err)
		assert.Contains(t, err.Error(), "PASETO_SYMMETRIC_KEY")
	})

	t.Run("production succeeds when PASETO_SYMMETRIC_KEY is set", func(t *testing.T) {
		cfg := &Config{
			AppEnv:             "production",
			PasetoSymmetricKey: devFallbackPasetoKeyHex,
		}
		require.NoError(t, cfg.Validate())
		assert.Equal(t, devFallbackPasetoKeyHex, cfg.EffectivePasetoSymmetricKey())
	})

	t.Run("development provides deterministic non-empty fallback PASETO key", func(t *testing.T) {
		cfg := &Config{AppEnv: "development"}
		require.NoError(t, cfg.Validate())
		assert.Len(t, cfg.EffectivePasetoSymmetricKey(), 64)
	})
}
