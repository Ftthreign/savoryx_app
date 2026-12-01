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

// InMemoryVaultRepository provides a thread-safe in-memory implementation of port.VaultRepository.
type InMemoryVaultRepository struct {
	mu     sync.RWMutex
	vaults map[domain.UUID]*domain.Vault
}

func NewInMemoryVaultRepository() *InMemoryVaultRepository {
	return &InMemoryVaultRepository{
		vaults: make(map[domain.UUID]*domain.Vault),
	}
}

func (r *InMemoryVaultRepository) Create(ctx context.Context, vault *domain.Vault) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.vaults[vault.ID]; exists {
		return domain.ErrConflict
	}
	clone := *vault
	now := time.Now().UTC()
	if clone.CreatedAt.IsZero() {
		clone.CreatedAt = now
	}
	clone.UpdatedAt = now
	r.vaults[vault.ID] = &clone
	return nil
}

func (r *InMemoryVaultRepository) GetByID(ctx context.Context, id domain.UUID) (*domain.Vault, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	v, exists := r.vaults[id]
	if !exists || v.DeletedAt != nil {
		return nil, domain.ErrVaultNotFound
	}
	clone := *v
	return &clone, nil
}

func (r *InMemoryVaultRepository) GetByIDForUpdate(ctx context.Context, id domain.UUID) (*domain.Vault, error) {
	return r.GetByID(ctx, id)
}

func (r *InMemoryVaultRepository) ListByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.Vault, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	var result []*domain.Vault
	for _, v := range r.vaults {
		if v.AccountID == accountID && v.DeletedAt == nil {
			clone := *v
			result = append(result, &clone)
		}
	}

	sort.Slice(result, func(i, j int) bool {
		if result[i].CreatedAt.Equal(result[j].CreatedAt) {
			return result[i].ID.String() < result[j].ID.String()
		}
		return result[i].CreatedAt.Before(result[j].CreatedAt)
	})

	if offset >= len(result) {
		return []*domain.Vault{}, nil
	}
	end := offset + limit
	if end > len(result) {
		end = len(result)
	}
	return result[offset:end], nil
}

func (r *InMemoryVaultRepository) CountByAccount(ctx context.Context, accountID domain.UUID) (int, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	count := 0
	for _, v := range r.vaults {
		if v.AccountID == accountID && v.DeletedAt == nil {
			count++
		}
	}
	return count, nil
}

func (r *InMemoryVaultRepository) UpdateBalance(ctx context.Context, id domain.UUID, newBalance decimal.Decimal) (*domain.Vault, error) {
	r.mu.Lock()
	defer r.mu.Unlock()

	v, exists := r.vaults[id]
	if !exists || v.DeletedAt != nil {
		return nil, domain.ErrVaultNotFound
	}
	v.CurrentBalance = newBalance
	v.UpdatedAt = time.Now().UTC()
	clone := *v
	return &clone, nil
}

func (r *InMemoryVaultRepository) GetTotalBalanceByAccount(ctx context.Context, accountID domain.UUID) (decimal.Decimal, error) {
	r.mu.RLock()
	defer r.mu.RUnlock()

	total := decimal.Zero
	for _, v := range r.vaults {
		if v.AccountID == accountID && v.DeletedAt == nil {
			total = total.Add(v.CurrentBalance)
		}
	}
	return total, nil
}

func (r *InMemoryVaultRepository) SoftDelete(ctx context.Context, id domain.UUID) error {
	r.mu.Lock()
	defer r.mu.Unlock()

	v, exists := r.vaults[id]
	if !exists || v.DeletedAt != nil {
		return domain.ErrVaultNotFound
	}
	now := time.Now().UTC()
	v.DeletedAt = &now
	v.UpdatedAt = now
	return nil
}

// SerializedTxManager serializes RunInTx calls using a mutex to simulate PostgreSQL row-locking in unit tests.
type SerializedTxManager struct {
	mu sync.Mutex
}

func (m *SerializedTxManager) RunInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	return fn(ctx)
}

var _ port.VaultRepository = (*InMemoryVaultRepository)(nil)
var _ port.TxManager = (*SerializedTxManager)(nil)
