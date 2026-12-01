package domain_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestVault_Validate(t *testing.T) {
	t.Parallel()

	now := time.Now().UTC()
	target := decimal.NewFromInt(10000000)
	validVault := func() *domain.Vault {
		return &domain.Vault{
			ID:             domain.NewUUIDv7(),
			DeviceID:       domain.NewUUIDv7(),
			AccountID:      domain.NewUUIDv7(),
			Name:           "Emergency Fund",
			TargetAmount:   &target,
			CurrentBalance: decimal.NewFromInt(2500000),
			Icon:           "shield",
			ColorHex:       "#8DB355",
			CreatedAt:      now,
			UpdatedAt:      now,
		}
	}

	tests := []struct {
		name    string
		mutate  func(*domain.Vault)
		wantErr error
	}{
		{
			name:   "valid vault passes",
			mutate: func(v *domain.Vault) {},
		},
		{
			name:   "zero balance and nil target passes",
			mutate: func(v *domain.Vault) { v.TargetAmount = nil; v.CurrentBalance = decimal.Zero },
		},
		{
			name:    "zero vault ID fails",
			mutate:  func(v *domain.Vault) { v.ID = domain.NilUUID },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "zero device ID fails",
			mutate:  func(v *domain.Vault) { v.DeviceID = domain.NilUUID },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "zero account ID fails",
			mutate:  func(v *domain.Vault) { v.AccountID = domain.NilUUID },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "empty name fails",
			mutate:  func(v *domain.Vault) { v.Name = "   " },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name: "non-positive target amount fails",
			mutate: func(v *domain.Vault) {
				zero := decimal.Zero
				v.TargetAmount = &zero
			},
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "negative current balance fails",
			mutate:  func(v *domain.Vault) { v.CurrentBalance = decimal.NewFromInt(-1) },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "invalid color hex fails",
			mutate:  func(v *domain.Vault) { v.ColorHex = "8DB355" },
			wantErr: domain.ErrInvalidInput,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			v := validVault()
			tc.mutate(v)
			err := v.Validate()
			if tc.wantErr != nil {
				require.ErrorIs(t, err, tc.wantErr)
			} else {
				require.NoError(t, err)
			}
		})
	}
}

func TestVault_CanWithdraw(t *testing.T) {
	t.Parallel()

	baseVault := func(locked bool, bal int64) *domain.Vault {
		return &domain.Vault{
			ID:             domain.NewUUIDv7(),
			DeviceID:       domain.NewUUIDv7(),
			AccountID:      domain.NewUUIDv7(),
			Name:           "Holiday",
			CurrentBalance: decimal.NewFromInt(bal),
			IsLocked:       locked,
		}
	}

	t.Run("happy path partial withdrawal", func(t *testing.T) {
		t.Parallel()
		v := baseVault(false, 500000)
		assert.NoError(t, v.CanWithdraw(decimal.NewFromInt(200000)))
	})

	t.Run("locked vault rejects withdrawal", func(t *testing.T) {
		t.Parallel()
		v := baseVault(true, 500000)
		assert.ErrorIs(t, v.CanWithdraw(decimal.NewFromInt(100000)), domain.ErrVaultLocked)
	})

	t.Run("exceeding balance rejects withdrawal", func(t *testing.T) {
		t.Parallel()
		v := baseVault(false, 500000)
		assert.ErrorIs(t, v.CanWithdraw(decimal.NewFromInt(500001)), domain.ErrInsufficientVaultBalance)
	})

	t.Run("non-positive amount rejects withdrawal", func(t *testing.T) {
		t.Parallel()
		v := baseVault(false, 500000)
		assert.ErrorIs(t, v.CanWithdraw(decimal.Zero), domain.ErrInvalidInput)
	})
}
