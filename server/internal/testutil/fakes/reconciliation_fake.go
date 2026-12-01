package fakes

import (
	"context"
	"sort"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
)

// InMemoryReconciliationRepository provides a thread-safe in-memory implementation of port.ReconciliationRepository.
type InMemoryReconciliationRepository struct {
	mu   sync.RWMutex
	logs map[domain.UUID]*domain.ReconciliationLog
}

func NewInMemoryReconciliationRepository() *InMemoryReconciliationRepository {
	return &InMemoryReconciliationRepository{
		logs: make(map[domain.UUID]*domain.ReconciliationLog),
	}
}

func (r *InMemoryReconciliationRepository) CreateLog(ctx context.Context, log *domain.ReconciliationLog) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	clone := *log
	if clone.CreatedAt.IsZero() {
		clone.CreatedAt = time.Now().UTC()
	}
	r.logs[clone.ID] = &clone
	return nil
}

func (r *InMemoryReconciliationRepository) ListLogsByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.ReconciliationLog, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.ReconciliationLog
	for _, entry := range r.logs {
		if entry.AccountID == accountID {
			clone := *entry
			result = append(result, &clone)
		}
	}

	sort.Slice(result, func(i, j int) bool {
		if result[i].ReconciledAt.Equal(result[j].ReconciledAt) {
			return result[i].ID.String() > result[j].ID.String()
		}
		return result[i].ReconciledAt.After(result[j].ReconciledAt)
	})

	if offset >= len(result) {
		return []*domain.ReconciliationLog{}, nil
	}
	end := offset + limit
	if end > len(result) {
		end = len(result)
	}
	return result[offset:end], nil
}

func (r *InMemoryReconciliationRepository) CountLogsByAccount(ctx context.Context, accountID domain.UUID) (int, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	count := 0
	for _, entry := range r.logs {
		if entry.AccountID == accountID {
			count++
		}
	}
	return count, nil
}

var _ port.ReconciliationRepository = (*InMemoryReconciliationRepository)(nil)
