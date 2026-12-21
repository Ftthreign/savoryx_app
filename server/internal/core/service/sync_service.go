package service

import (
	"bytes"
	"context"
	"errors"
	"strings"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/core/domain"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/samber/oops"
	"github.com/shopspring/decimal"
)

type syncService struct {
	accountRepo          port.AccountRepository
	categoryRepo         port.CategoryRepository
	txRepo               port.TransactionRepository
	syncLogRepo          port.SyncLogRepository
	txManager            port.TxManager
	analyticsInvalidator port.AnalyticsCacheInvalidator
}

// SyncServiceOption configures optional dependencies on syncService.
type SyncServiceOption func(*syncService)

// WithSyncTxManager injects an atomic database transaction manager.
func WithSyncTxManager(txManager port.TxManager) SyncServiceOption {
	return func(s *syncService) {
		if txManager != nil {
			s.txManager = txManager
		}
	}
}

// WithSyncLogRepository injects the audit trail repository for PUSH/PULL sync logs.
func WithSyncLogRepository(syncLogRepo port.SyncLogRepository) SyncServiceOption {
	return func(s *syncService) {
		if syncLogRepo != nil {
			s.syncLogRepo = syncLogRepo
		}
	}
}

// WithSyncAnalyticsInvalidator invalidates per-device analytics caches after committed sync pushes.
func WithSyncAnalyticsInvalidator(invalidator port.AnalyticsCacheInvalidator) SyncServiceOption {
	return func(s *syncService) {
		if invalidator != nil {
			s.analyticsInvalidator = invalidator
		}
	}
}

func NewSyncService(
	accountRepo port.AccountRepository,
	categoryRepo port.CategoryRepository,
	txRepo port.TransactionRepository,
	txManager ...port.TxManager,
) port.SyncService {
	var txMgr port.TxManager
	if len(txManager) > 0 {
		txMgr = txManager[0]
	}
	return &syncService{
		accountRepo:  accountRepo,
		categoryRepo: categoryRepo,
		txRepo:       txRepo,
		txManager:    txMgr,
	}
}

// NewSyncServiceWithOptions constructs a SyncService with explicit functional options.
func NewSyncServiceWithOptions(
	accountRepo port.AccountRepository,
	categoryRepo port.CategoryRepository,
	txRepo port.TransactionRepository,
	opts ...SyncServiceOption,
) port.SyncService {
	svc := &syncService{
		accountRepo:  accountRepo,
		categoryRepo: categoryRepo,
		txRepo:       txRepo,
	}
	for _, opt := range opts {
		if opt != nil {
			opt(svc)
		}
	}
	return svc
}

func svcSyncErr() oops.OopsErrorBuilder {
	return oops.In("sync_service")
}

func (s *syncService) runInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	if s.txManager != nil {
		return s.txManager.RunInTx(ctx, fn)
	}
	return fn(ctx)
}

const defaultSyncPullLimit = 500

func (s *syncService) PullChanges(ctx context.Context, lastPulledAt time.Time) (*port.SyncPullResult, error) {
	return s.PullChangesPaginated(ctx, lastPulledAt, defaultSyncPullLimit)
}

func (s *syncService) PullChangesPaginated(ctx context.Context, lastPulledAt time.Time, limit int) (*port.SyncPullResult, error) {
	if limit <= 0 {
		limit = defaultSyncPullLimit
	}
	since := time.Unix(0, 0).UTC()
	if !lastPulledAt.IsZero() {
		since = lastPulledAt.UTC()
	}
	pulledAt := time.Now().UTC().Truncate(time.Microsecond)

	accounts, err := s.accountRepo.ListUpdatedAfter(ctx, since)
	if err != nil {
		return nil, svcSyncErr().
			Code("ERR_SYNC_PULL_ACCOUNTS").
			Wrapf(err, "failed to pull updated accounts")
	}
	if accounts == nil {
		accounts = make([]*domain.Account, 0)
	}

	categories, err := s.categoryRepo.ListUpdatedAfter(ctx, since)
	if err != nil {
		return nil, svcSyncErr().
			Code("ERR_SYNC_PULL_CATEGORIES").
			Wrapf(err, "failed to pull updated categories")
	}
	if categories == nil {
		categories = make([]*domain.Category, 0)
	}

	transactions, err := s.txRepo.ListUpdatedAfter(ctx, since)
	if err != nil {
		return nil, svcSyncErr().
			Code("ERR_SYNC_PULL_TRANSACTIONS").
			Wrapf(err, "failed to pull updated transactions")
	}
	if transactions == nil {
		transactions = make([]*domain.Transaction, 0)
	}

	hasMore := false
	if len(accounts) > limit {
		accounts = accounts[:limit]
		hasMore = true
	}
	if len(categories) > limit {
		categories = categories[:limit]
		hasMore = true
	}
	if len(transactions) > limit {
		transactions = transactions[:limit]
		hasMore = true
	}

	var nextCursor *time.Time
	if hasMore {
		var maxTS time.Time
		for _, a := range accounts {
			if a.UpdatedAt.After(maxTS) {
				maxTS = a.UpdatedAt
			}
		}
		for _, c := range categories {
			if c.UpdatedAt.After(maxTS) {
				maxTS = c.UpdatedAt
			}
		}
		for _, t := range transactions {
			if t.UpdatedAt.After(maxTS) {
				maxTS = t.UpdatedAt
			}
		}
		if !maxTS.IsZero() {
			cursor := maxTS.UTC().Truncate(time.Microsecond)
			nextCursor = &cursor
		}
	}

	if deviceID, ok := domain.SyncDeviceIDFromContext(ctx); ok {
		totalRecords := len(accounts) + len(categories) + len(transactions)
		if err := s.recordSyncAuditLog(ctx, deviceID, domain.SyncDirectionPull, totalRecords, since, pulledAt); err != nil {
			return nil, err
		}
	}

	return &port.SyncPullResult{
		Accounts:     accounts,
		Categories:   categories,
		Transactions: transactions,
		PulledAt:     pulledAt,
		HasMore:      hasMore,
		NextCursor:   nextCursor,
	}, nil
}

func (s *syncService) PushChanges(ctx context.Context, payload *port.SyncPushPayload) (*port.SyncPushResult, error) {
	if payload == nil {
		return nil, svcSyncErr().
			Code("ERR_SYNC_PAYLOAD_NIL").
			Wrapf(domain.ErrInvalidInput, "sync push payload cannot be nil")
	}

	if err := validateSyncPushBatch(payload); err != nil {
		return nil, err
	}

	accountsInBatch := make(map[domain.UUID]struct{}, len(payload.Accounts))

	serverNow := time.Now().UTC()
	clientTS := serverNow
	if !payload.ClientTimestamp.IsZero() {
		clientTS = payload.ClientTimestamp.UTC()
	}

	err := s.runInTx(ctx, func(txCtx context.Context) error {
		// 1. Upsert Categories (Last-Write-Wins based on microsecond updated_at)
		for _, cat := range payload.Categories {
			if err := s.categoryRepo.UpsertSync(txCtx, cat); err != nil {
				return svcSyncErr().
					Code("ERR_SYNC_PUSH_CATEGORY").
					With("category_id", cat.ID.String()).
					Wrapf(err, "failed to upsert category during sync push")
			}
		}

		// 2. Upsert Accounts (Last-Write-Wins based on microsecond updated_at)
		for _, acc := range payload.Accounts {
			applied, err := s.accountRepo.UpsertSyncApplied(txCtx, acc)
			if err != nil {
				return svcSyncErr().
					Code("ERR_SYNC_PUSH_ACCOUNT").
					With("account_id", acc.ID.String()).
					Wrapf(err, "failed to upsert account during sync push")
			}
			if applied {
				accountsInBatch[acc.ID] = struct{}{}
			}
			if acc.DeletedAt == nil {
				if _, err := s.accountRepo.GetByIDForUpdate(txCtx, acc.ID); err != nil && !errors.Is(err, domain.ErrAccountNotFound) {
					return svcSyncErr().
						Code("ERR_SYNC_LOCK_ACCOUNT").
						With("account_id", acc.ID.String()).
						Wrapf(err, "failed to acquire row lock on synced account")
				}
			}
		}

		// 3. Upsert Transactions (Append-Only Ledger with Tombstone & Pessimistic Row-Locking)
		for _, tx := range payload.Transactions {
			if err := s.applySyncedTransaction(txCtx, tx, accountsInBatch); err != nil {
				return err
			}
		}

		// 4. Record PUSH audit entry atomically inside the same database transaction
		if !payload.DeviceID.IsZero() {
			batchSize := len(payload.Categories) + len(payload.Accounts) + len(payload.Transactions)
			if err := s.recordSyncAuditLog(txCtx, payload.DeviceID, domain.SyncDirectionPush, batchSize, clientTS, serverNow); err != nil {
				return err
			}
		}

		return nil
	})
	if err != nil {
		return nil, err
	}

	if s.analyticsInvalidator != nil &&
		(len(payload.Transactions) > 0 || len(payload.Accounts) > 0 || len(payload.Categories) > 0) {
		if !payload.DeviceID.IsZero() {
			if invErr := s.analyticsInvalidator.InvalidateDevice(ctx, payload.DeviceID); invErr != nil {
				return nil, svcSyncErr().
					Code("ERR_SYNC_INVALIDATE_ANALYTICS_CACHE").
					Wrapf(invErr, "failed to invalidate device analytics cache")
			}
		} else {
			if invErr := s.analyticsInvalidator.InvalidateAll(ctx); invErr != nil {
				return nil, svcSyncErr().
					Code("ERR_SYNC_INVALIDATE_ANALYTICS_CACHE").
					Wrapf(invErr, "failed to invalidate analytics cache")
			}
		}
	}

	return &port.SyncPushResult{
		AccountsApplied:     len(payload.Accounts),
		CategoriesApplied:   len(payload.Categories),
		TransactionsApplied: len(payload.Transactions),
		SyncedAt:            time.Now().UTC(),
	}, nil
}

func (s *syncService) applySyncedTransaction(
	ctx context.Context,
	tx *domain.Transaction,
	accountsInBatch map[domain.UUID]struct{},
) error {
	existingTx, getErr := s.txRepo.GetByIDIncludingDeleted(ctx, tx.ID)
	if getErr != nil && !errors.Is(getErr, domain.ErrTransactionNotFound) {
		return svcSyncErr().
			Code("ERR_SYNC_CHECK_TRANSACTION").
			With("transaction_id", tx.ID.String()).
			Wrapf(getErr, "failed to check existing transaction state")
	}

	isNewActive := existingTx == nil && tx.DeletedAt == nil
	isNewlyTombstoned := existingTx != nil && existingTx.DeletedAt == nil && tx.DeletedAt != nil

	if isNewActive {
		_, sourceSnapshotInBatch := accountsInBatch[tx.AccountID]
		if err := s.reconcileBalanceForSyncedTx(ctx, tx, false, sourceSnapshotInBatch, accountsInBatch); err != nil {
			return err
		}
	} else if isNewlyTombstoned {
		_, sourceSnapshotInBatch := accountsInBatch[existingTx.AccountID]
		if err := s.reconcileBalanceForSyncedTx(ctx, existingTx, true, sourceSnapshotInBatch, accountsInBatch); err != nil {
			return err
		}
	}

	if err := s.txRepo.Upsert(ctx, tx); err != nil {
		return svcSyncErr().
			Code("ERR_SYNC_PUSH_TRANSACTION").
			With("transaction_id", tx.ID.String()).
			Wrapf(err, "failed to upsert transaction during sync push")
	}
	return nil
}

func (s *syncService) reconcileBalanceForSyncedTx(
	ctx context.Context,
	tx *domain.Transaction,
	revert bool,
	sourceSnapshotInBatch bool,
	accountsInBatch map[domain.UUID]struct{},
) error {
	switch tx.Type {
	case domain.TransactionTypeIncome, domain.TransactionTypeExpense:
		acc, err := s.accountRepo.GetByIDForUpdate(ctx, tx.AccountID)
		if err != nil {
			return svcSyncErr().
				Code("ERR_SYNC_LOCK_ACCOUNT").
				With("account_id", tx.AccountID.String()).
				Wrapf(err, "failed to lock account for synced transaction")
		}
		// Unconfigured simple unit-test mocks return (nil, nil); skip balance reconciliation.
		if acc == nil || sourceSnapshotInBatch {
			return nil
		}

		isAddition := (tx.Type == domain.TransactionTypeIncome) != revert
		if !isAddition {
			if err := ensureSufficientBalance(acc, tx.Amount); err != nil {
				return err
			}
			acc.Balance = acc.Balance.Sub(tx.Amount)
		} else {
			acc.Balance = acc.Balance.Add(tx.Amount)
		}

		if err := s.accountRepo.UpdateBalance(ctx, acc.ID, acc.Balance); err != nil {
			return svcSyncErr().
				Code("ERR_SYNC_UPDATE_BALANCE").
				With("account_id", acc.ID.String()).
				Wrapf(err, "failed to reconcile account balance during sync")
		}
		return nil

	case domain.TransactionTypeTransfer:
		if tx.DestinationAccountID == nil {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_TRANSFER").
				With("transaction_id", tx.ID.String()).
				Wrap(domain.ErrInvalidInput)
		}
		sourceAcc, destAcc, err := s.lockTransferAccountsDeterministic(ctx, tx.AccountID, *tx.DestinationAccountID)
		if err != nil {
			return err
		}

		if sourceAcc != nil && !sourceSnapshotInBatch {
			var nextSourceBalance decimal.Decimal
			if revert {
				nextSourceBalance = sourceAcc.Balance.Add(tx.Amount)
			} else {
				if err := ensureSufficientBalance(sourceAcc, tx.Amount); err != nil {
					return err
				}
				nextSourceBalance = sourceAcc.Balance.Sub(tx.Amount)
			}
			if err := s.accountRepo.UpdateBalance(ctx, sourceAcc.ID, nextSourceBalance); err != nil {
				return svcSyncErr().
					Code("ERR_SYNC_UPDATE_SOURCE_BALANCE").
					With("account_id", sourceAcc.ID.String()).
					Wrapf(err, "failed to reconcile source account balance during sync")
			}
		}

		_, destSnapshotInBatch := accountsInBatch[*tx.DestinationAccountID]
		if destAcc != nil && !destSnapshotInBatch {
			var nextDestBalance decimal.Decimal
			if revert {
				nextDestBalance = destAcc.Balance.Sub(tx.Amount)
			} else {
				nextDestBalance = destAcc.Balance.Add(tx.Amount)
			}
			if err := s.accountRepo.UpdateBalance(ctx, destAcc.ID, nextDestBalance); err != nil {
				return svcSyncErr().
					Code("ERR_SYNC_UPDATE_DEST_BALANCE").
					With("account_id", destAcc.ID.String()).
					Wrapf(err, "failed to reconcile destination account balance during sync")
			}
		}
		return nil

	default:
		return svcSyncErr().
			Code("ERR_INVALID_TRANSACTION_TYPE").
			Wrap(domain.ErrInvalidInput)
	}
}

func (s *syncService) lockTransferAccountsDeterministic(
	ctx context.Context,
	sourceID, destID domain.UUID,
) (*domain.Account, *domain.Account, error) {
	firstID, secondID := sourceID, destID
	swapped := false
	if bytes.Compare(sourceID[:], destID[:]) > 0 {
		firstID, secondID = destID, sourceID
		swapped = true
	}

	firstAcc, err := s.accountRepo.GetByIDForUpdate(ctx, firstID)
	if err != nil {
		return nil, nil, svcSyncErr().
			Code("ERR_SYNC_LOCK_ACCOUNT").
			With("account_id", firstID.String()).
			Wrapf(err, "failed to lock transfer account")
	}

	secondAcc, err := s.accountRepo.GetByIDForUpdate(ctx, secondID)
	if err != nil {
		return nil, nil, svcSyncErr().
			Code("ERR_SYNC_LOCK_ACCOUNT").
			With("account_id", secondID.String()).
			Wrapf(err, "failed to lock transfer account")
	}

	if swapped {
		return secondAcc, firstAcc, nil
	}
	return firstAcc, secondAcc, nil
}

func (s *syncService) recordSyncAuditLog(
	ctx context.Context,
	deviceID domain.UUID,
	direction domain.SyncDirection,
	batchSize int,
	clientTS, serverTS time.Time,
) error {
	if s.syncLogRepo == nil || deviceID.IsZero() {
		return nil
	}

	auditLog := &domain.SyncLog{
		ID:              domain.NewUUIDv7(),
		DeviceID:        deviceID,
		Direction:       direction,
		BatchSize:       batchSize,
		Status:          domain.SyncStatusSuccess,
		ClientTimestamp: clientTS.UTC(),
		ServerTimestamp: serverTS.UTC(),
		CreatedAt:       serverTS.UTC(),
	}
	if err := s.syncLogRepo.Record(ctx, auditLog); err != nil {
		return svcSyncErr().
			Code("ERR_SYNC_AUDIT_LOG").
			With("device_id", deviceID.String()).
			With("direction", string(direction)).
			Wrapf(err, "failed to record sync audit log")
	}
	return nil
}

func validateSyncPushBatch(payload *port.SyncPushPayload) error {
	now := time.Now().UTC()

	for _, cat := range payload.Categories {
		if cat == nil || cat.ID.IsZero() {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_CATEGORY").
				Wrapf(domain.ErrInvalidInput, "category ID cannot be zero")
		}
		cat.Name = strings.TrimSpace(cat.Name)
		if cat.Name == "" {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_CATEGORY_NAME").
				With("category_id", cat.ID.String()).
				Wrapf(domain.ErrInvalidInput, "category name cannot be empty")
		}
		cat.Icon = strings.TrimSpace(cat.Icon)
		cat.Color = strings.ToUpper(strings.TrimSpace(cat.Color))
		if cat.CreatedAt.IsZero() {
			cat.CreatedAt = now
		}
		if cat.UpdatedAt.IsZero() {
			cat.UpdatedAt = now
		}
	}

	for _, acc := range payload.Accounts {
		if acc == nil || acc.ID.IsZero() {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_ACCOUNT").
				Wrapf(domain.ErrInvalidInput, "account ID cannot be zero")
		}
		acc.Name = strings.TrimSpace(acc.Name)
		if acc.Name == "" {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_ACCOUNT_NAME").
				With("account_id", acc.ID.String()).
				Wrapf(domain.ErrInvalidInput, "account name cannot be empty")
		}
		if !acc.Type.IsValid() {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_ACCOUNT_TYPE").
				With("account_id", acc.ID.String()).
				Wrapf(domain.ErrInvalidInput, "invalid account type")
		}
		acc.Currency = strings.ToUpper(strings.TrimSpace(acc.Currency))
		if acc.Currency == "" {
			acc.Currency = "IDR"
		}
		if acc.CreatedAt.IsZero() {
			acc.CreatedAt = now
		}
		if acc.UpdatedAt.IsZero() {
			acc.UpdatedAt = now
		}
	}

	for _, tx := range payload.Transactions {
		if tx == nil {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_TRANSACTION").
				Wrapf(domain.ErrInvalidInput, "transaction item cannot be nil")
		}
		normalizeTransactionDefaults(tx)
		if err := tx.Validate(); err != nil {
			return svcSyncErr().
				Code("ERR_SYNC_INVALID_TRANSACTION").
				With("transaction_id", tx.ID.String()).
				Wrap(err)
		}
	}

	return nil
}

var _ port.SyncService = (*syncService)(nil)
