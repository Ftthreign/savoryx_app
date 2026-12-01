package dto

import (
	"fmt"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

type ReconcileAccountRequest struct {
	PhysicalBalance string `json:"physical_balance"`
	Notes           string `json:"notes,omitempty"`
}

func (r *ReconcileAccountRequest) Validate() (decimal.Decimal, string, error) {
	trimmed := strings.TrimSpace(r.PhysicalBalance)
	if trimmed == "" {
		return decimal.Zero, "", fmt.Errorf("physical_balance is required")
	}
	parsed, err := decimal.NewFromString(trimmed)
	if err != nil {
		return decimal.Zero, "", fmt.Errorf("invalid physical_balance format: %w", err)
	}
	if parsed.IsNegative() {
		return decimal.Zero, "", fmt.Errorf("physical_balance cannot be negative")
	}

	notes := strings.TrimSpace(r.Notes)
	if len(notes) > 500 {
		return decimal.Zero, "", fmt.Errorf("notes exceeds 500 characters")
	}

	return parsed, notes, nil
}

type ReconciliationLogResponse struct {
	ID                      string  `json:"id"`
	DeviceID                string  `json:"device_id"`
	AccountID               string  `json:"account_id"`
	AdjustmentTransactionID *string `json:"adjustment_transaction_id,omitempty"`
	PreviousBalance         string  `json:"previous_balance"`
	PhysicalBalance         string  `json:"physical_balance"`
	Difference              string  `json:"difference"`
	Notes                   string  `json:"notes"`
	ReconciledAt            string  `json:"reconciled_at"`
	CreatedAt               string  `json:"created_at"`
}

type ReconcileAccountResponse struct {
	Account               AccountResponse           `json:"account"`
	PreviousBalance       string                    `json:"previous_balance"`
	PhysicalBalance       string                    `json:"physical_balance"`
	Difference            string                    `json:"difference"`
	IsOverAllocated       bool                      `json:"is_over_allocated"`
	AdjustmentTransaction *TransactionResponse      `json:"adjustment_transaction,omitempty"`
	Log                   ReconciliationLogResponse `json:"log"`
}

func ToReconciliationLogResponse(log *domain.ReconciliationLog) ReconciliationLogResponse {
	var adjTxID *string
	if log.AdjustmentTransactionID != nil && !log.AdjustmentTransactionID.IsZero() {
		s := log.AdjustmentTransactionID.String()
		adjTxID = &s
	}

	return ReconciliationLogResponse{
		ID:                      log.ID.String(),
		DeviceID:                log.DeviceID.String(),
		AccountID:               log.AccountID.String(),
		AdjustmentTransactionID: adjTxID,
		PreviousBalance:         log.PreviousBalance.StringFixed(2),
		PhysicalBalance:         log.PhysicalBalance.StringFixed(2),
		Difference:              log.Difference.StringFixed(2),
		Notes:                   log.Notes,
		ReconciledAt:            log.ReconciledAt.UTC().Format(time.RFC3339Nano),
		CreatedAt:               log.CreatedAt.UTC().Format(time.RFC3339Nano),
	}
}

func ToReconciliationLogResponseList(logs []*domain.ReconciliationLog) []ReconciliationLogResponse {
	res := make([]ReconciliationLogResponse, 0, len(logs))
	for _, l := range logs {
		res = append(res, ToReconciliationLogResponse(l))
	}
	return res
}

func ToReconcileAccountResponse(res *domain.ReconciliationResult) ReconcileAccountResponse {
	var adjTx *TransactionResponse
	if res.AdjustmentTransaction != nil {
		mapped := ToTransactionResponse(res.AdjustmentTransaction)
		adjTx = &mapped
	}

	return ReconcileAccountResponse{
		Account:               ToAccountResponse(res.Account),
		PreviousBalance:       res.PreviousBalance.StringFixed(2),
		PhysicalBalance:       res.PhysicalBalance.StringFixed(2),
		Difference:            res.Difference.StringFixed(2),
		IsOverAllocated:       res.IsOverAllocated,
		AdjustmentTransaction: adjTx,
		Log:                   ToReconciliationLogResponse(res.Log),
	}
}
