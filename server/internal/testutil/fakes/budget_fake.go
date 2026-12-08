package fakes

import (
	"context"
	"fmt"
	"sort"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/shopspring/decimal"
)

// InMemoryBudgetRepository provides a thread-safe in-memory fake for port.BudgetRepository.
type InMemoryBudgetRepository struct {
	mu      sync.RWMutex
	budgets map[domain.UUID]*domain.Budget
	// PeriodSpending holds category totals returned by CalculatePeriodSpending in unit tests.
	PeriodSpending map[domain.UUID]decimal.Decimal
}

// NewInMemoryBudgetRepository constructs an empty InMemoryBudgetRepository.
func NewInMemoryBudgetRepository() *InMemoryBudgetRepository {
	return &InMemoryBudgetRepository{
		budgets:        make(map[domain.UUID]*domain.Budget),
		PeriodSpending: make(map[domain.UUID]decimal.Decimal),
	}
}

func (r *InMemoryBudgetRepository) Upsert(_ context.Context, budget *domain.Budget) (*domain.Budget, error) {
	if budget == nil {
		return nil, domain.ErrInvalidInput
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	now := time.Now().UTC()
	for id, existing := range r.budgets {
		if existing.DeletedAt == nil &&
			existing.DeviceID == budget.DeviceID &&
			existing.Period == budget.Period &&
			existing.CategoryID == budget.CategoryID {
			updated := cloneBudget(existing)
			updated.AllocatedAmount = budget.AllocatedAmount
			updated.IsActive = budget.IsActive
			updated.UpdatedAt = now
			r.budgets[id] = updated
			return cloneBudget(updated), nil
		}
	}

	cp := cloneBudget(budget)
	if cp.ID.IsZero() {
		cp.ID = domain.NewUUIDv7()
	}
	if cp.CreatedAt.IsZero() {
		cp.CreatedAt = now
	}
	cp.UpdatedAt = now
	r.budgets[cp.ID] = cp
	return cloneBudget(cp), nil
}

func (r *InMemoryBudgetRepository) GetByPeriodAndCategory(
	_ context.Context,
	deviceID domain.UUID,
	period string,
	categoryID domain.UUID,
) (*domain.Budget, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, b := range r.budgets {
		if b.DeletedAt == nil && b.DeviceID == deviceID && b.Period == period && b.CategoryID == categoryID {
			return cloneBudget(b), nil
		}
	}
	return nil, domain.ErrBudgetNotFound
}

func (r *InMemoryBudgetRepository) ListByPeriod(
	_ context.Context,
	deviceID domain.UUID,
	period string,
) ([]*domain.Budget, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Budget
	for _, b := range r.budgets {
		if b.DeletedAt == nil && b.IsActive && b.DeviceID == deviceID && b.Period == period {
			result = append(result, cloneBudget(b))
		}
	}

	sort.Slice(result, func(i, j int) bool {
		if !result[i].CreatedAt.Equal(result[j].CreatedAt) {
			return result[i].CreatedAt.Before(result[j].CreatedAt)
		}
		return result[i].ID.String() < result[j].ID.String()
	})
	return result, nil
}

func (r *InMemoryBudgetRepository) ListByPeriodForUpdate(
	ctx context.Context,
	deviceID domain.UUID,
	period string,
) ([]*domain.Budget, error) {
	return r.ListByPeriod(ctx, deviceID, period)
}

func (r *InMemoryBudgetRepository) ListActiveDeviceIDsForPeriod(_ context.Context, period string) ([]domain.UUID, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	seen := make(map[domain.UUID]struct{})
	var ids []domain.UUID
	for _, b := range r.budgets {
		if b.DeletedAt == nil && b.IsActive && b.Period == period {
			if _, ok := seen[b.DeviceID]; !ok {
				seen[b.DeviceID] = struct{}{}
				ids = append(ids, b.DeviceID)
			}
		}
	}
	sort.Slice(ids, func(i, j int) bool {
		return ids[i].String() < ids[j].String()
	})
	return ids, nil
}

func (r *InMemoryBudgetRepository) UpdateRollover(
	_ context.Context,
	deviceID, budgetID domain.UUID,
	rolloverAmount decimal.Decimal,
) (*domain.Budget, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	existing, ok := r.budgets[budgetID]
	if !ok || existing.DeletedAt != nil || existing.DeviceID != deviceID {
		return nil, fmt.Errorf("%w: budget %s", domain.ErrBudgetNotFound, budgetID.String())
	}

	updated := cloneBudget(existing)
	updated.RolloverAmount = rolloverAmount
	updated.UpdatedAt = time.Now().UTC()
	r.budgets[budgetID] = updated
	return cloneBudget(updated), nil
}

func (r *InMemoryBudgetRepository) AddSpentAmount(
	_ context.Context,
	deviceID domain.UUID,
	period string,
	categoryID domain.UUID,
	delta decimal.Decimal,
) (*domain.Budget, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	for id, existing := range r.budgets {
		if existing.DeletedAt == nil &&
			existing.DeviceID == deviceID &&
			existing.Period == period &&
			existing.CategoryID == categoryID {
			updated := cloneBudget(existing)
			nextSpent := updated.SpentAmount.Add(delta)
			if nextSpent.IsNegative() {
				nextSpent = decimal.Zero
			}
			updated.SpentAmount = nextSpent
			updated.UpdatedAt = time.Now().UTC()
			r.budgets[id] = updated
			return cloneBudget(updated), nil
		}
	}
	return nil, domain.ErrBudgetNotFound
}

func (r *InMemoryBudgetRepository) CalculatePeriodSpending(
	_ context.Context,
	_, _ time.Time,
) (map[domain.UUID]decimal.Decimal, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	out := make(map[domain.UUID]decimal.Decimal, len(r.PeriodSpending))
	for k, v := range r.PeriodSpending {
		out[k] = v
	}
	return out, nil
}

func cloneBudget(b *domain.Budget) *domain.Budget {
	if b == nil {
		return nil
	}
	cp := *b
	if b.DeletedAt != nil {
		t := *b.DeletedAt
		cp.DeletedAt = &t
	}
	return &cp
}

var _ port.BudgetRepository = (*InMemoryBudgetRepository)(nil)
