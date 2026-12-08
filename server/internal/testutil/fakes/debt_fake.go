package fakes

import (
	"context"
	"sort"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/shopspring/decimal"
)

type InMemoryDebtRepository struct {
	mu    sync.RWMutex
	debts map[domain.UUID]*domain.Debt
}

func NewInMemoryDebtRepository() *InMemoryDebtRepository {
	return &InMemoryDebtRepository{
		debts: make(map[domain.UUID]*domain.Debt),
	}
}

func (r *InMemoryDebtRepository) Create(ctx context.Context, debt *domain.Debt) (*domain.Debt, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.debts[debt.ID]; exists {
		return nil, domain.ErrConflict
	}
	clone := *debt
	now := time.Now().UTC()
	if clone.CreatedAt.IsZero() {
		clone.CreatedAt = now
	}
	clone.UpdatedAt = now
	r.debts[debt.ID] = &clone
	ret := clone
	return &ret, nil
}

func (r *InMemoryDebtRepository) GetByID(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	d, exists := r.debts[debtID]
	if !exists || d.DeletedAt != nil || d.DeviceID != deviceID {
		return nil, domain.ErrDebtNotFound
	}
	clone := *d
	return &clone, nil
}

func (r *InMemoryDebtRepository) GetByIDForUpdate(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error) {
	return r.GetByID(ctx, deviceID, debtID)
}

func (r *InMemoryDebtRepository) ListByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool, limit, offset int) ([]*domain.Debt, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Debt
	for _, d := range r.debts {
		if d.DeletedAt != nil || d.DeviceID != deviceID {
			continue
		}
		if typeFilter != nil && d.Type != *typeFilter {
			continue
		}
		if !includeSettled && d.IsSettled {
			continue
		}
		clone := *d
		result = append(result, &clone)
	}

	sort.Slice(result, func(i, j int) bool {
		if result[i].IsSettled != result[j].IsSettled {
			return !result[i].IsSettled
		}
		return result[i].CreatedAt.After(result[j].CreatedAt)
	})

	if offset >= len(result) {
		return []*domain.Debt{}, nil
	}
	end := offset + limit
	if end > len(result) {
		end = len(result)
	}
	return result[offset:end], nil
}

func (r *InMemoryDebtRepository) CountByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool) (int, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	count := 0
	for _, d := range r.debts {
		if d.DeletedAt != nil || d.DeviceID != deviceID {
			continue
		}
		if typeFilter != nil && d.Type != *typeFilter {
			continue
		}
		if !includeSettled && d.IsSettled {
			continue
		}
		count++
	}
	return count, nil
}

func (r *InMemoryDebtRepository) UpdateSettlement(ctx context.Context, deviceID, debtID domain.UUID, remainingAmount decimal.Decimal, isSettled bool) (*domain.Debt, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	d, exists := r.debts[debtID]
	if !exists || d.DeletedAt != nil || d.DeviceID != deviceID {
		return nil, domain.ErrDebtNotFound
	}
	d.RemainingAmount = remainingAmount
	d.IsSettled = isSettled
	d.UpdatedAt = time.Now().UTC()
	clone := *d
	return &clone, nil
}

func (r *InMemoryDebtRepository) SoftDelete(ctx context.Context, deviceID, debtID domain.UUID) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	d, exists := r.debts[debtID]
	if !exists || d.DeletedAt != nil || d.DeviceID != deviceID {
		return domain.ErrDebtNotFound
	}
	now := time.Now().UTC()
	d.DeletedAt = &now
	d.UpdatedAt = now
	return nil
}

func (r *InMemoryDebtRepository) ListUpdatedAfter(ctx context.Context, deviceID domain.UUID, since time.Time) ([]*domain.Debt, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Debt
	for _, d := range r.debts {
		if d.DeviceID == deviceID && d.UpdatedAt.After(since) {
			clone := *d
			result = append(result, &clone)
		}
	}
	return result, nil
}

var _ port.DebtRepository = (*InMemoryDebtRepository)(nil)
