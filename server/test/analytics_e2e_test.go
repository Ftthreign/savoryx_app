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

func TestE2E_Sprint7_Analytics1000TransactionsFlow(t *testing.T) {
	env := setupTestEnvironment(t)
	token, _ := env.RegisterDevice(t, "Sprint 7 E2E Phone", "android", "1.0.0")

	// 1. Create primary account and Needs / Wants categories
	resAcc, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/accounts", map[string]string{
		"name":     "BCA Analytics",
		"type":     "BANK",
		"currency": "IDR",
		"balance":  "50000000.00",
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resAcc.StatusCode)

	var accResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resAcc.Body).Decode(&accResp))
	accID, err := domain.ParseUUID(accResp.Data.ID)
	require.NoError(t, err)

	resNeedsCat, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/categories", map[string]any{
		"name":     "Needs Groceries",
		"icon":     "cart",
		"color":    "#8DB355",
		"is_wants": false,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resNeedsCat.StatusCode)

	var needsCatResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resNeedsCat.Body).Decode(&needsCatResp))
	needsCatID, err := domain.ParseUUID(needsCatResp.Data.ID)
	require.NoError(t, err)

	resWantsCat, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/categories", map[string]any{
		"name":     "Wants Dining",
		"icon":     "utensils",
		"color":    "#D90000",
		"is_wants": true,
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resWantsCat.StatusCode)

	var wantsCatResp struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resWantsCat.Body).Decode(&wantsCatResp))
	wantsCatID, err := domain.ParseUUID(wantsCatResp.Data.ID)
	require.NoError(t, err)

	// 2. Seed 1,000 fractional decimal transactions spanning 12 UTC months up to current month.
	// Pattern across every 4 transactions (250 groups):
	//   i%4 == 0 -> INCOME  1000.50 (250 * 1000.50 = 250125.00)
	//   i%4 == 1 -> EXPENSE Needs 200.25 (250 * 200.25 = 50062.50)
	//   i%4 == 2 -> EXPENSE Wants 200.25 (250 * 200.25 = 50062.50)
	//   i%4 == 3 -> EXPENSE Needs 100.00 (250 * 100.00 = 25000.00)
	// Total 12-month Expense = 125125.00 (Needs = 75062.50 = 60.00%, Wants = 50062.50 = 40.00% -> approx 6000/4000 bps)
	now := time.Now().UTC()
	currMonthStart := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC)
	rangeStart := currMonthStart.AddDate(0, -11, 0)
	rangeEndInclusive := currMonthStart.AddDate(0, 1, 0).Add(-24 * time.Hour)

	expectedTotalIncome := decimal.Zero
	expectedTotalExpense := decimal.Zero
	expectedNeedsTotal := decimal.Zero
	expectedWantsTotal := decimal.Zero

	for i := 0; i < 1000; i++ {
		monthOffset := i % 12
		txDate := rangeStart.AddDate(0, monthOffset, 0).Add(time.Duration(i) * time.Minute)
		var (
			txType domain.TransactionType
			catPtr *domain.UUID
			amt    decimal.Decimal
		)
		switch i % 4 {
		case 0:
			txType = domain.TransactionTypeIncome
			amt = decimal.RequireFromString("1000.50")
			expectedTotalIncome = expectedTotalIncome.Add(amt)
		case 1:
			txType = domain.TransactionTypeExpense
			c := needsCatID
			catPtr = &c
			amt = decimal.RequireFromString("200.25")
			expectedTotalExpense = expectedTotalExpense.Add(amt)
			expectedNeedsTotal = expectedNeedsTotal.Add(amt)
		case 2:
			txType = domain.TransactionTypeExpense
			c := wantsCatID
			catPtr = &c
			amt = decimal.RequireFromString("200.25")
			expectedTotalExpense = expectedTotalExpense.Add(amt)
			expectedWantsTotal = expectedWantsTotal.Add(amt)
		case 3:
			txType = domain.TransactionTypeExpense
			c := needsCatID
			catPtr = &c
			amt = decimal.RequireFromString("100.00")
			expectedTotalExpense = expectedTotalExpense.Add(amt)
			expectedNeedsTotal = expectedNeedsTotal.Add(amt)
		}

		require.NoError(t, env.TxRepo.Create(context.Background(), &domain.Transaction{
			ID:                 domain.NewUUIDv7(),
			AccountID:          accID,
			CategoryID:         catPtr,
			Type:               txType,
			Amount:             amt,
			Currency:           "IDR",
			ExchangeRateToBase: decimal.NewFromInt(1),
			BaseAmount:         amt,
			TransactionDate:    txDate,
		}))
	}

	breakdownPath := "/api/v1/analytics/breakdown?start_date=" +
		rangeStart.Format("2006-01-02") +
		"&end_date=" +
		rangeEndInclusive.Format("2006-01-02")

	// 3. Measure breakdown accuracy & latency (< 25ms)
	startCall := time.Now()
	resBreakdown, err := env.DoAuthRequest(token, http.MethodGet, breakdownPath, nil)
	elapsedUncached := time.Since(startCall)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resBreakdown.StatusCode)
	assert.Less(t, elapsedUncached, 25*time.Millisecond, "1000-tx breakdown exceeded 25ms SLA")

	var bdResp struct {
		Data struct {
			TotalExpense      string `json:"total_expense"`
			NeedsTotal        string `json:"needs_total"`
			WantsTotal        string `json:"wants_total"`
			NeedsPercentageBP int64  `json:"needs_percentage_basis_points"`
			WantsPercentageBP int64  `json:"wants_percentage_basis_points"`
			Items             []struct {
				CategoryName string `json:"category_name"`
				TotalAmount  string `json:"total_amount"`
			} `json:"items"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resBreakdown.Body).Decode(&bdResp))
	assert.Equal(t, expectedTotalExpense.StringFixed(2), bdResp.Data.TotalExpense)
	assert.Equal(t, expectedNeedsTotal.StringFixed(2), bdResp.Data.NeedsTotal)
	assert.Equal(t, expectedWantsTotal.StringFixed(2), bdResp.Data.WantsTotal)
	assert.Greater(t, bdResp.Data.NeedsPercentageBP, bdResp.Data.WantsPercentageBP)
	require.Len(t, bdResp.Data.Items, 2)

	// 4. Verify 12-month trend decimal accuracy & cached response latency
	resTrends, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/analytics/trends?months=12", nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resTrends.StatusCode)

	var trResp struct {
		Data struct {
			Months       int    `json:"months"`
			TotalIncome  string `json:"total_income"`
			TotalExpense string `json:"total_expense"`
			NetChange    string `json:"net_change"`
			Points       []struct {
				Period string `json:"period"`
			} `json:"points"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resTrends.Body).Decode(&trResp))
	assert.Equal(t, 12, trResp.Data.Months)
	assert.Equal(t, expectedTotalIncome.StringFixed(2), trResp.Data.TotalIncome)
	assert.Equal(t, expectedTotalExpense.StringFixed(2), trResp.Data.TotalExpense)
	assert.Equal(t, expectedTotalIncome.Sub(expectedTotalExpense).StringFixed(2), trResp.Data.NetChange)
	require.Len(t, trResp.Data.Points, 12)

	// Cached second call latency check
	startCached := time.Now()
	resTrendsCached, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/analytics/trends?months=12", nil)
	elapsedCached := time.Since(startCached)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resTrendsCached.StatusCode)
	assert.Less(t, elapsedCached, 10*time.Millisecond)

	// 5. Verify velocity metrics
	resVel, err := env.DoAuthRequest(token, http.MethodGet, "/api/v1/analytics/velocity", nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resVel.StatusCode)

	// 6. Create a new expense via POST /api/v1/transactions -> automatically invalidates cache
	const addedExpense = "125.75"
	resNewTx, err := env.DoAuthRequest(token, http.MethodPost, "/api/v1/transactions", map[string]any{
		"account_id":       accResp.Data.ID,
		"category_id":      wantsCatResp.Data.ID,
		"type":             "EXPENSE",
		"amount":           addedExpense,
		"currency":         "IDR",
		"transaction_date": now.Format(time.RFC3339),
	})
	require.NoError(t, err)
	require.Equal(t, http.StatusCreated, resNewTx.StatusCode)

	resBreakdownAfter, err := env.DoAuthRequest(token, http.MethodGet, breakdownPath, nil)
	require.NoError(t, err)
	require.Equal(t, http.StatusOK, resBreakdownAfter.StatusCode)

	var bdAfter struct {
		Data struct {
			TotalExpense string `json:"total_expense"`
		} `json:"data"`
	}
	require.NoError(t, json.NewDecoder(resBreakdownAfter.Body).Decode(&bdAfter))
	expectedUpdated := expectedTotalExpense.Add(decimal.RequireFromString(addedExpense))
	assert.Equal(t, expectedUpdated.StringFixed(2), bdAfter.Data.TotalExpense)

	// 7. Rate limiting guard (30 req/min per device) on a fresh registered device
	rateToken, _ := env.RegisterDevice(t, "Sprint 7 Rate Guard Phone", "android", "1.0.0")
	for i := 0; i < 30; i++ {
		res, reqErr := env.DoAuthRequest(rateToken, http.MethodGet, "/api/v1/analytics/velocity", nil)
		require.NoError(t, reqErr)
		require.Equal(t, http.StatusOK, res.StatusCode)
	}
	resLimited, err := env.DoAuthRequest(rateToken, http.MethodGet, "/api/v1/analytics/velocity", nil)
	require.NoError(t, err)
	assert.Equal(t, http.StatusTooManyRequests, resLimited.StatusCode)
	assert.NotEmpty(t, resLimited.Header.Get("Retry-After"))
}
