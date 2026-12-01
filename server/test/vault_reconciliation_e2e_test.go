package test

import (
	"encoding/json"
	"net/http"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestE2E_VaultsAndReconciliationFlow(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Sprint 5 E2E Phone", "android", "1.0.0")

	// 1. Create account with 1,000,000.00 IDR
	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "BCA Checking",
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

	// 2. Create vault under account
	resVault, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts/"+accountID+"/vaults", map[string]any{
		"name":          "Emergency Fund",
		"target_amount": "5000000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resVault.StatusCode)

	var vaultResp struct {
		Data struct {
			ID             string `json:"id"`
			CurrentBalance string `json:"current_balance"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resVault.Body).Decode(&vaultResp))
	vaultID := vaultResp.Data.ID
	assert.Equal(t, "0.00", vaultResp.Data.CurrentBalance)

	// 3. Allocate 600,000.00 -> 200 OK
	resAlloc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/vaults/"+vaultID+"/allocate", map[string]string{
		"amount": "600000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resAlloc.StatusCode)

	// 4. Attempt over-allocation 500,000.00 (exceeds Safe-to-Spend 400,000.00) -> 422
	resOver, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/vaults/"+vaultID+"/allocate", map[string]string{
		"amount": "500000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusUnprocessableEntity, resOver.StatusCode)

	// 5. Withdraw 200,000.00 -> vault balance becomes 400,000.00
	resWithdraw, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/vaults/"+vaultID+"/withdraw", map[string]string{
		"amount": "200000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resWithdraw.StatusCode)

	// 6. Reconcile account physical balance to 950,000.00 -> -50,000.00 adjustment
	resReconcile, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts/"+accountID+"/reconcile", map[string]string{
		"physical_balance": "950000.00",
		"notes":            "Monthly audit",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resReconcile.StatusCode)

	var recResp struct {
		Data struct {
			PreviousBalance       string `json:"previous_balance"`
			PhysicalBalance       string `json:"physical_balance"`
			Difference            string `json:"difference"`
			IsOverAllocated       bool   `json:"is_over_allocated"`
			AdjustmentTransaction *struct {
				Type   string `json:"type"`
				Amount string `json:"amount"`
			} `json:"adjustment_transaction"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resReconcile.Body).Decode(&recResp))
	assert.Equal(t, "1000000.00", recResp.Data.PreviousBalance)
	assert.Equal(t, "950000.00", recResp.Data.PhysicalBalance)
	assert.Equal(t, "-50000.00", recResp.Data.Difference)
	assert.False(t, recResp.Data.IsOverAllocated)
	require.NotNil(t, recResp.Data.AdjustmentTransaction)
	assert.Equal(t, "RECONCILIATION_ADJUSTMENT", recResp.Data.AdjustmentTransaction.Type)
	assert.Equal(t, "50000.00", recResp.Data.AdjustmentTransaction.Amount)

	// 7. Verify Safe-to-Spend summary reflects updated physical balance (950k - 400k = 550k)
	resList, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/accounts/"+accountID+"/vaults", nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resList.StatusCode)

	var summaryResp struct {
		Data struct {
			AccountBalance string `json:"account_balance"`
			TotalAllocated string `json:"total_allocated"`
			SafeToSpend    string `json:"safe_to_spend"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resList.Body).Decode(&summaryResp))
	assert.Equal(t, "950000.00", summaryResp.Data.AccountBalance)
	assert.Equal(t, "400000.00", summaryResp.Data.TotalAllocated)
	assert.Equal(t, "550000.00", summaryResp.Data.SafeToSpend)
}
