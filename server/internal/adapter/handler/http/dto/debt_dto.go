package dto

import (
	"fmt"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

// CreateDebtRequest represents the JSON payload for POST /api/v1/debts.
type CreateDebtRequest struct {
	ID            string  `json:"id,omitempty"`
	AccountID     *string `json:"account_id,omitempty"`
	TransactionID *string `json:"transaction_id,omitempty"`
	PersonName    string  `json:"person_name"`
	Type          string  `json:"type"`
	TotalAmount   string  `json:"total_amount"`
	DueDate       *string `json:"due_date,omitempty"`
	Notes         string  `json:"notes,omitempty"`
}

// Validate parses and validates CreateDebtRequest into a pure domain.Debt entity.
func (r *CreateDebtRequest) Validate(deviceID domain.UUID) (*domain.Debt, error) {
	if deviceID.IsZero() {
		return nil, fmt.Errorf("device_id is required")
	}

	personName := strings.TrimSpace(r.PersonName)
	if personName == "" || len(personName) > 100 {
		return nil, fmt.Errorf("person_name must be between 1 and 100 characters")
	}

	debtType, err := domain.ParseDebtType(r.Type)
	if err != nil {
		return nil, fmt.Errorf("type must be LENT or BORROWED")
	}

	totalStr := strings.TrimSpace(r.TotalAmount)
	if totalStr == "" {
		return nil, fmt.Errorf("total_amount is required")
	}
	totalAmount, err := decimal.NewFromString(totalStr)
	if err != nil {
		return nil, fmt.Errorf("invalid total_amount format: %w", err)
	}
	if !totalAmount.GreaterThan(decimal.Zero) {
		return nil, fmt.Errorf("total_amount must be greater than zero")
	}

	var debtID domain.UUID
	if trimmedID := strings.TrimSpace(r.ID); trimmedID != "" {
		parsed, err := domain.ParseUUID(trimmedID)
		if err != nil || parsed.IsZero() {
			return nil, fmt.Errorf("invalid id format")
		}
		debtID = parsed
	} else {
		debtID = domain.NewUUIDv7()
	}

	accountID, err := parseOptionalUUID(r.AccountID, "account_id")
	if err != nil {
		return nil, err
	}
	transactionID, err := parseOptionalUUID(r.TransactionID, "transaction_id")
	if err != nil {
		return nil, err
	}

	dueDate, err := parseOptionalDate(r.DueDate)
	if err != nil {
		return nil, err
	}

	notes := strings.TrimSpace(r.Notes)
	if len(notes) > 500 {
		return nil, fmt.Errorf("notes must not exceed 500 characters")
	}

	return &domain.Debt{
		ID:              debtID,
		DeviceID:        deviceID,
		AccountID:       accountID,
		TransactionID:   transactionID,
		PersonName:      personName,
		Type:            debtType,
		TotalAmount:     totalAmount,
		RemainingAmount: totalAmount,
		DueDate:         dueDate,
		Notes:           notes,
		IsSettled:       false,
	}, nil
}

// SettleDebtRequest represents the JSON payload for POST /api/v1/debts/{id}/settle.
type SettleDebtRequest struct {
	AccountID string  `json:"account_id"`
	Amount    *string `json:"amount,omitempty"`
}

// Validate parses and validates SettleDebtRequest.
func (r *SettleDebtRequest) Validate() (domain.UUID, *decimal.Decimal, error) {
	accountID, err := domain.ParseUUID(strings.TrimSpace(r.AccountID))
	if err != nil || accountID.IsZero() {
		return domain.NilUUID, nil, fmt.Errorf("account_id must be a valid UUID")
	}

	if r.Amount == nil || strings.TrimSpace(*r.Amount) == "" {
		return accountID, nil, nil
	}

	parsed, err := decimal.NewFromString(strings.TrimSpace(*r.Amount))
	if err != nil {
		return domain.NilUUID, nil, fmt.Errorf("invalid amount format: %w", err)
	}
	if !parsed.GreaterThan(decimal.Zero) {
		return domain.NilUUID, nil, fmt.Errorf("amount must be greater than zero")
	}

	return accountID, &parsed, nil
}

// DebtResponse is the external HTTP representation of a domain.Debt record.
type DebtResponse struct {
	ID              string  `json:"id"`
	DeviceID        string  `json:"device_id"`
	AccountID       *string `json:"account_id,omitempty"`
	TransactionID   *string `json:"transaction_id,omitempty"`
	PersonName      string  `json:"person_name"`
	Type            string  `json:"type"`
	TotalAmount     string  `json:"total_amount"`
	RemainingAmount string  `json:"remaining_amount"`
	DueDate         *string `json:"due_date,omitempty"`
	Notes           string  `json:"notes"`
	IsSettled       bool    `json:"is_settled"`
	CreatedAt       string  `json:"created_at"`
	UpdatedAt       string  `json:"updated_at"`
}

// DebtSettlementResponse is returned after a partial or full debt settlement.
type DebtSettlementResponse struct {
	Debt                    DebtResponse `json:"debt"`
	AccountID               string       `json:"account_id"`
	SettledAmount           string       `json:"settled_amount"`
	SettlementTransactionID string       `json:"settlement_transaction_id"`
}

// ToDebtResponse maps a domain.Debt to DebtResponse.
func ToDebtResponse(d *domain.Debt) DebtResponse {
	var accountID *string
	if d.AccountID != nil && !d.AccountID.IsZero() {
		s := d.AccountID.String()
		accountID = &s
	}

	var txID *string
	if d.TransactionID != nil && !d.TransactionID.IsZero() {
		s := d.TransactionID.String()
		txID = &s
	}

	var dueDate *string
	if d.DueDate != nil {
		s := d.DueDate.UTC().Format("2006-01-02")
		dueDate = &s
	}

	return DebtResponse{
		ID:              d.ID.String(),
		DeviceID:        d.DeviceID.String(),
		AccountID:       accountID,
		TransactionID:   txID,
		PersonName:      d.PersonName,
		Type:            string(d.Type),
		TotalAmount:     d.TotalAmount.StringFixed(2),
		RemainingAmount: d.RemainingAmount.StringFixed(2),
		DueDate:         dueDate,
		Notes:           d.Notes,
		IsSettled:       d.IsSettled,
		CreatedAt:       d.CreatedAt.UTC().Format(time.RFC3339Nano),
		UpdatedAt:       d.UpdatedAt.UTC().Format(time.RFC3339Nano),
	}
}

// ToDebtListResponse maps a slice of domain.Debt into HTTP DTO responses.
func ToDebtListResponse(debts []*domain.Debt) []DebtResponse {
	out := make([]DebtResponse, 0, len(debts))
	for _, d := range debts {
		if d != nil {
			out = append(out, ToDebtResponse(d))
		}
	}
	return out
}

// ToDebtSettlementResponse maps a domain.DebtSettlementOutcome to DebtSettlementResponse.
func ToDebtSettlementResponse(outcome *domain.DebtSettlementOutcome) DebtSettlementResponse {
	return DebtSettlementResponse{
		Debt:                    ToDebtResponse(outcome.Debt),
		AccountID:               outcome.AccountID.String(),
		SettledAmount:           outcome.SettledAmount.StringFixed(2),
		SettlementTransactionID: outcome.SettlementTransactionID.String(),
	}
}

func parseOptionalUUID(raw *string, fieldName string) (*domain.UUID, error) {
	if raw == nil || strings.TrimSpace(*raw) == "" {
		return nil, nil
	}
	parsed, err := domain.ParseUUID(strings.TrimSpace(*raw))
	if err != nil || parsed.IsZero() {
		return nil, fmt.Errorf("%s must be a valid UUID", fieldName)
	}
	return &parsed, nil
}

func parseOptionalDate(raw *string) (*time.Time, error) {
	if raw == nil || strings.TrimSpace(*raw) == "" {
		return nil, nil
	}
	trimmed := strings.TrimSpace(*raw)
	if parsed, err := time.Parse("2006-01-02", trimmed); err == nil {
		utc := parsed.UTC()
		return &utc, nil
	}
	if parsed, err := time.Parse(time.RFC3339, trimmed); err == nil {
		utc := parsed.UTC()
		return &utc, nil
	}
	return nil, fmt.Errorf("due_date must be in YYYY-MM-DD or RFC3339 format")
}
