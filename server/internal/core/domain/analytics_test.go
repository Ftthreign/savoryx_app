package domain_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
)

func TestValidateAnalyticsDateRange(t *testing.T) {
	t.Parallel()

	base := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)

	tests := []struct {
		name      string
		start     time.Time
		end       time.Time
		expectErr error
	}{
		{
			name:      "valid 30-day window",
			start:     base,
			end:       base.Add(30 * 24 * time.Hour),
			expectErr: nil,
		},
		{
			name:      "valid max 5-year window",
			start:     base,
			end:       base.Add(time.Duration(domain.AnalyticsMaxDateRangeDays) * 24 * time.Hour),
			expectErr: nil,
		},
		{
			name:      "rejects zero start time",
			start:     time.Time{},
			end:       base,
			expectErr: domain.ErrInvalidDateRange,
		},
		{
			name:      "rejects end equal to start",
			start:     base,
			end:       base,
			expectErr: domain.ErrInvalidDateRange,
		},
		{
			name:      "rejects end before start",
			start:     base.Add(24 * time.Hour),
			end:       base,
			expectErr: domain.ErrInvalidDateRange,
		},
		{
			name:      "rejects span exceeding 5 years",
			start:     base,
			end:       base.Add(time.Duration(domain.AnalyticsMaxDateRangeDays+1) * 24 * time.Hour),
			expectErr: domain.ErrInvalidDateRange,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			err := domain.ValidateAnalyticsDateRange(tc.start, tc.end)
			if tc.expectErr != nil {
				assert.ErrorIs(t, err, tc.expectErr)
				return
			}
			assert.NoError(t, err)
		})
	}
}

func TestValidateAnalyticsMonthsWindow(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name      string
		months    int
		expectErr error
	}{
		{"valid 1 month", 1, nil},
		{"valid 12 months", 12, nil},
		{"valid 24 months", 24, nil},
		{"rejects 0 months", 0, domain.ErrInvalidMonthsWindow},
		{"rejects negative months", -3, domain.ErrInvalidMonthsWindow},
		{"rejects >24 months", 25, domain.ErrInvalidMonthsWindow},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			err := domain.ValidateAnalyticsMonthsWindow(tc.months)
			if tc.expectErr != nil {
				assert.ErrorIs(t, err, tc.expectErr)
				return
			}
			assert.NoError(t, err)
		})
	}
}

func TestComputeBasisPoints(t *testing.T) {
	t.Parallel()

	tests := []struct {
		name        string
		numerator   string
		denominator string
		expectedBP  int64
	}{
		{"half equals 5000 bps", "500000.00", "1000000.00", 5000},
		{"fractional repeating precision truncates deterministically", "100.00", "300.00", 3333},
		{"zero denominator returns 0 safely", "250.00", "0", 0},
		{"negative denominator returns 0 safely", "250.00", "-100", 0},
		{"negative numerator yields negative velocity bps", "-1500.00", "10000.00", -1500},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			num := decimal.RequireFromString(tc.numerator)
			den := decimal.RequireFromString(tc.denominator)
			assert.Equal(t, tc.expectedBP, domain.ComputeBasisPoints(num, den))
		})
	}
}
