package port

import (
	"context"
	"io"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

type DatabasePinger interface {
	Ping(ctx context.Context) error
}

type AccountRepository interface {
	Create(ctx context.Context, acc *domain.Account) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.Account, error)
	GetByIDForUpdate(ctx context.Context, id domain.UUID) (*domain.Account, error)
	List(ctx context.Context, limit, offset int) ([]*domain.Account, error)
	Count(ctx context.Context) (int, error)
	Update(ctx context.Context, acc *domain.Account) error
	UpdateBalance(ctx context.Context, id domain.UUID, balance decimal.Decimal) error
	Delete(ctx context.Context, id domain.UUID) error
	ListUpdatedAfter(ctx context.Context, since time.Time) ([]*domain.Account, error)
	UpsertSync(ctx context.Context, acc *domain.Account) error
	UpsertSyncApplied(ctx context.Context, acc *domain.Account) (bool, error)
}

type CategoryRepository interface {
	Create(ctx context.Context, cat *domain.Category) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.Category, error)
	List(ctx context.Context, limit, offset int) ([]*domain.Category, error)
	Count(ctx context.Context) (int, error)
	Update(ctx context.Context, cat *domain.Category) error
	Delete(ctx context.Context, id domain.UUID) error
	ListUpdatedAfter(ctx context.Context, since time.Time) ([]*domain.Category, error)
	UpsertSync(ctx context.Context, cat *domain.Category) error
}

type TransactionRepository interface {
	Create(ctx context.Context, tx *domain.Transaction) error
	Upsert(ctx context.Context, tx *domain.Transaction) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.Transaction, error)
	GetByIDIncludingDeleted(ctx context.Context, id domain.UUID) (*domain.Transaction, error)
	List(ctx context.Context, limit, offset int) ([]*domain.Transaction, error)
	ListByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.Transaction, error)
	Count(ctx context.Context) (int, error)
	CountByAccount(ctx context.Context, accountID domain.UUID) (int, error)
	ListUpdatedAfter(ctx context.Context, since time.Time) ([]*domain.Transaction, error)
	Delete(ctx context.Context, id domain.UUID) error
}

type SyncLogRepository interface {
	Record(ctx context.Context, log *domain.SyncLog) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.SyncLog, error)
	ListByDevice(ctx context.Context, deviceID domain.UUID, limit, offset int) ([]*domain.SyncLog, error)
	CountByDevice(ctx context.Context, deviceID domain.UUID) (int, error)
}

type PreferenceRepository interface {
	Get(ctx context.Context, id domain.UUID) (*domain.UserPreference, error)
	Upsert(ctx context.Context, pref *domain.UserPreference) error
}

type DeviceRepository interface {
	Register(ctx context.Context, dev *domain.Device) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.Device, error)
	UpdateLastActive(ctx context.Context, id domain.UUID) error
	Revoke(ctx context.Context, id domain.UUID) error
}

type DeviceClaims struct {
	DeviceID  domain.UUID
	IssuedAt  time.Time
	ExpiresAt time.Time
}

type TokenManager interface {
	GenerateDeviceToken(deviceID domain.UUID, ttl time.Duration) (string, error)
	VerifyDeviceToken(tokenString string) (*DeviceClaims, error)
	GenerateDeviceSecret() (string, error)
	HashDeviceSecret(secret string) string
	VerifyDeviceSecret(secret, expectedHash string) bool
}

type TxManager interface {
	RunInTx(ctx context.Context, fn func(ctx context.Context) error) error
}

type ExchangeRateRepository interface {
	UpsertRate(ctx context.Context, rate *domain.ExchangeRate) error
	GetLatestRate(ctx context.Context, base, target string) (*domain.ExchangeRate, error)
	GetHistoricalRate(ctx context.Context, base, target string, date time.Time) (*domain.ExchangeRate, error)
	ListLatestRates(ctx context.Context, base string) ([]*domain.ExchangeRate, error)
	ListSupportedCurrencies(ctx context.Context) ([]*domain.Currency, error)
	GetCurrency(ctx context.Context, code string) (*domain.Currency, error)
}

type FXProvider interface {
	FetchLatestRates(ctx context.Context, base string) ([]*domain.ExchangeRate, error)
	FetchHistoricalRates(ctx context.Context, base string, date time.Time) ([]*domain.ExchangeRate, error)
}

type FXCache interface {
	GetRate(ctx context.Context, base, target string) (*domain.ExchangeRate, bool)
	SetRate(ctx context.Context, rate *domain.ExchangeRate, ttl time.Duration)
	GetLatestRates(ctx context.Context, base string) ([]*domain.ExchangeRate, bool)
	SetLatestRates(ctx context.Context, base string, rates []*domain.ExchangeRate, ttl time.Duration)
	Invalidate(ctx context.Context, base string)
	InvalidateAll(ctx context.Context)
}

type VaultRepository interface {
	Create(ctx context.Context, vault *domain.Vault) error
	GetByID(ctx context.Context, id domain.UUID) (*domain.Vault, error)
	GetByIDForUpdate(ctx context.Context, id domain.UUID) (*domain.Vault, error)
	ListByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.Vault, error)
	CountByAccount(ctx context.Context, accountID domain.UUID) (int, error)
	UpdateBalance(ctx context.Context, id domain.UUID, newBalance decimal.Decimal) (*domain.Vault, error)
	GetTotalBalanceByAccount(ctx context.Context, accountID domain.UUID) (decimal.Decimal, error)
	SoftDelete(ctx context.Context, id domain.UUID) error
}

type ReconciliationRepository interface {
	CreateLog(ctx context.Context, log *domain.ReconciliationLog) error
	ListLogsByAccount(ctx context.Context, accountID domain.UUID, limit, offset int) ([]*domain.ReconciliationLog, error)
	CountLogsByAccount(ctx context.Context, accountID domain.UUID) (int, error)
}

type DebtRepository interface {
	Create(ctx context.Context, debt *domain.Debt) (*domain.Debt, error)
	GetByID(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error)
	GetByIDForUpdate(ctx context.Context, deviceID, debtID domain.UUID) (*domain.Debt, error)
	ListByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool, limit, offset int) ([]*domain.Debt, error)
	CountByDevice(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool) (int, error)
	UpdateSettlement(ctx context.Context, deviceID, debtID domain.UUID, remainingAmount decimal.Decimal, isSettled bool) (*domain.Debt, error)
	SoftDelete(ctx context.Context, deviceID, debtID domain.UUID) error
	ListUpdatedAfter(ctx context.Context, deviceID domain.UUID, since time.Time) ([]*domain.Debt, error)
}

type BudgetRepository interface {
	Upsert(ctx context.Context, budget *domain.Budget) (*domain.Budget, error)
	GetByPeriodAndCategory(ctx context.Context, deviceID domain.UUID, period string, categoryID domain.UUID) (*domain.Budget, error)
	ListByPeriod(ctx context.Context, deviceID domain.UUID, period string) ([]*domain.Budget, error)
	ListByPeriodForUpdate(ctx context.Context, deviceID domain.UUID, period string) ([]*domain.Budget, error)
	ListActiveDeviceIDsForPeriod(ctx context.Context, period string) ([]domain.UUID, error)
	UpdateRollover(ctx context.Context, deviceID, budgetID domain.UUID, rolloverAmount decimal.Decimal) (*domain.Budget, error)
	AddSpentAmount(ctx context.Context, deviceID domain.UUID, period string, categoryID domain.UUID, delta decimal.Decimal) (*domain.Budget, error)
	CalculatePeriodSpending(ctx context.Context, startInclusive, endExclusive time.Time) (map[domain.UUID]decimal.Decimal, error)
}

type AnalyticsRepository interface {
	GetCategorySpendingBreakdown(ctx context.Context, startInclusive, endExclusive time.Time) ([]*domain.CategorySpendingRow, error)
	GetMonthlyTrendAnalytics(ctx context.Context, startInclusive, endExclusive time.Time) ([]*domain.MonthlyTrendRow, error)
	GetPeriodCashflowTotals(ctx context.Context, startInclusive, endExclusive time.Time) (*domain.PeriodCashflowTotals, error)
	GetTotalActiveAccountBalance(ctx context.Context) (decimal.Decimal, error)
}

type AnalyticsCacheInvalidator interface {
	InvalidateDevice(ctx context.Context, deviceID domain.UUID) error
	InvalidateAll(ctx context.Context) error
}

type AnalyticsCache interface {
	AnalyticsCacheInvalidator
	GetBreakdown(ctx context.Context, deviceID domain.UUID, cacheKey string) (*domain.CategoryBreakdown, bool)
	SetBreakdown(ctx context.Context, deviceID domain.UUID, cacheKey string, data *domain.CategoryBreakdown)
	GetTrends(ctx context.Context, deviceID domain.UUID, cacheKey string) (*domain.MonthlyTrendSummary, bool)
	SetTrends(ctx context.Context, deviceID domain.UUID, cacheKey string, data *domain.MonthlyTrendSummary)
	GetVelocity(ctx context.Context, deviceID domain.UUID, cacheKey string) (*domain.FinancialVelocity, bool)
	SetVelocity(ctx context.Context, deviceID domain.UUID, cacheKey string, data *domain.FinancialVelocity)
}

type BackupRepository interface {
	LockDeviceForBackup(ctx context.Context, deviceID domain.UUID) error
	CreateSnapshot(ctx context.Context, snapshot *domain.BackupSnapshot) (*domain.BackupSnapshot, error)
	ListSnapshotsByDevice(ctx context.Context, deviceID domain.UUID) ([]*domain.BackupSnapshot, error)
	GetOldestSnapshotsByDevice(ctx context.Context, deviceID domain.UUID) ([]*domain.BackupSnapshot, error)
	GetSnapshotByID(ctx context.Context, deviceID, snapshotID domain.UUID) (*domain.BackupSnapshot, error)
	DeleteSnapshotByID(ctx context.Context, deviceID, snapshotID domain.UUID) error
}

type BlobStoragePort interface {
	SaveStream(ctx context.Context, deviceID, snapshotID domain.UUID, r io.Reader) (*domain.StoredBlobResult, error)
	Open(ctx context.Context, deviceID, snapshotID domain.UUID) (io.ReadCloser, error)
	Delete(ctx context.Context, deviceID, snapshotID domain.UUID) error
	Exists(ctx context.Context, deviceID, snapshotID domain.UUID) (bool, error)
}
