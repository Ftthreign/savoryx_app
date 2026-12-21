package domain

import (
	"fmt"
	"strings"
	"time"

	"github.com/shopspring/decimal"
)

type Vault struct {
	ID             UUID             `json:"id"`
	DeviceID       UUID             `json:"device_id"`
	AccountID      UUID             `json:"account_id"`
	Name           string           `json:"name"`
	TargetAmount   *decimal.Decimal `json:"target_amount,omitempty"`
	CurrentBalance decimal.Decimal  `json:"current_balance"`
	TargetDate     *time.Time       `json:"target_date,omitempty"`
	Icon           string           `json:"icon"`
	ColorHex       string           `json:"color_hex"`
	IsLocked       bool             `json:"is_locked"`
	CreatedAt      time.Time        `json:"created_at"`
	UpdatedAt      time.Time        `json:"updated_at"`
	DeletedAt      *time.Time       `json:"deleted_at,omitempty"`
}

func (v *Vault) Validate() error {
	if v == nil {
		return fmt.Errorf("%w: vault entity cannot be nil", ErrInvalidInput)
	}
	if v.ID.IsZero() {
		return fmt.Errorf("%w: vault ID cannot be zero", ErrInvalidInput)
	}
	if v.DeviceID.IsZero() {
		return fmt.Errorf("%w: device ID cannot be zero", ErrInvalidInput)
	}
	if v.AccountID.IsZero() {
		return fmt.Errorf("%w: account ID cannot be zero", ErrInvalidInput)
	}

	name := strings.TrimSpace(v.Name)
	if name == "" || len(name) > 100 {
		return fmt.Errorf("%w: vault name must be between 1 and 100 characters", ErrInvalidInput)
	}

	if v.TargetAmount != nil && !v.TargetAmount.GreaterThan(decimal.Zero) {
		return fmt.Errorf("%w: target amount must be greater than zero", ErrInvalidInput)
	}
	if v.CurrentBalance.IsNegative() {
		return fmt.Errorf("%w: vault current balance cannot be negative", ErrInvalidInput)
	}

	colorHex := strings.TrimSpace(v.ColorHex)
	if colorHex != "" && (len(colorHex) != 7 || colorHex[0] != '#') {
		return fmt.Errorf("%w: color_hex must be a 7-character hex string starting with #", ErrInvalidInput)
	}

	return nil
}

func (v *Vault) CanWithdraw(amount decimal.Decimal) error {
	if v == nil {
		return fmt.Errorf("%w: vault entity cannot be nil", ErrInvalidInput)
	}
	if !amount.GreaterThan(decimal.Zero) {
		return fmt.Errorf("%w: withdrawal amount must be greater than zero", ErrInvalidInput)
	}
	if v.IsLocked {
		return ErrVaultLocked
	}
	if amount.GreaterThan(v.CurrentBalance) {
		return ErrInsufficientVaultBalance
	}
	return nil
}

type AccountVaultSummary struct {
	AccountBalance  decimal.Decimal `json:"account_balance"`
	TotalAllocated  decimal.Decimal `json:"total_allocated"`
	SafeToSpend     decimal.Decimal `json:"safe_to_spend"`
	IsOverAllocated bool            `json:"is_over_allocated"`
	Vaults          []*Vault        `json:"vaults"`
}
