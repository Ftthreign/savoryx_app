package test

import (
	"context"
	"encoding/json"
	"net/http"
	"testing"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestE2E_Sprint6_DebtAndBudgetFlow(t *testing.T) {
	env := setupTestEnvironment(t)
	token, deviceIDStr := env.RegisterDevice(t, "Sprint 6 E2E Phone", "android", "1.0.0")
	deviceID, err := domain.ParseUUID(deviceIDStr)
	require.NoError(t, err)

	// 1. Create account (1,000,000.00 IDR) and expense category
	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "BCA Main",
		"type":     "BANK",
		"currency": "IDR",
		"balance":  "1000000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resAcc.StatusCode)

	var accResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resAcc.Body).Decode(&accResp))
	accountID := accResp.Data.ID

	resCat, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/categories", map[string]any{
		"name":     "Food & Dining",
		"icon":     "utensils",
		"color":    "#8DB355",
		"is_wants": false,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resCat.StatusCode)

	var catResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resCat.Body).Decode(&catResp))
	catIDStr := catResp.Data.ID
	catID, err := domain.ParseUUID(catIDStr)
	require.NoError(t, err)

	// 2. Create LENT debt (250,000.00 IDR)
	resDebt, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts", map[string]any{
		"person_name":  "Andi Pratama",
		"type":         "LENT",
		"total_amount": "250000.00",
		"notes":        "Team lunch split",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resDebt.StatusCode)

	var debtResp struct {
		Data struct {
			ID              string `json:"id"`
			RemainingAmount string `json:"remaining_amount"`
			IsSettled       bool   `json:"is_settled"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resDebt.Body).Decode(&debtResp))
	debtID := debtResp.Data.ID
	assert.Equal(t, "250000.00", debtResp.Data.RemainingAmount)
	assert.False(t, debtResp.Data.IsSettled)

	// 3. Partial LENT settlement (100,000.00 IDR) -> credits account to 1,100,000.00
	resPartial, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts/"+debtID+"/settle", map[string]any{
		"account_id": accountID,
		"amount":     "100000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resPartial.StatusCode)

	var partialResp struct {
		Data struct {
			SettledAmount           string `json:"settled_amount"`
			SettlementTransactionID string `json:"settlement_transaction_id"`
			Debt                    struct {
				RemainingAmount string `json:"remaining_amount"`
				IsSettled       bool   `json:"is_settled"`
			} `json:"debt"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resPartial.Body).Decode(&partialResp))
	assert.Equal(t, "100000.00", partialResp.Data.SettledAmount)
	assert.NotEmpty(t, partialResp.Data.SettlementTransactionID)
	assert.Equal(t, "150000.00", partialResp.Data.Debt.RemainingAmount)
	assert.False(t, partialResp.Data.Debt.IsSettled)

	// 4. Full remaining LENT settlement (omitting amount) -> credits account to 1,250,000.00
	resFull, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts/"+debtID+"/settle", map[string]any{
		"account_id": accountID,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resFull.StatusCode)

	var fullResp struct {
		Data struct {
			SettledAmount string `json:"settled_amount"`
			Debt          struct {
				RemainingAmount string `json:"remaining_amount"`
				IsSettled       bool   `json:"is_settled"`
			} `json:"debt"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resFull.Body).Decode(&fullResp))
	assert.Equal(t, "150000.00", fullResp.Data.SettledAmount)
	assert.Equal(t, "0.00", fullResp.Data.Debt.RemainingAmount)
	assert.True(t, fullResp.Data.Debt.IsSettled)

	// 5. Attempting to settle an already settled debt must return 409 Conflict
	resReSettle, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts/"+debtID+"/settle", map[string]any{
		"account_id": accountID,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusConflict, resReSettle.StatusCode)

	// Verify updated account balance reflects both settlements (1,000,000 + 250,000 = 1,250,000)
	resGetAcc, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/accounts/"+accountID, nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resGetAcc.StatusCode)
	var accDetail struct {
		Data struct {
			Balance string `json:"balance"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resGetAcc.Body).Decode(&accDetail))
	assert.Equal(t, "1250000.00", accDetail.Data.Balance)

	// Verify settlement transactions appear in ledger
	resTxs, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/transactions?account_id="+accountID, nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resTxs.StatusCode)
	var txsResp struct {
		Data []struct {
			ID     string `json:"id"`
			Amount string `json:"amount"`
			Type   string `json:"type"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resTxs.Body).Decode(&txsResp))
	require.GreaterOrEqual(t, len(txsResp.Data), 2)

	now := time.Now().UTC()
	currStart := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC)
	priorPeriod := currStart.AddDate(0, -1, 0).Format("2006-01")
	targetPeriod := currStart.Format("2006-01")

	// 6. Upsert Prior Month Budget and simulate 800,000.00 spent (leaving 1,200,000.00 surplus)
	resPriorBudget, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/budgets", map[string]any{
		"category_id":      catIDStr,
		"period":           priorPeriod,
		"allocated_amount": "2000000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resPriorBudget.StatusCode)

	_, err = env.BudgetRepo.AddSpentAmount(context.Background(), deviceID, priorPeriod, catID, decimal.NewFromInt(800000))
	require.NoError(t, err)

	// 7. Upsert Target Month Budget and apply capped rollover (cap = 500,000.00)
	resCurrBudget, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/budgets", map[string]any{
		"category_id":      catIDStr,
		"period":           targetPeriod,
		"allocated_amount": "2000000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resCurrBudget.StatusCode)

	resRollover, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/budgets/rollover", map[string]any{
		"prior_period":    priorPeriod,
		"target_period":   targetPeriod,
		"max_surplus_cap": "500000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resRollover.StatusCode)

	var rolloverResp struct {
		Data struct {
			TotalRolloverApplied string `json:"total_rollover_applied"`
			UpdatedBudgets       []struct {
				RolloverAmount     string `json:"rollover_amount"`
				EffectiveAllocated string `json:"effective_allocated"`
			} `json:"updated_budgets"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resRollover.Body).Decode(&rolloverResp))
	assert.Equal(t, "500000.00", rolloverResp.Data.TotalRolloverApplied)
	require.Len(t, rolloverResp.Data.UpdatedBudgets, 1)
	assert.Equal(t, "500000.00", rolloverResp.Data.UpdatedBudgets[0].RolloverAmount)
	assert.Equal(t, "2500000.00", rolloverResp.Data.UpdatedBudgets[0].EffectiveAllocated)

	// 8. Fetch GET /api/v1/budgets?period=<targetPeriod> and verify DailySafeToSpend summary
	resGetBudgets, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/budgets?period="+targetPeriod, nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resGetBudgets.StatusCode)

	var runwayResp struct {
		Data struct {
			Period               string `json:"period"`
			EffectiveBudget      string `json:"effective_budget"`
			RemainingBudget      string `json:"remaining_budget"`
			DailySafeToSpend     string `json:"daily_safe_to_spend"`
			TotalRolloverApplied string `json:"total_rollover_applied"`
			RemainingDays        int    `json:"remaining_days"`
			PaceStatus           string `json:"pace_status"`
			Budgets              []struct {
				CategoryID string `json:"category_id"`
			} `json:"budgets"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resGetBudgets.Body).Decode(&runwayResp))
	assert.Equal(t, targetPeriod, runwayResp.Data.Period)
	assert.Equal(t, "2500000.00", runwayResp.Data.EffectiveBudget)
	assert.Equal(t, "2500000.00", runwayResp.Data.RemainingBudget)
	assert.Equal(t, "500000.00", runwayResp.Data.TotalRolloverApplied)
	assert.Positive(t, runwayResp.Data.RemainingDays)
	dailySafe, err := decimal.NewFromString(runwayResp.Data.DailySafeToSpend)
	require.NoError(t, err)
	assert.True(t, dailySafe.IsPositive())
	assert.Equal(t, string(domain.PaceStatusOnTrack), runwayResp.Data.PaceStatus)
	require.Len(t, runwayResp.Data.Budgets, 1)
	assert.Equal(t, catIDStr, runwayResp.Data.Budgets[0].CategoryID)
}
