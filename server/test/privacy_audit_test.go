package test

import (
	"context"
	"encoding/json"
	"net/http"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestE2E_ZeroFinancialPrivacyInLogs enforces AGENTS.md Section 4.2:
// Zero Financial Detail in Logs. Monetary values, account balances, secrets,
// and private financial identifiers must NEVER be leaked to structured server logs.
func TestE2E_ZeroFinancialPrivacyInLogs(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Privacy Audit Phone", "android", "1.0.0")

	// Create account with distinct secret balance and vault name
	distinctBalance := "87654321.99"
	distinctAccountName := "Secret Hidden Vault"
	accPayload := map[string]string{
		"name":     distinctAccountName,
		"type":     "BANK",
		"currency": "IDR",
		"balance":  distinctBalance,
	}

	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", accPayload)
	require.NoError(t, err)
	assert.Equal(t, http.StatusCreated, resAcc.StatusCode)

	// Fetch account detail
	var createResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	err = json.NewDecoder(resAcc.Body).Decode(&createResp)
	require.NoError(t, err)

	resGet, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/accounts/"+createResp.Data.ID, nil)
	require.NoError(t, err)
	assert.Equal(t, http.StatusOK, resGet.StatusCode)

	// Audit captured logs from logBuffer
	loggedContent := env.LogBuffer.String()

	// ASSERTION 1: Zero monetary amounts leaked in logs
	assert.NotContains(t, loggedContent, distinctBalance, "Log MUST NOT leak monetary balances or values")

	// ASSERTION 2: Zero user financial names leaked in logs
	assert.NotContains(t, loggedContent, distinctAccountName, "Log MUST NOT leak user account names or descriptions")

	// ASSERTION 3: Only standard HTTP access metadata is logged
	assert.Contains(t, loggedContent, "http request completed")
	assert.Contains(t, loggedContent, "request_id")
	assert.Contains(t, loggedContent, "method")
	assert.Contains(t, loggedContent, "status")
	assert.Contains(t, loggedContent, "duration")
}

// TestE2E_FX_ZeroSensitiveDetailInLogs audits the FX worker and API path:
// rate values, currency pair queries, and bearer tokens must never reach logs.
func TestE2E_FX_ZeroSensitiveDetailInLogs(t *testing.T) {
	env := setupFXEnvironment(t)

	const distinctRate = "16234.567891"
	env.Provider.SetRates("USD", map[string]string{"IDR": distinctRate, "EUR": "0.918273"})

	require.NoError(t, env.Worker.SyncRates(context.Background()))

	require.Equal(t, distinctRate, env.latestRate(t, "USD", "IDR"))
	require.Equal(t, http.StatusOK, env.getJSON(t, "/api/v1/rates/latest?base=USD", nil))
	require.Equal(t, http.StatusOK, env.getJSON(t, "/api/v1/currencies", nil))

	loggedContent := env.LogBuffer.String()

	// ASSERTION 1: no exchange rate values leak into logs.
	assert.NotContains(t, loggedContent, distinctRate, "Log MUST NOT leak rate values")
	assert.NotContains(t, loggedContent, "0.918273", "Log MUST NOT leak rate values")

	// ASSERTION 2: bearer token and query strings are never logged.
	assert.NotContains(t, loggedContent, env.Token, "Log MUST NOT leak bearer tokens")
	assert.NotContains(t, loggedContent, "target=IDR", "Log MUST NOT leak query parameters")

	// ASSERTION 3: worker emits only non-sensitive audit metadata.
	assert.Contains(t, loggedContent, "fx rate synchronization completed successfully")
	assert.Contains(t, loggedContent, "rates_count")
	assert.Contains(t, loggedContent, "http request completed")
}

// TestE2E_Sprint5_ZeroFinancialPrivacyInLogs ensures Vaults and Reconciliation
// endpoints never leak vault names, physical balances, or audit notes into server logs.
func TestE2E_Sprint5_ZeroFinancialPrivacyInLogs(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Sprint 5 Privacy Phone", "android", "1.0.0")

	const secretAccBalance = "7654321.00"
	const secretVaultName = "Confidential Tax Vault"
	const secretAllocAmount = "1234567.00"
	const secretPhysicalBal = "7650000.00"
	const secretAuditNote = "Private safe box count"

	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "Audit Account",
		"type":     "BANK",
		"currency": "IDR",
		"balance":  secretAccBalance,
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

	resVault, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts/"+accountID+"/vaults", map[string]string{
		"name": secretVaultName,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resVault.StatusCode)

	var vaultResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resVault.Body).Decode(&vaultResp))

	resAlloc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/vaults/"+vaultResp.Data.ID+"/allocate", map[string]string{
		"amount": secretAllocAmount,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resAlloc.StatusCode)

	resRec, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts/"+accountID+"/reconcile", map[string]string{
		"physical_balance": secretPhysicalBal,
		"notes":            secretAuditNote,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resRec.StatusCode)

	logged := env.LogBuffer.String()
	assert.NotContains(t, logged, secretAccBalance)
	assert.NotContains(t, logged, secretVaultName)
	assert.NotContains(t, logged, secretAllocAmount)
	assert.NotContains(t, logged, secretPhysicalBal)
	assert.NotContains(t, logged, secretAuditNote)
	assert.Contains(t, logged, "http request completed")
}

// TestE2E_Sprint6_ZeroFinancialPrivacyInLogs ensures Debts and Budgets endpoints
// never leak monetary amounts, rollover caps, person names, or notes into server logs.
func TestE2E_Sprint6_ZeroFinancialPrivacyInLogs(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Sprint 6 Privacy Phone", "android", "1.0.0")

	const secretAccBalance = "9123456.00"
	const secretDebtPerson = "SecretPerson9911"
	const secretDebtAmount = "987654.00"
	const secretSettleAmount = "432100.00"
	const secretDebtNote = "ConfidentialLoanMemo88"
	const secretBudgetAlloc = "555444.00"
	const secretRolloverCap = "111222.00"

	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "Privacy Debt Account",
		"type":     "BANK",
		"currency": "IDR",
		"balance":  secretAccBalance,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resAcc.StatusCode)

	var accResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resAcc.Body).Decode(&accResp))

	resCat, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/categories", map[string]any{
		"name":     "Privacy Budget Cat",
		"icon":     "shield",
		"color":    "#FFEA93",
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

	resDebt, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts", map[string]any{
		"person_name":  secretDebtPerson,
		"type":         "LENT",
		"total_amount": secretDebtAmount,
		"notes":        secretDebtNote,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resDebt.StatusCode)

	var debtResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resDebt.Body).Decode(&debtResp))

	resSettle, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/debts/"+debtResp.Data.ID+"/settle", map[string]any{
		"account_id": accResp.Data.ID,
		"amount":     secretSettleAmount,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resSettle.StatusCode)

	resListDebts, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/debts", nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resListDebts.StatusCode)

	resPriorBudget, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/budgets", map[string]any{
		"category_id":      catResp.Data.ID,
		"period":           "2026-03",
		"allocated_amount": secretBudgetAlloc,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resPriorBudget.StatusCode)

	resRollover, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/budgets/rollover", map[string]any{
		"target_period":   "2026-04",
		"prior_period":    "2026-03",
		"max_surplus_cap": secretRolloverCap,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resRollover.StatusCode)

	resGetBudgets, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/budgets?period=2026-04", nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resGetBudgets.StatusCode)

	logged := env.LogBuffer.String()
	assert.NotContains(t, logged, secretAccBalance)
	assert.NotContains(t, logged, secretDebtPerson)
	assert.NotContains(t, logged, secretDebtAmount)
	assert.NotContains(t, logged, secretSettleAmount)
	assert.NotContains(t, logged, secretDebtNote)
	assert.NotContains(t, logged, secretBudgetAlloc)
	assert.NotContains(t, logged, secretRolloverCap)
	assert.Contains(t, logged, "http request completed")
}

// TestE2E_Sprint7_ZeroFinancialPrivacyInLogs ensures Analytics endpoints
// never leak monetary totals, category spending names, or merchant notes into server logs.
func TestE2E_Sprint7_ZeroFinancialPrivacyInLogs(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Sprint 7 Privacy Phone", "android", "1.0.0")

	const secretBalance = "45678912.34"
	const secretCategoryName = "UltraPrivateLuxuryCat"
	const secretExpenseAmount = "987654.32"
	const secretMerchantNote = "SecretMerchantCoffee8899"

	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "Analytics Privacy Bank",
		"type":     "BANK",
		"currency": "IDR",
		"balance":  secretBalance,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resAcc.StatusCode)

	var accResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resAcc.Body).Decode(&accResp))

	resCat, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/categories", map[string]any{
		"name":     secretCategoryName,
		"icon":     "star",
		"color":    "#D90000",
		"is_wants": true,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resCat.StatusCode)

	var catResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resCat.Body).Decode(&catResp))

	resTx, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/transactions", map[string]any{
		"account_id":  accResp.Data.ID,
		"category_id": catResp.Data.ID,
		"type":        "EXPENSE",
		"amount":      secretExpenseAmount,
		"currency":    "IDR",
		"note":        secretMerchantNote,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resTx.StatusCode)

	for _, endpoint := range []string{
		"/api/v1/analytics/breakdown",
		"/api/v1/analytics/trends?months=12",
		"/api/v1/analytics/velocity",
	} {
		res, reqErr := env.DoAuthRequest(token, http.MethodGet, endpoint, nil)
		require.NoError(t, reqErr)
		require.Equal(t, http.StatusOK, res.StatusCode)
	}

	logged := env.LogBuffer.String()
	assert.NotContains(t, logged, secretBalance)
	assert.NotContains(t, logged, secretCategoryName)
	assert.NotContains(t, logged, secretExpenseAmount)
	assert.NotContains(t, logged, secretMerchantNote)
	assert.Contains(t, logged, "http request completed")
}
