package domain_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestBudget_ValidateAndCalculations(t *testing.T) {
	t.Parallel()

	now := time.Now().UTC()
	newValidBudget := func() *domain.Budget {
		return &domain.Budget{
			ID:              domain.NewUUIDv7(),
			DeviceID:        domain.NewUUIDv7(),
			CategoryID:      domain.NewUUIDv7(),
			Period:          "2026-12",
			AllocatedAmount: decimal.NewFromInt(3000000),
			SpentAmount:     decimal.NewFromInt(850000),
			RolloverAmount:  decimal.NewFromInt(500000),
			IsActive:        true,
			CreatedAt:       now,
			UpdatedAt:       now,
		}
	}

	t.Run("valid budget computes effective allocated and remaining accurately", func(t *testing.T) {
		t.Parallel()
		b := newValidBudget()
		require.NoError(t, b.Validate())
		assert.True(t, b.EffectiveAllocated().Equal(decimal.NewFromInt(3500000)))
		assert.True(t, b.RemainingAmount().Equal(decimal.NewFromInt(2650000)))
	})

	t.Run("deficit rollover larger than base clamps EffectiveAllocated to zero", func(t *testing.T) {
		t.Parallel()
		b := newValidBudget()
		b.AllocatedAmount = decimal.NewFromInt(1000000)
		b.RolloverAmount = decimal.NewFromInt(-1500000)
		require.NoError(t, b.Validate())
		assert.True(t, b.EffectiveAllocated().Equal(decimal.Zero))
	})

	t.Run("rejects malformed budget period and negative allocations", func(t *testing.T) {
		t.Parallel()
		b := newValidBudget()
		b.Period = "2026-13"
		assert.ErrorIs(t, b.Validate(), domain.ErrInvalidBudgetPeriod)

		b2 := newValidBudget()
		b2.AllocatedAmount = decimal.NewFromInt(-1)
		assert.ErrorIs(t, b2.Validate(), domain.ErrInvalidInput)
	})
}
