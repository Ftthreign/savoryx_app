package domain_test

import (
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/require"
)

func TestReconciliationLog_Validate(t *testing.T) {
	t.Parallel()

	now := time.Now().UTC()
	txID := domain.NewUUIDv7()

	validLog := func() *domain.ReconciliationLog {
		return &domain.ReconciliationLog{
			ID:                      domain.NewUUIDv7(),
			DeviceID:                domain.NewUUIDv7(),
			AccountID:               domain.NewUUIDv7(),
			AdjustmentTransactionID: &txID,
			PreviousBalance:         decimal.NewFromInt(1000000),
			PhysicalBalance:         decimal.NewFromInt(950000),
			Difference:              decimal.NewFromInt(-50000),
			Notes:                   "Cash count deficit",
			ReconciledAt:            now,
			CreatedAt:               now,
		}
	}

	tests := []struct {
		name    string
		mutate  func(*domain.ReconciliationLog)
		wantErr error
	}{
		{
			name:   "valid deficit log passes",
			mutate: func(r *domain.ReconciliationLog) {},
		},
		{
			name: "valid exact match log without adjustment tx passes",
			mutate: func(r *domain.ReconciliationLog) {
				r.AdjustmentTransactionID = nil
				r.PhysicalBalance = decimal.NewFromInt(1000000)
				r.Difference = decimal.Zero
			},
		},
		{
			name:    "negative physical balance fails",
			mutate:  func(r *domain.ReconciliationLog) { r.PhysicalBalance = decimal.NewFromInt(-100) },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "mismatched difference fails",
			mutate:  func(r *domain.ReconciliationLog) { r.Difference = decimal.NewFromInt(100) },
			wantErr: domain.ErrInvalidInput,
		},
		{
			name:    "zero account ID fails",
			mutate:  func(r *domain.ReconciliationLog) { r.AccountID = domain.NilUUID },
			wantErr: domain.ErrInvalidInput,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			r := validLog()
			tc.mutate(r)
			err := r.Validate()
			if tc.wantErr != nil {
				require.ErrorIs(t, err, tc.wantErr)
			} else {
				require.NoError(t, err)
			}
		})
	}
}
