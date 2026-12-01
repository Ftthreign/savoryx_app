package domain

import (
	"fmt"
	"time"

	"github.com/shopspring/decimal"
)

type ReconciliationLog struct {
	ID                      UUID            `json:"id"`
	DeviceID                UUID            `json:"device_id"`
	AccountID               UUID            `json:"account_id"`
	AdjustmentTransactionID *UUID           `json:"adjustment_transaction_id,omitempty"`
	PreviousBalance         decimal.Decimal `json:"previous_balance"`
	PhysicalBalance         decimal.Decimal `json:"physical_balance"`
	Difference              decimal.Decimal `json:"difference"`
	Notes                   string          `json:"notes"`
	ReconciledAt            time.Time       `json:"reconciled_at"`
	CreatedAt               time.Time       `json:"created_at"`
}

func (r *ReconciliationLog) Validate() error {
	if r == nil {
		return fmt.Errorf("%w: reconciliation log cannot be nil", ErrInvalidInput)
	}
	if r.ID.IsZero() {
		return fmt.Errorf("%w: reconciliation log ID cannot be zero", ErrInvalidInput)
	}
	if r.DeviceID.IsZero() {
		return fmt.Errorf("%w: device ID cannot be zero", ErrInvalidInput)
	}
	if r.AccountID.IsZero() {
		return fmt.Errorf("%w: account ID cannot be zero", ErrInvalidInput)
	}
	if r.PhysicalBalance.IsNegative() {
		return fmt.Errorf("%w: physical balance cannot be negative", ErrInvalidInput)
	}
	if r.ReconciledAt.IsZero() {
		return fmt.Errorf("%w: reconciled_at cannot be zero", ErrInvalidInput)
	}
	expectedDiff := r.PhysicalBalance.Sub(r.PreviousBalance)
	if !r.Difference.Equal(expectedDiff) {
		return fmt.Errorf("%w: difference must equal physical_balance minus previous_balance", ErrInvalidInput)
	}
	return nil
}

type ReconciliationResult struct {
	Account               *Account           `json:"account"`
	PreviousBalance       decimal.Decimal    `json:"previous_balance"`
	PhysicalBalance       decimal.Decimal    `json:"physical_balance"`
	Difference            decimal.Decimal    `json:"difference"`
	IsOverAllocated       bool               `json:"is_over_allocated"`
	AdjustmentTransaction *Transaction       `json:"adjustment_transaction,omitempty"`
	Log                   *ReconciliationLog `json:"log"`
}
