package port

import (
	"context"
	"io"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/shopspring/decimal"
)

type HealthService interface {
	CheckHealth(ctx context.Context) (status string, err error)
}

type DeviceRegistrationResult struct {
	Device       *domain.Device
	Token        string
	DeviceSecret string
	ExpiresAt    time.Time
}

type AuthService interface {
	RegisterDevice(ctx context.Context, id domain.UUID, deviceName, platform, appVersion string) (*DeviceRegistrationResult, error)
}

type AccountService interface {
	CreateAccount(ctx context.Context, acc *domain.Account) error
	GetAccount(ctx context.Context, id domain.UUID) (*domain.Account, error)
	ListAccounts(ctx context.Context, limit, offset int) ([]*domain.Account, int, error)
	UpdateAccount(ctx context.Context, id domain.UUID, name string, accType domain.AccountType) (*domain.Account, error)
	UpdateBalance(ctx context.Context, id domain.UUID, newBalance decimal.Decimal) error
	DeleteAccount(ctx context.Context, id domain.UUID) error
}

type CategoryService interface {
	CreateCategory(ctx context.Context, cat *domain.Category) error
	GetCategory(ctx context.Context, id domain.UUID) (*domain.Category, error)
	ListCategories(ctx context.Context, limit, offset int) ([]*domain.Category, int, error)
	UpdateCategory(ctx context.Context, id domain.UUID, name, icon, color string, isWants bool) (*domain.Category, error)
	DeleteCategory(ctx context.Context, id domain.UUID) error
}

type TransactionService interface {
	CreateTransaction(ctx context.Context, tx *domain.Transaction) error
	GetTransaction(ctx context.Context, id domain.UUID) (*domain.Transaction, error)
	ListTransactions(ctx context.Context, accountID *domain.UUID, limit, offset int) ([]*domain.Transaction, int, error)
	DeleteTransaction(ctx context.Context, id domain.UUID) error
}

type SyncPullResult struct {
	Accounts     []*domain.Account     `json:"accounts"`
	Categories   []*domain.Category    `json:"categories"`
	Transactions []*domain.Transaction `json:"transactions"`
	PulledAt     time.Time             `json:"pulled_at"`
	HasMore      bool                  `json:"has_more"`
	NextCursor   *time.Time            `json:"next_cursor,omitempty"`
}

type SyncPushPayload struct {
	DeviceID        domain.UUID           `json:"-"`
	ClientTimestamp time.Time             `json:"-"`
	Accounts        []*domain.Account     `json:"accounts"`
	Categories      []*domain.Category    `json:"categories"`
	Transactions    []*domain.Transaction `json:"transactions"`
}

type SyncPushResult struct {
	AccountsApplied     int       `json:"accounts_applied"`
	CategoriesApplied   int       `json:"categories_applied"`
	TransactionsApplied int       `json:"transactions_applied"`
	SyncedAt            time.Time `json:"synced_at"`
}

type SyncService interface {
	PullChanges(ctx context.Context, lastPulledAt time.Time) (*SyncPullResult, error)
	PushChanges(ctx context.Context, payload *SyncPushPayload) (*SyncPushResult, error)
}

type ExchangeRateService interface {
	GetLatestRate(ctx context.Context, base, target string) (*domain.ExchangeRate, error)
	GetHistoricalRate(ctx context.Context, base, target string, date time.Time) (*domain.ExchangeRate, error)
	ListLatestRates(ctx context.Context, base string) ([]*domain.ExchangeRate, error)
	ListSupportedCurrencies(ctx context.Context) ([]*domain.Currency, error)
}

type VaultService interface {
	CreateVault(ctx context.Context, vault *domain.Vault) (*domain.Vault, error)
	ListVaultsByAccount(ctx context.Context, deviceID, accountID domain.UUID, limit, offset int) (*domain.AccountVaultSummary, int, error)
	AllocateToVault(ctx context.Context, deviceID, vaultID domain.UUID, amount decimal.Decimal) (*domain.Vault, error)
	WithdrawFromVault(ctx context.Context, deviceID, vaultID domain.UUID, amount decimal.Decimal) (*domain.Vault, error)
	DeleteVault(ctx context.Context, deviceID, vaultID domain.UUID) error
}

type ReconciliationService interface {
	ReconcileAccount(ctx context.Context, deviceID, accountID domain.UUID, physicalBalance decimal.Decimal, notes string) (*domain.ReconciliationResult, error)
	ListReconciliationLogs(ctx context.Context, deviceID, accountID domain.UUID, limit, offset int) ([]*domain.ReconciliationLog, int, error)
}

type DebtService interface {
	CreateDebt(ctx context.Context, debt *domain.Debt) (*domain.Debt, error)
	ListDebts(ctx context.Context, deviceID domain.UUID, typeFilter *domain.DebtType, includeSettled bool, limit, offset int) ([]*domain.Debt, int, error)
	SettleDebt(ctx context.Context, deviceID, debtID, accountID domain.UUID, amount *decimal.Decimal) (*domain.DebtSettlementOutcome, error)
	DeleteDebt(ctx context.Context, deviceID, debtID domain.UUID) error
}

type BudgetService interface {
	UpsertBudget(ctx context.Context, budget *domain.Budget) (*domain.Budget, error)
	ListBudgetsByPeriod(ctx context.Context, deviceID domain.UUID, period string) (*domain.DailyRunway, error)
	ApplyRollover(ctx context.Context, deviceID domain.UUID, targetPeriod string, priorPeriod *string, maxSurplusCap *decimal.Decimal) (*domain.RolloverResult, error)
	GetDailySafeToSpend(ctx context.Context, deviceID domain.UUID, period string, referenceDate time.Time) (*domain.DailyRunway, error)
}

type AnalyticsService interface {
	GetCategoryBreakdown(ctx context.Context, deviceID domain.UUID, startInclusive, endExclusive time.Time) (*domain.CategoryBreakdown, error)
	GetMonthlyTrends(ctx context.Context, deviceID domain.UUID, months int, referenceDate time.Time) (*domain.MonthlyTrendSummary, error)
	GetFinancialVelocity(ctx context.Context, deviceID domain.UUID, period string, referenceDate time.Time) (*domain.FinancialVelocity, error)
}

type ExecutiveHealthService interface {
	GetExecutiveHealthCard(ctx context.Context, deviceID domain.UUID, referenceDate time.Time) (*domain.ExecutiveHealthReport, error)
}

type BackupService interface {
	UploadSnapshot(ctx context.Context, input domain.BackupUploadInput) (*domain.BackupSnapshot, error)
	ListSnapshots(ctx context.Context, deviceID domain.UUID) ([]*domain.BackupSnapshot, error)
	DownloadSnapshot(ctx context.Context, deviceID, snapshotID domain.UUID) (*domain.BackupSnapshot, io.ReadCloser, error)
	DeleteSnapshot(ctx context.Context, deviceID, snapshotID domain.UUID) error
}
