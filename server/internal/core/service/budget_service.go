package service

import (
	"context"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

const (
	// basisPointsScale represents 100.00% in integer basis points (10,000 bps).
	basisPointsScale int64 = 10000
	// paceOnTrackThresholdBP is 85.00% of linear expected pace.
	paceOnTrackThresholdBP int64 = 8500
)

// BudgetServiceOption configures optional behavior on BudgetService.
type BudgetServiceOption func(*budgetService)

// WithBudgetClock overrides the clock used by ListBudgetsByPeriod (primarily for tests).
func WithBudgetClock(fn func() time.Time) BudgetServiceOption {
	return func(s *budgetService) {
		if fn != nil {
			s.nowFunc = fn
		}
	}
}

type budgetService struct {
	budgetRepo port.BudgetRepository
	txManager  port.TxManager
	nowFunc    func() time.Time
}

// NewBudgetService constructs a BudgetService backed by port.BudgetRepository and optional port.TxManager.
func NewBudgetService(
	budgetRepo port.BudgetRepository,
	txManager ...port.TxManager,
) port.BudgetService {
	var txMgr port.TxManager
	if len(txManager) > 0 {
		txMgr = txManager[0]
	}
	return NewBudgetServiceWithOptions(budgetRepo, txMgr)
}

// NewBudgetServiceWithOptions constructs a BudgetService with optional configuration hooks.
func NewBudgetServiceWithOptions(
	budgetRepo port.BudgetRepository,
	txManager port.TxManager,
	opts ...BudgetServiceOption,
) port.BudgetService {
	svc := &budgetService{
		budgetRepo: budgetRepo,
		txManager:  txManager,
		nowFunc:    func() time.Time { return time.Now().UTC() },
	}
	for _, opt := range opts {
		if opt != nil {
			opt(svc)
		}
	}
	return svc
}

func svcBudgetErr() oops.OopsErrorBuilder {
	return oops.In("budget_service")
}

func (s *budgetService) runInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

func (s *budgetService) UpsertBudget(ctx context.Context, budget *domain.Budget) (*domain.Budget, error) {
	if budget == nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_NIL").
			Wrap(domain.ErrInvalidInput)
	}
	toSave := *budget
	if toSave.ID.IsZero() {
		toSave.ID = domain.NewUUIDv7()
	}
	if err := toSave.Validate(); err != nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_INVALID").
			Wrap(err)
	}

	saved, err := s.budgetRepo.Upsert(ctx, &toSave)
	if err != nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_UPSERT_FAILED").
			Wrapf(err, "failed to upsert budget")
	}
	return saved, nil
}

func (s *budgetService) ListBudgetsByPeriod(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
) (*domain.DailyRunway, error) {
	return s.GetDailySafeToSpend(ctx, deviceID, period, s.nowFunc().UTC())
}

func (s *budgetService) ApplyRollover(
	ctx context.Context,
	deviceID domain.UUID,
	targetPeriod string,
	priorPeriod *string,
	maxSurplusCap *decimal.Decimal,
) (*domain.RolloverResult, error) {
	if deviceID.IsZero() {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_INVALID_DEVICE").
			Wrap(domain.ErrInvalidInput)
	}
	targetStart, err := parseBudgetPeriodUTC(targetPeriod)
	if err != nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_INVALID_TARGET_PERIOD").
			Wrap(err)
	}

	resolvedPrior := targetStart.AddDate(0, -1, 0).Format("2006-01")
	if priorPeriod != nil && *priorPeriod != "" {
		if _, err := parseBudgetPeriodUTC(*priorPeriod); err != nil {
			return nil, svcBudgetErr().
				Code("ERR_BUDGET_INVALID_PRIOR_PERIOD").
				Wrap(err)
		}
		if *priorPeriod == targetPeriod {
			return nil, svcBudgetErr().
				Code("ERR_BUDGET_SAME_PERIOD").
				Wrap(domain.ErrInvalidInput)
		}
		resolvedPrior = *priorPeriod
	}

	if maxSurplusCap != nil && maxSurplusCap.IsNegative() {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_NEGATIVE_CAP").
			Wrap(domain.ErrInvalidRolloverCap)
	}

	var result *domain.RolloverResult
	err = s.runInTx(ctx, func(txCtx context.Context) error {
		priorBudgets, listErr := s.budgetRepo.ListByPeriodForUpdate(txCtx, deviceID, resolvedPrior)
		if listErr != nil {
			return svcBudgetErr().
				Code("ERR_BUDGET_LIST_PRIOR_FAILED").
				Wrapf(listErr, "failed to load prior period budgets")
		}

		targetBudgets, listErr := s.budgetRepo.ListByPeriodForUpdate(txCtx, deviceID, targetPeriod)
		if listErr != nil {
			return svcBudgetErr().
				Code("ERR_BUDGET_LIST_TARGET_FAILED").
				Wrapf(listErr, "failed to load target period budgets")
		}

		targetByCategory := make(map[domain.UUID]*domain.Budget, len(targetBudgets))
		for _, tb := range targetBudgets {
			targetByCategory[tb.CategoryID] = tb
		}

		updatedBudgets := make([]*domain.Budget, 0, len(priorBudgets))
		totalRollover := decimal.Zero

		for _, prior := range priorBudgets {
			rollover := ComputeRolloverAmount(prior, maxSurplusCap)
			totalRollover = totalRollover.Add(rollover)

			if existingTarget, exists := targetByCategory[prior.CategoryID]; exists {
				updated, updErr := s.budgetRepo.UpdateRollover(txCtx, deviceID, existingTarget.ID, rollover)
				if updErr != nil {
					return svcBudgetErr().
						Code("ERR_BUDGET_UPDATE_ROLLOVER_FAILED").
						Wrapf(updErr, "failed to update rollover on existing budget")
				}
				updatedBudgets = append(updatedBudgets, updated)
				continue
			}

			// Initialize target-period budget inheriting the base monthly allocation when absent.
			initialized, upsertErr := s.budgetRepo.Upsert(txCtx, &domain.Budget{
				ID:              domain.NewUUIDv7(),
				DeviceID:        deviceID,
				CategoryID:      prior.CategoryID,
				Period:          targetPeriod,
				AllocatedAmount: prior.AllocatedAmount,
				SpentAmount:     decimal.Zero,
				RolloverAmount:  rollover,
				IsActive:        true,
			})
			if upsertErr != nil {
				return svcBudgetErr().
					Code("ERR_BUDGET_INIT_TARGET_FAILED").
					Wrapf(upsertErr, "failed to initialize target period budget")
			}
			updatedBudgets = append(updatedBudgets, initialized)
		}

		result = &domain.RolloverResult{
			TargetPeriod:         targetPeriod,
			PriorPeriod:          resolvedPrior,
			UpdatedBudgets:       updatedBudgets,
			TotalRolloverApplied: totalRollover,
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	return result, nil
}

func (s *budgetService) GetDailySafeToSpend(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
	referenceDate time.Time,
) (*domain.DailyRunway, error) {
	if deviceID.IsZero() {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_INVALID_DEVICE").
			Wrap(domain.ErrInvalidInput)
	}
	periodStart, err := parseBudgetPeriodUTC(period)
	if err != nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_INVALID_PERIOD").
			Wrap(err)
	}

	budgets, err := s.budgetRepo.ListByPeriod(ctx, deviceID, period)
	if err != nil {
		return nil, svcBudgetErr().
			Code("ERR_BUDGET_LIST_FAILED").
			Wrapf(err, "failed to list budgets for runway")
	}

	runway := ComputeDailyRunway(period, periodStart, budgets, referenceDate)
	return runway, nil
}

// ComputeRolloverAmount calculates pure fixed-point variance carried from a prior budget.
// Positive surpluses may be capped by maxSurplusCap; deficits carry forward in full.
func ComputeRolloverAmount(prior *domain.Budget, maxSurplusCap *decimal.Decimal) decimal.Decimal {
	if prior == nil {
		return decimal.Zero
	}
	variance := prior.RemainingAmount()
	if variance.IsPositive() && maxSurplusCap != nil && variance.GreaterThan(*maxSurplusCap) {
		return *maxSurplusCap
	}
	return variance
}

// ComputeDailyRunway calculates daily safe-to-spend and pace metrics using deterministic decimal arithmetic.
func ComputeDailyRunway(
	period string,
	periodStart time.Time,
	budgets []*domain.Budget,
	referenceDate time.Time,
) *domain.DailyRunway {
	nextMonthStart := periodStart.AddDate(0, 1, 0)
	totalDays := nextMonthStart.Add(-24 * time.Hour).Day()

	effectiveBudget := decimal.Zero
	rawTotalEffective := decimal.Zero
	totalSpent := decimal.Zero
	totalRollover := decimal.Zero

	for _, b := range budgets {
		if b == nil || !b.IsActive {
			continue
		}
		rawTotalEffective = rawTotalEffective.Add(b.AllocatedAmount).Add(b.RolloverAmount)
		effectiveBudget = effectiveBudget.Add(b.EffectiveAllocated())
		totalSpent = totalSpent.Add(b.SpentAmount)
		totalRollover = totalRollover.Add(b.RolloverAmount)
	}

	remainingBudget := rawTotalEffective.Sub(totalSpent)

	refUTC := referenceDate.UTC()
	refDay := time.Date(refUTC.Year(), refUTC.Month(), refUTC.Day(), 0, 0, 0, 0, time.UTC)

	var elapsedDays, remainingDays int
	switch {
	case refDay.Before(periodStart):
		elapsedDays = 0
		remainingDays = totalDays
	case !refDay.Before(nextMonthStart):
		elapsedDays = totalDays
		remainingDays = 0
	default:
		elapsedDays = refDay.Day()
		remainingDays = totalDays - elapsedDays + 1
	}

	dailySafe := decimal.Zero
	if remainingDays > 0 && remainingBudget.IsPositive() {
		dailySafe = remainingBudget.Div(decimal.NewFromInt(int64(remainingDays))).Truncate(2)
	}

	paceBP, paceStatus := computePace(effectiveBudget, totalSpent, remainingBudget, elapsedDays, totalDays)

	return &domain.DailyRunway{
		Period:               period,
		EffectiveBudget:      effectiveBudget,
		TotalSpent:           totalSpent,
		RemainingBudget:      remainingBudget,
		DailySafeToSpend:     dailySafe,
		TotalRolloverApplied: totalRollover,
		RemainingDays:        remainingDays,
		ElapsedDays:          elapsedDays,
		TotalDays:            totalDays,
		PaceBasisPoints:      paceBP,
		PaceStatus:           paceStatus,
		Budgets:              budgets,
	}
}

func computePace(
	effectiveBudget, totalSpent, remainingBudget decimal.Decimal,
	elapsedDays, totalDays int,
) (int64, domain.PaceStatus) {
	var paceBP int64
	if effectiveBudget.IsPositive() && elapsedDays > 0 && totalDays > 0 {
		numerator := totalSpent.
			Mul(decimal.NewFromInt(int64(totalDays))).
			Mul(decimal.NewFromInt(basisPointsScale))
		denominator := effectiveBudget.Mul(decimal.NewFromInt(int64(elapsedDays)))
		paceBP = numerator.Div(denominator).IntPart()
	} else if remainingBudget.IsNegative() || totalSpent.IsPositive() {
		paceBP = basisPointsScale + 1
	}

	if remainingBudget.IsNegative() || paceBP > basisPointsScale {
		if paceBP == 0 && remainingBudget.IsNegative() {
			paceBP = basisPointsScale + 1
		}
		return paceBP, domain.PaceStatusOverspending
	}
	if paceBP <= paceOnTrackThresholdBP {
		return paceBP, domain.PaceStatusOnTrack
	}
	return paceBP, domain.PaceStatusCaution
}

func parseBudgetPeriodUTC(period string) (time.Time, error) {
	if err := domain.ValidateBudgetPeriod(period); err != nil {
		return time.Time{}, err
	}
	t, err := time.Parse("2006-01", period)
	if err != nil {
		return time.Time{}, domain.ErrInvalidBudgetPeriod
	}
	return t.UTC(), nil
}
