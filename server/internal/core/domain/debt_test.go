package domain_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestDebt_ValidateAndCanSettle(t *testing.T) {
	t.Parallel()

	now := time.Now().UTC()
	newValidDebt := func() *domain.Debt {
		return &domain.Debt{
			ID:              domain.NewUUIDv7(),
			DeviceID:        domain.NewUUIDv7(),
			PersonName:      "Andi Pratama",
			Type:            domain.DebtTypeLent,
			TotalAmount:     decimal.NewFromInt(150000),
			RemainingAmount: decimal.NewFromInt(100000),
			CreatedAt:       now,
			UpdatedAt:       now,
		}
	}

	t.Run("valid debt passes validation", func(t *testing.T) {
		t.Parallel()
		require.NoError(t, newValidDebt().Validate())
	})

	t.Run("rejects blank person name and negative remaining", func(t *testing.T) {
		t.Parallel()
		d := newValidDebt()
		d.PersonName = "   "
		assert.ErrorIs(t, d.Validate(), domain.ErrInvalidInput)

		d2 := newValidDebt()
		d2.RemainingAmount = decimal.NewFromInt(200000)
		assert.ErrorIs(t, d2.Validate(), domain.ErrInvalidInput)
	})

	t.Run("CanSettle checks bounds and settled state", func(t *testing.T) {
		t.Parallel()
		d := newValidDebt()
		require.NoError(t, d.CanSettle(decimal.NewFromInt(50000)))
		assert.ErrorIs(t, d.CanSettle(decimal.NewFromInt(150000)), domain.ErrSettlementExceedsRemaining)
		assert.ErrorIs(t, d.CanSettle(decimal.Zero), domain.ErrInvalidInput)

		d.IsSettled = true
		assert.ErrorIs(t, d.CanSettle(decimal.NewFromInt(10000)), domain.ErrDebtAlreadySettled)
	})

	t.Run("ParseDebtType parses case-insensitively", func(t *testing.T) {
		t.Parallel()
		parsed, err := domain.ParseDebtType("borrowed")
		require.NoError(t, err)
		assert.Equal(t, domain.DebtTypeBorrowed, parsed)

		_, err = domain.ParseDebtType("OTHER")
		assert.ErrorIs(t, err, domain.ErrInvalidInput)
	})
}
