package domain

import (
	"fmt"
	"regexp"
	"time"

	"github.com/shopspring/decimal"
)

type PaceStatus string

const (
	PaceStatusOnTrack      PaceStatus = "ON_TRACK"
	PaceStatusCaution      PaceStatus = "CAUTION"
	PaceStatusOverspending PaceStatus = "OVERSPENDING"
)

var budgetPeriodRegex = regexp.MustCompile(`^\d{4}-(0[1-9]|1[0-2])$`)

// ValidateBudgetPeriod validates YYYY-MM formatting for monthly budgets.
func ValidateBudgetPeriod(period string) error {
	if !budgetPeriodRegex.MatchString(period) {
		return fmt.Errorf("%w: got %q", ErrInvalidBudgetPeriod, period)
	}
	return nil
}

// Budget represents a category monthly rolling budget allocation and tracked spend.
type Budget struct {
	ID              UUID            `json:"id"`
	DeviceID        UUID            `json:"device_id"`
	CategoryID      UUID            `json:"category_id"`
	Period          string          `json:"period"`
	AllocatedAmount decimal.Decimal `json:"allocated_amount"`
	SpentAmount     decimal.Decimal `json:"spent_amount"`
	RolloverAmount  decimal.Decimal `json:"rollover_amount"`
	IsActive        bool            `json:"is_active"`
	CreatedAt       time.Time       `json:"created_at"`
	UpdatedAt       time.Time       `json:"updated_at"`
	DeletedAt       *time.Time      `json:"deleted_at,omitempty"`
}

func (b *Budget) Validate() error {
	if b == nil {
		return fmt.Errorf("%w: budget entity cannot be nil", ErrInvalidInput)
	}
	if b.ID.IsZero() {
		return fmt.Errorf("%w: budget ID cannot be zero", ErrInvalidInput)
	}
	if b.DeviceID.IsZero() {
		return fmt.Errorf("%w: device ID cannot be zero", ErrInvalidInput)
	}
	if b.CategoryID.IsZero() {
		return fmt.Errorf("%w: category ID cannot be zero", ErrInvalidInput)
	}
	if err := ValidateBudgetPeriod(b.Period); err != nil {
		return err
	}
	if b.AllocatedAmount.IsNegative() {
		return fmt.Errorf("%w: allocated_amount cannot be negative", ErrInvalidInput)
	}
	if b.SpentAmount.IsNegative() {
		return fmt.Errorf("%w: spent_amount cannot be negative", ErrInvalidInput)
	}
	return nil
}

// EffectiveAllocated computes max(0, AllocatedAmount + RolloverAmount).
func (b *Budget) EffectiveAllocated() decimal.Decimal {
	if b == nil {
		return decimal.Zero
	}
	sum := b.AllocatedAmount.Add(b.RolloverAmount)
	if sum.IsNegative() {
		return decimal.Zero
	}
	return sum
}

// RemainingAmount computes EffectiveAllocated - SpentAmount.
func (b *Budget) RemainingAmount() decimal.Decimal {
	if b == nil {
		return decimal.Zero
	}
	return b.EffectiveAllocated().Sub(b.SpentAmount)
}

// RolloverResult summarizes variance carry-forward applied across a target period.
type RolloverResult struct {
	TargetPeriod         string          `json:"target_period"`
	PriorPeriod          string          `json:"prior_period"`
	UpdatedBudgets       []*Budget       `json:"updated_budgets"`
	TotalRolloverApplied decimal.Decimal `json:"total_rollover_applied"`
}

// DailyRunway holds aggregated rolling budget metrics and daily safe-to-spend pace.
type DailyRunway struct {
	Period               string          `json:"period"`
	EffectiveBudget      decimal.Decimal `json:"effective_budget"`
	TotalSpent           decimal.Decimal `json:"total_spent"`
	RemainingBudget      decimal.Decimal `json:"remaining_budget"`
	DailySafeToSpend     decimal.Decimal `json:"daily_safe_to_spend"`
	TotalRolloverApplied decimal.Decimal `json:"total_rollover_applied"`
	RemainingDays        int             `json:"remaining_days"`
	ElapsedDays          int             `json:"elapsed_days"`
	TotalDays            int             `json:"total_days"`
	PaceBasisPoints      int64           `json:"pace_basis_points"`
	PaceStatus           PaceStatus      `json:"pace_status"`
	Budgets              []*Budget       `json:"budgets"`
}
