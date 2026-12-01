package dto

import (
	"fmt"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

type CreateVaultRequest struct {
	ID             string  `json:"id,omitempty"`
	Name           string  `json:"name"`
	TargetAmount   *string `json:"target_amount,omitempty"`
	CurrentBalance string  `json:"current_balance,omitempty"`
	TargetDate     *string `json:"target_date,omitempty"`
	Icon           string  `json:"icon,omitempty"`
	ColorHex       string  `json:"color_hex,omitempty"`
	IsLocked       bool    `json:"is_locked,omitempty"`
}

func (r *CreateVaultRequest) Validate(deviceID, accountID domain.UUID) (*domain.Vault, error) {
	name := strings.TrimSpace(r.Name)
	if name == "" || len(name) > 100 {
		return nil, fmt.Errorf("name must be between 1 and 100 characters")
	}

	var vaultID domain.UUID
	if trimmedID := strings.TrimSpace(r.ID); trimmedID != "" {
		parsedID, err := domain.ParseUUID(trimmedID)
		if err != nil {
			return nil, fmt.Errorf("invalid id format: %w", err)
		}
		vaultID = parsedID
	} else {
		vaultID = domain.NewUUIDv7()
	}

	var targetAmount *decimal.Decimal
	if r.TargetAmount != nil && strings.TrimSpace(*r.TargetAmount) != "" {
		parsed, err := decimal.NewFromString(strings.TrimSpace(*r.TargetAmount))
		if err != nil {
			return nil, fmt.Errorf("invalid target_amount format: %w", err)
		}
		if !parsed.GreaterThan(decimal.Zero) {
			return nil, fmt.Errorf("target_amount must be greater than zero")
		}
		targetAmount = &parsed
	}

	currentBalance := decimal.Zero
	if balStr := strings.TrimSpace(r.CurrentBalance); balStr != "" {
		parsed, err := decimal.NewFromString(balStr)
		if err != nil {
			return nil, fmt.Errorf("invalid current_balance format: %w", err)
		}
		if parsed.IsNegative() {
			return nil, fmt.Errorf("current_balance cannot be negative")
		}
		currentBalance = parsed
	}

	var targetDate *time.Time
	if r.TargetDate != nil && strings.TrimSpace(*r.TargetDate) != "" {
		parsed, err := time.Parse("2006-01-02", strings.TrimSpace(*r.TargetDate))
		if err != nil {
			return nil, fmt.Errorf("target_date must be in YYYY-MM-DD format")
		}
		utc := parsed.UTC()
		targetDate = &utc
	}

	colorHex := strings.TrimSpace(r.ColorHex)
	if colorHex != "" && (len(colorHex) != 7 || colorHex[0] != '#') {
		return nil, fmt.Errorf("color_hex must be a 7-character hex string starting with #")
	}

	return &domain.Vault{
		ID:             vaultID,
		DeviceID:       deviceID,
		AccountID:      accountID,
		Name:           name,
		TargetAmount:   targetAmount,
		CurrentBalance: currentBalance,
		TargetDate:     targetDate,
		Icon:           strings.TrimSpace(r.Icon),
		ColorHex:       colorHex,
		IsLocked:       r.IsLocked,
	}, nil
}

type VaultAmountRequest struct {
	Amount string `json:"amount"`
}

func (r *VaultAmountRequest) Validate() (decimal.Decimal, error) {
	trimmed := strings.TrimSpace(r.Amount)
	if trimmed == "" {
		return decimal.Zero, fmt.Errorf("amount is required")
	}
	parsed, err := decimal.NewFromString(trimmed)
	if err != nil {
		return decimal.Zero, fmt.Errorf("invalid amount format: %w", err)
	}
	if !parsed.GreaterThan(decimal.Zero) {
		return decimal.Zero, fmt.Errorf("amount must be greater than zero")
	}
	return parsed, nil
}

type VaultResponse struct {
	ID             string  `json:"id"`
	DeviceID       string  `json:"device_id"`
	AccountID      string  `json:"account_id"`
	Name           string  `json:"name"`
	TargetAmount   *string `json:"target_amount,omitempty"`
	CurrentBalance string  `json:"current_balance"`
	TargetDate     *string `json:"target_date,omitempty"`
	Icon           string  `json:"icon"`
	ColorHex       string  `json:"color_hex"`
	IsLocked       bool    `json:"is_locked"`
	CreatedAt      string  `json:"created_at"`
	UpdatedAt      string  `json:"updated_at"`
}

type AccountVaultSummaryResponse struct {
	AccountBalance  string          `json:"account_balance"`
	TotalAllocated  string          `json:"total_allocated"`
	SafeToSpend     string          `json:"safe_to_spend"`
	IsOverAllocated bool            `json:"is_over_allocated"`
	Vaults          []VaultResponse `json:"vaults"`
}

func ToVaultResponse(v *domain.Vault) VaultResponse {
	var targetAmount *string
	if v.TargetAmount != nil {
		s := v.TargetAmount.StringFixed(2)
		targetAmount = &s
	}
	var targetDate *string
	if v.TargetDate != nil {
		s := v.TargetDate.Format("2006-01-02")
		targetDate = &s
	}

	return VaultResponse{
		ID:             v.ID.String(),
		DeviceID:       v.DeviceID.String(),
		AccountID:      v.AccountID.String(),
		Name:           v.Name,
		TargetAmount:   targetAmount,
		CurrentBalance: v.CurrentBalance.StringFixed(2),
		TargetDate:     targetDate,
		Icon:           v.Icon,
		ColorHex:       v.ColorHex,
		IsLocked:       v.IsLocked,
		CreatedAt:      v.CreatedAt.UTC().Format(time.RFC3339Nano),
		UpdatedAt:      v.UpdatedAt.UTC().Format(time.RFC3339Nano),
	}
}

func ToAccountVaultSummaryResponse(summary *domain.AccountVaultSummary) AccountVaultSummaryResponse {
	vaults := make([]VaultResponse, 0, len(summary.Vaults))
	for _, v := range summary.Vaults {
		vaults = append(vaults, ToVaultResponse(v))
	}

	return AccountVaultSummaryResponse{
		AccountBalance:  summary.AccountBalance.StringFixed(2),
		TotalAllocated:  summary.TotalAllocated.StringFixed(2),
		SafeToSpend:     summary.SafeToSpend.StringFixed(2),
		IsOverAllocated: summary.IsOverAllocated,
		Vaults:          vaults,
	}
}
