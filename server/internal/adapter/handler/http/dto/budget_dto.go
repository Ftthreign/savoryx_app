package dto

import (
	"fmt"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

// UpsertBudgetRequest represents the JSON payload for POST /api/v1/budgets.
type UpsertBudgetRequest struct {
	ID              string  `json:"id,omitempty"`
	CategoryID      string  `json:"category_id"`
	Period          string  `json:"period"`
	AllocatedAmount string  `json:"allocated_amount"`
	RolloverAmount  *string `json:"rollover_amount,omitempty"`
	IsActive        *bool   `json:"is_active,omitempty"`
}

// Validate parses and validates UpsertBudgetRequest into a domain.Budget entity.
func (r *UpsertBudgetRequest) Validate(deviceID domain.UUID) (*domain.Budget, error) {
	if deviceID.IsZero() {
		return nil, fmt.Errorf("device_id is required")
	}

	categoryID, err := domain.ParseUUID(strings.TrimSpace(r.CategoryID))
	if err != nil || categoryID.IsZero() {
		return nil, fmt.Errorf("category_id must be a valid UUID")
	}

	period := strings.TrimSpace(r.Period)
	if err := domain.ValidateBudgetPeriod(period); err != nil {
		return nil, err
	}

	allocStr := strings.TrimSpace(r.AllocatedAmount)
	if allocStr == "" {
		return nil, fmt.Errorf("allocated_amount is required")
	}
	allocatedAmount, err := decimal.NewFromString(allocStr)
	if err != nil {
		return nil, fmt.Errorf("invalid allocated_amount format: %w", err)
	}
	if allocatedAmount.IsNegative() {
		return nil, fmt.Errorf("allocated_amount cannot be negative")
	}

	rolloverAmount := decimal.Zero
	if r.RolloverAmount != nil && strings.TrimSpace(*r.RolloverAmount) != "" {
		parsed, err := decimal.NewFromString(strings.TrimSpace(*r.RolloverAmount))
		if err != nil {
			return nil, fmt.Errorf("invalid rollover_amount format: %w", err)
		}
		rolloverAmount = parsed
	}

	var budgetID domain.UUID
	if trimmedID := strings.TrimSpace(r.ID); trimmedID != "" {
		parsed, err := domain.ParseUUID(trimmedID)
		if err != nil || parsed.IsZero() {
			return nil, fmt.Errorf("invalid id format")
		}
		budgetID = parsed
	} else {
		budgetID = domain.NewUUIDv7()
	}

	isActive := true
	if r.IsActive != nil {
		isActive = *r.IsActive
	}

	return &domain.Budget{
		ID:              budgetID,
		DeviceID:        deviceID,
		CategoryID:      categoryID,
		Period:          period,
		AllocatedAmount: allocatedAmount,
		SpentAmount:     decimal.Zero,
		RolloverAmount:  rolloverAmount,
		IsActive:        isActive,
	}, nil
}

// ApplyRolloverRequest represents the JSON payload for POST /api/v1/budgets/rollover.
type ApplyRolloverRequest struct {
	TargetPeriod  string  `json:"target_period"`
	PriorPeriod   *string `json:"prior_period,omitempty"`
	MaxSurplusCap *string `json:"max_surplus_cap,omitempty"`
}

// Validate parses and validates ApplyRolloverRequest.
func (r *ApplyRolloverRequest) Validate() (string, *string, *decimal.Decimal, error) {
	targetPeriod := strings.TrimSpace(r.TargetPeriod)
	if err := domain.ValidateBudgetPeriod(targetPeriod); err != nil {
		return "", nil, nil, fmt.Errorf("target_period must match YYYY-MM format")
	}

	var priorPeriod *string
	if r.PriorPeriod != nil && strings.TrimSpace(*r.PriorPeriod) != "" {
		trimmedPrior := strings.TrimSpace(*r.PriorPeriod)
		if err := domain.ValidateBudgetPeriod(trimmedPrior); err != nil {
			return "", nil, nil, fmt.Errorf("prior_period must match YYYY-MM format")
		}
		priorPeriod = &trimmedPrior
	}

	var maxSurplusCap *decimal.Decimal
	if r.MaxSurplusCap != nil && strings.TrimSpace(*r.MaxSurplusCap) != "" {
		parsed, err := decimal.NewFromString(strings.TrimSpace(*r.MaxSurplusCap))
		if err != nil {
			return "", nil, nil, fmt.Errorf("invalid max_surplus_cap format: %w", err)
		}
		if parsed.IsNegative() {
			return "", nil, nil, domain.ErrInvalidRolloverCap
		}
		maxSurplusCap = &parsed
	}

	return targetPeriod, priorPeriod, maxSurplusCap, nil
}

// BudgetResponse represents a category monthly rolling budget in HTTP responses.
type BudgetResponse struct {
	ID                 string `json:"id"`
	DeviceID           string `json:"device_id"`
	CategoryID         string `json:"category_id"`
	Period             string `json:"period"`
	AllocatedAmount    string `json:"allocated_amount"`
	SpentAmount        string `json:"spent_amount"`
	RolloverAmount     string `json:"rollover_amount"`
	EffectiveAllocated string `json:"effective_allocated"`
	RemainingAmount    string `json:"remaining_amount"`
	IsActive           bool   `json:"is_active"`
	CreatedAt          string `json:"created_at"`
	UpdatedAt          string `json:"updated_at"`
}

// DailyRunwayResponse aggregates rolling budgets with Daily Safe-to-Spend metrics.
type DailyRunwayResponse struct {
	Period               string           `json:"period"`
	EffectiveBudget      string           `json:"effective_budget"`
	TotalSpent           string           `json:"total_spent"`
	RemainingBudget      string           `json:"remaining_budget"`
	DailySafeToSpend     string           `json:"daily_safe_to_spend"`
	TotalRolloverApplied string           `json:"total_rollover_applied"`
	RemainingDays        int              `json:"remaining_days"`
	ElapsedDays          int              `json:"elapsed_days"`
	TotalDays            int              `json:"total_days"`
	PaceBasisPoints      int64            `json:"pace_basis_points"`
	PaceStatus           string           `json:"pace_status"`
	Budgets              []BudgetResponse `json:"budgets"`
}

// RolloverResultResponse summarizes rollover variance carried into the target period.
type RolloverResultResponse struct {
	TargetPeriod         string           `json:"target_period"`
	PriorPeriod          string           `json:"prior_period"`
	TotalRolloverApplied string           `json:"total_rollover_applied"`
	UpdatedBudgets       []BudgetResponse `json:"updated_budgets"`
}

// ToBudgetResponse maps a domain.Budget to BudgetResponse.
func ToBudgetResponse(b *domain.Budget) BudgetResponse {
	return BudgetResponse{
		ID:                 b.ID.String(),
		DeviceID:           b.DeviceID.String(),
		CategoryID:         b.CategoryID.String(),
		Period:             b.Period,
		AllocatedAmount:    b.AllocatedAmount.StringFixed(2),
		SpentAmount:        b.SpentAmount.StringFixed(2),
		RolloverAmount:     b.RolloverAmount.StringFixed(2),
		EffectiveAllocated: b.EffectiveAllocated().StringFixed(2),
		RemainingAmount:    b.RemainingAmount().StringFixed(2),
		IsActive:           b.IsActive,
		CreatedAt:          b.CreatedAt.UTC().Format(time.RFC3339Nano),
		UpdatedAt:          b.UpdatedAt.UTC().Format(time.RFC3339Nano),
	}
}

// ToBudgetListResponse maps a slice of domain.Budget to BudgetResponse slice.
func ToBudgetListResponse(budgets []*domain.Budget) []BudgetResponse {
	out := make([]BudgetResponse, 0, len(budgets))
	for _, b := range budgets {
		if b != nil {
			out = append(out, ToBudgetResponse(b))
		}
	}
	return out
}

// ToDailyRunwayResponse maps domain.DailyRunway to DailyRunwayResponse.
func ToDailyRunwayResponse(r *domain.DailyRunway) DailyRunwayResponse {
	return DailyRunwayResponse{
		Period:               r.Period,
		EffectiveBudget:      r.EffectiveBudget.StringFixed(2),
		TotalSpent:           r.TotalSpent.StringFixed(2),
		RemainingBudget:      r.RemainingBudget.StringFixed(2),
		DailySafeToSpend:     r.DailySafeToSpend.StringFixed(2),
		TotalRolloverApplied: r.TotalRolloverApplied.StringFixed(2),
		RemainingDays:        r.RemainingDays,
		ElapsedDays:          r.ElapsedDays,
		TotalDays:            r.TotalDays,
		PaceBasisPoints:      r.PaceBasisPoints,
		PaceStatus:           string(r.PaceStatus),
		Budgets:              ToBudgetListResponse(r.Budgets),
	}
}

// ToRolloverResultResponse maps domain.RolloverResult to RolloverResultResponse.
func ToRolloverResultResponse(res *domain.RolloverResult) RolloverResultResponse {
	return RolloverResultResponse{
		TargetPeriod:         res.TargetPeriod,
		PriorPeriod:          res.PriorPeriod,
		TotalRolloverApplied: res.TotalRolloverApplied.StringFixed(2),
		UpdatedBudgets:       ToBudgetListResponse(res.UpdatedBudgets),
	}
}
