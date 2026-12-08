package domain

import (
	"fmt"
	"strings"
	"time"

	"github.com/shopspring/decimal"
)

type DebtType string

const (
	DebtTypeLent     DebtType = "LENT"
	DebtTypeBorrowed DebtType = "BORROWED"
)

func (t DebtType) IsValid() bool {
	return t == DebtTypeLent || t == DebtTypeBorrowed
}

func ParseDebtType(raw string) (DebtType, error) {
	normalized := DebtType(strings.ToUpper(strings.TrimSpace(raw)))
	if !normalized.IsValid() {
		return "", fmt.Errorf("%w: invalid debt type %q", ErrInvalidInput, raw)
	}
	return normalized, nil
}

// Debt represents a pure peer debt receivable (LENT) or payable (BORROWED) entity.
type Debt struct {
	ID              UUID            `json:"id"`
	DeviceID        UUID            `json:"device_id"`
	AccountID       *UUID           `json:"account_id,omitempty"`
	TransactionID   *UUID           `json:"transaction_id,omitempty"`
	PersonName      string          `json:"person_name"`
	Type            DebtType        `json:"type"`
	TotalAmount     decimal.Decimal `json:"total_amount"`
	RemainingAmount decimal.Decimal `json:"remaining_amount"`
	DueDate         *time.Time      `json:"due_date,omitempty"`
	Notes           string          `json:"notes"`
	IsSettled       bool            `json:"is_settled"`
	CreatedAt       time.Time       `json:"created_at"`
	UpdatedAt       time.Time       `json:"updated_at"`
	DeletedAt       *time.Time      `json:"deleted_at,omitempty"`
}

func (d *Debt) Validate() error {
	if d == nil {
		return fmt.Errorf("%w: debt entity cannot be nil", ErrInvalidInput)
	}
	if d.ID.IsZero() {
		return fmt.Errorf("%w: debt ID cannot be zero", ErrInvalidInput)
	}
	if d.DeviceID.IsZero() {
		return fmt.Errorf("%w: device ID cannot be zero", ErrInvalidInput)
	}
	name := strings.TrimSpace(d.PersonName)
	if name == "" || len(name) > 100 {
		return fmt.Errorf("%w: person_name must be between 1 and 100 characters", ErrInvalidInput)
	}
	if !d.Type.IsValid() {
		return fmt.Errorf("%w: invalid debt type %q", ErrInvalidInput, d.Type)
	}
	if !d.TotalAmount.GreaterThan(decimal.Zero) {
		return fmt.Errorf("%w: total_amount must be greater than zero", ErrInvalidInput)
	}
	if d.RemainingAmount.IsNegative() || d.RemainingAmount.GreaterThan(d.TotalAmount) {
		return fmt.Errorf("%w: remaining_amount must be between 0 and total_amount", ErrInvalidInput)
	}
	return nil
}

func (d *Debt) CanSettle(amount decimal.Decimal) error {
	if d == nil {
		return fmt.Errorf("%w: debt entity cannot be nil", ErrInvalidInput)
	}
	if d.DeletedAt != nil {
		return ErrDebtNotFound
	}
	if d.IsSettled || !d.RemainingAmount.GreaterThan(decimal.Zero) {
		return ErrDebtAlreadySettled
	}
	if !amount.GreaterThan(decimal.Zero) {
		return fmt.Errorf("%w: settlement amount must be greater than zero", ErrInvalidInput)
	}
	if amount.GreaterThan(d.RemainingAmount) {
		return ErrSettlementExceedsRemaining
	}
	return nil
}

// DebtSettlementOutcome captures the updated debt and ledger settlement transaction ID.
type DebtSettlementOutcome struct {
	Debt                    *Debt           `json:"debt"`
	AccountID               UUID            `json:"account_id"`
	SettledAmount           decimal.Decimal `json:"settled_amount"`
	SettlementTransactionID UUID            `json:"settlement_transaction_id"`
}
