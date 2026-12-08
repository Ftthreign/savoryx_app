package service_test

import (
	"context"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
	"github.com/ftthreign/savoryx_app/server/internal/testutil/fakes"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestBudgetService_UpsertBudget(t *testing.T) {
	ctx := context.Background()
	repo := fakes.NewInMemoryBudgetRepository()
	svc := service.NewBudgetService(repo)

	deviceID := domain.NewUUIDv7()
	categoryID := domain.NewUUIDv7()

	t.Run("creates valid budget and assigns ID when zero", func(t *testing.T) {
		saved, err := svc.UpsertBudget(ctx, &domain.Budget{
			DeviceID:        deviceID,
			CategoryID:      categoryID,
			Period:          "2026-03",
			AllocatedAmount: decimal.NewFromInt(1500000),
			SpentAmount:     decimal.NewFromInt(200000),
			RolloverAmount:  decimal.NewFromInt(50000),
			IsActive:        true,
		})
		require.NoError(t, err)
		assert.False(t, saved.ID.IsZero())
		assert.Equal(t, "1500000", saved.AllocatedAmount.String())
		assert.Equal(t, "200000", saved.SpentAmount.String())
		assert.Equal(t, "50000", saved.RolloverAmount.String())
	})

	t.Run("updates allocated amount on conflict while preserving spent and rollover", func(t *testing.T) {
		updated, err := svc.UpsertBudget(ctx, &domain.Budget{
			DeviceID:        deviceID,
			CategoryID:      categoryID,
			Period:          "2026-03",
			AllocatedAmount: decimal.NewFromInt(2000000),
			SpentAmount:     decimal.Zero,
			RolloverAmount:  decimal.Zero,
			IsActive:        true,
		})
		require.NoError(t, err)
		assert.Equal(t, "2000000", updated.AllocatedAmount.String())
		assert.Equal(t, "200000", updated.SpentAmount.String())
		assert.Equal(t, "50000", updated.RolloverAmount.String())
	})

	t.Run("rejects nil or invalid budget", func(t *testing.T) {
		_, err := svc.UpsertBudget(ctx, nil)
		assert.ErrorIs(t, err, domain.ErrInvalidInput)

		_, err = svc.UpsertBudget(ctx, &domain.Budget{
			DeviceID:        deviceID,
			CategoryID:      categoryID,
			Period:          "2026/03",
			AllocatedAmount: decimal.NewFromInt(100),
			IsActive:        true,
		})
		assert.ErrorIs(t, err, domain.ErrInvalidBudgetPeriod)
	})
}

func TestBudgetService_ApplyRollover(t *testing.T) {
	ctx := context.Background()

	decPtr := func(v int64) *decimal.Decimal {
		d := decimal.NewFromInt(v)
		return &d
	}
	strPtr := func(s string) *string { return &s }

	tests := []struct {
		name               string
		priorAllocated     decimal.Decimal
		priorRollover      decimal.Decimal
		priorSpent         decimal.Decimal
		targetPreExists    bool
		targetAllocated    decimal.Decimal
		priorPeriodArg     *string
		maxSurplusCap      *decimal.Decimal
		expectedRollover   string
		expectedTargetBase string
	}{
		{
			name:               "surplus carries over to existing target budget",
			priorAllocated:     decimal.NewFromInt(1000),
			priorRollover:      decimal.Zero,
			priorSpent:         decimal.NewFromInt(750),
			targetPreExists:    true,
			targetAllocated:    decimal.NewFromInt(1000),
			expectedRollover:   "250",
			expectedTargetBase: "1000",
		},
		{
			name:               "positive surplus respects maxSurplusCap",
			priorAllocated:     decimal.NewFromInt(1000),
			priorRollover:      decimal.NewFromInt(100),
			priorSpent:         decimal.NewFromInt(600),
			targetPreExists:    true,
			targetAllocated:    decimal.NewFromInt(1000),
			maxSurplusCap:      decPtr(300),
			expectedRollover:   "300",
			expectedTargetBase: "1000",
		},
		{
			name:               "deficit passes through uncapped even when maxSurplusCap is set",
			priorAllocated:     decimal.NewFromInt(1000),
			priorRollover:      decimal.Zero,
			priorSpent:         decimal.NewFromInt(1300),
			targetPreExists:    true,
			targetAllocated:    decimal.NewFromInt(1000),
			maxSurplusCap:      decPtr(200),
			expectedRollover:   "-300",
			expectedTargetBase: "1000",
		},
		{
			name:               "deficit overflow exceeding next month allocation carries full negative variance",
			priorAllocated:     decimal.NewFromInt(1000),
			priorRollover:      decimal.Zero,
			priorSpent:         decimal.NewFromInt(2500),
			targetPreExists:    true,
			targetAllocated:    decimal.NewFromInt(1000),
			expectedRollover:   "-1500",
			expectedTargetBase: "1000",
		},
		{
			name:               "initializes absent target budget inheriting prior base allocation",
			priorAllocated:     decimal.NewFromInt(1200),
			priorRollover:      decimal.Zero,
			priorSpent:         decimal.NewFromInt(950),
			targetPreExists:    false,
			priorPeriodArg:     strPtr("2026-03"),
			expectedRollover:   "250",
			expectedTargetBase: "1200",
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			repo := fakes.NewInMemoryBudgetRepository()
			svc := service.NewBudgetService(repo, &fakes.SerializedTxManager{})

			deviceID := domain.NewUUIDv7()
			categoryID := domain.NewUUIDv7()

			_, err := repo.Upsert(ctx, &domain.Budget{
				ID:              domain.NewUUIDv7(),
				DeviceID:        deviceID,
				CategoryID:      categoryID,
				Period:          "2026-03",
				AllocatedAmount: tc.priorAllocated,
				RolloverAmount:  tc.priorRollover,
				SpentAmount:     tc.priorSpent,
				IsActive:        true,
			})
			require.NoError(t, err)

			if tc.targetPreExists {
				_, err = repo.Upsert(ctx, &domain.Budget{
					ID:              domain.NewUUIDv7(),
					DeviceID:        deviceID,
					CategoryID:      categoryID,
					Period:          "2026-04",
					AllocatedAmount: tc.targetAllocated,
					SpentAmount:     decimal.Zero,
					RolloverAmount:  decimal.Zero,
					IsActive:        true,
				})
				require.NoError(t, err)
			}

			res, err := svc.ApplyRollover(ctx, deviceID, "2026-04", tc.priorPeriodArg, tc.maxSurplusCap)
			require.NoError(t, err)
			assert.Equal(t, "2026-03", res.PriorPeriod)
			assert.Equal(t, "2026-04", res.TargetPeriod)
			require.Len(t, res.UpdatedBudgets, 1)
			assert.Equal(t, tc.expectedRollover, res.UpdatedBudgets[0].RolloverAmount.String())
			assert.Equal(t, tc.expectedTargetBase, res.UpdatedBudgets[0].AllocatedAmount.String())
			assert.Equal(t, tc.expectedRollover, res.TotalRolloverApplied.String())
		})
	}

	t.Run("validation failures", func(t *testing.T) {
		repo := fakes.NewInMemoryBudgetRepository()
		svc := service.NewBudgetService(repo)
		deviceID := domain.NewUUIDv7()

		_, err := svc.ApplyRollover(ctx, domain.UUID{}, "2026-04", nil, nil)
		assert.ErrorIs(t, err, domain.ErrInvalidInput)

		_, err = svc.ApplyRollover(ctx, deviceID, "invalid", nil, nil)
		assert.ErrorIs(t, err, domain.ErrInvalidBudgetPeriod)

		_, err = svc.ApplyRollover(ctx, deviceID, "2026-04", strPtr("2026-04"), nil)
		assert.ErrorIs(t, err, domain.ErrInvalidInput)

		_, err = svc.ApplyRollover(ctx, deviceID, "2026-04", nil, decPtr(-1))
		assert.ErrorIs(t, err, domain.ErrInvalidRolloverCap)
	})
}

func TestBudgetService_GetDailySafeToSpend(t *testing.T) {
	ctx := context.Background()

	tests := []struct {
		name               string
		period             string
		refDate            time.Time
		allocated          decimal.Decimal
		rollover           decimal.Decimal
		spent              decimal.Decimal
		expectedEffective  string
		expectedRemaining  string
		expectedDailySafe  string
		expectedTotalDays  int
		expectedElapsed    int
		expectedRemDays    int
		expectedPaceStatus domain.PaceStatus
		expectedPaceBP     int64
	}{
		{
			name:               "ON_TRACK mid-month with surplus headroom",
			period:             "2026-04",
			refDate:            time.Date(2026, 4, 15, 10, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(3000),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(1200),
			expectedEffective:  "3000",
			expectedRemaining:  "1800",
			expectedDailySafe:  "112.5",
			expectedTotalDays:  30,
			expectedElapsed:    15,
			expectedRemDays:    16,
			expectedPaceStatus: domain.PaceStatusOnTrack,
			expectedPaceBP:     8000,
		},
		{
			name:               "CAUTION approaching expected pace threshold",
			period:             "2026-04",
			refDate:            time.Date(2026, 4, 15, 10, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(3000),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(1400),
			expectedEffective:  "3000",
			expectedRemaining:  "1600",
			expectedDailySafe:  "100",
			expectedTotalDays:  30,
			expectedElapsed:    15,
			expectedRemDays:    16,
			expectedPaceStatus: domain.PaceStatusCaution,
			expectedPaceBP:     9333,
		},
		{
			name:               "OVERSPENDING exceeding linear pace",
			period:             "2026-04",
			refDate:            time.Date(2026, 4, 15, 10, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(3000),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(1650),
			expectedEffective:  "3000",
			expectedRemaining:  "1350",
			expectedDailySafe:  "84.37",
			expectedTotalDays:  30,
			expectedElapsed:    15,
			expectedRemDays:    16,
			expectedPaceStatus: domain.PaceStatusOverspending,
			expectedPaceBP:     11000,
		},
		{
			name:               "OVERSPENDING deficit overflow clamps effective and daily safe to zero",
			period:             "2026-04",
			refDate:            time.Date(2026, 4, 10, 10, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(1000),
			rollover:           decimal.NewFromInt(-1500),
			spent:              decimal.Zero,
			expectedEffective:  "0",
			expectedRemaining:  "-500",
			expectedDailySafe:  "0",
			expectedTotalDays:  30,
			expectedElapsed:    10,
			expectedRemDays:    21,
			expectedPaceStatus: domain.PaceStatusOverspending,
			expectedPaceBP:     10001,
		},
		{
			name:               "leap year February has 29 days",
			period:             "2024-02",
			refDate:            time.Date(2024, 2, 28, 12, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(2900),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(2000),
			expectedEffective:  "2900",
			expectedRemaining:  "900",
			expectedDailySafe:  "450",
			expectedTotalDays:  29,
			expectedElapsed:    28,
			expectedRemDays:    2,
			expectedPaceStatus: domain.PaceStatusOnTrack,
			expectedPaceBP:     7142,
		},
		{
			name:               "non-leap year February has 28 days",
			period:             "2025-02",
			refDate:            time.Date(2025, 2, 28, 12, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(2800),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(2000),
			expectedEffective:  "2800",
			expectedRemaining:  "800",
			expectedDailySafe:  "800",
			expectedTotalDays:  28,
			expectedElapsed:    28,
			expectedRemDays:    1,
			expectedPaceStatus: domain.PaceStatusOnTrack,
			expectedPaceBP:     7142,
		},
		{
			name:               "past period yields zero remaining days and zero daily safe",
			period:             "2026-03",
			refDate:            time.Date(2026, 4, 2, 0, 0, 0, 0, time.UTC),
			allocated:          decimal.NewFromInt(1000),
			rollover:           decimal.Zero,
			spent:              decimal.NewFromInt(400),
			expectedEffective:  "1000",
			expectedRemaining:  "600",
			expectedDailySafe:  "0",
			expectedTotalDays:  31,
			expectedElapsed:    31,
			expectedRemDays:    0,
			expectedPaceStatus: domain.PaceStatusOnTrack,
			expectedPaceBP:     4000,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			repo := fakes.NewInMemoryBudgetRepository()
			svc := service.NewBudgetServiceWithOptions(repo, nil, service.WithBudgetClock(func() time.Time {
				return tc.refDate
			}))

			deviceID := domain.NewUUIDv7()
			categoryID := domain.NewUUIDv7()

			_, err := repo.Upsert(ctx, &domain.Budget{
				ID:              domain.NewUUIDv7(),
				DeviceID:        deviceID,
				CategoryID:      categoryID,
				Period:          tc.period,
				AllocatedAmount: tc.allocated,
				RolloverAmount:  tc.rollover,
				SpentAmount:     tc.spent,
				IsActive:        true,
			})
			require.NoError(t, err)

			runway, err := svc.GetDailySafeToSpend(ctx, deviceID, tc.period, tc.refDate)
			require.NoError(t, err)

			assert.Equal(t, tc.period, runway.Period)
			assert.Equal(t, tc.expectedEffective, runway.EffectiveBudget.String())
			assert.Equal(t, tc.expectedRemaining, runway.RemainingBudget.String())
			assert.Equal(t, tc.expectedDailySafe, runway.DailySafeToSpend.String())
			assert.Equal(t, tc.expectedTotalDays, runway.TotalDays)
			assert.Equal(t, tc.expectedElapsed, runway.ElapsedDays)
			assert.Equal(t, tc.expectedRemDays, runway.RemainingDays)
			assert.Equal(t, tc.expectedPaceStatus, runway.PaceStatus)
			assert.Equal(t, tc.expectedPaceBP, runway.PaceBasisPoints)

			viaList, err := svc.ListBudgetsByPeriod(ctx, deviceID, tc.period)
			require.NoError(t, err)
			assert.Equal(t, runway.DailySafeToSpend.String(), viaList.DailySafeToSpend.String())
		})
	}
}
