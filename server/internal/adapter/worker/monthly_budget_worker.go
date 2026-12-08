package worker

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"sync"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/robfig/cron/v3"
	"github.com/samber/oops"
)

const (
	// DefaultMonthlyBudgetSchedule runs at 23:59 UTC on days 28-31 and checks for true month-end.
	DefaultMonthlyBudgetSchedule = "59 23 28-31 * *"
	defaultMonthlyJobTimeout     = 2 * time.Minute
)

// MonthlyWorkerOption configures MonthlyBudgetWorker.
type MonthlyWorkerOption func(*MonthlyBudgetWorker)

// WithMonthlySchedule overrides the cron schedule expression (useful in tests).
func WithMonthlySchedule(schedule string) MonthlyWorkerOption {
	return func(w *MonthlyBudgetWorker) {
		if schedule != "" {
			w.schedule = schedule
		}
	}
}

// WithMonthlyLogger sets the structured logger used by MonthlyBudgetWorker.
func WithMonthlyLogger(logger *slog.Logger) MonthlyWorkerOption {
	return func(w *MonthlyBudgetWorker) {
		if logger != nil {
			w.logger = logger
		}
	}
}

// WithMonthlyLocation overrides the cron timezone location.
func WithMonthlyLocation(loc *time.Location) MonthlyWorkerOption {
	return func(w *MonthlyBudgetWorker) {
		if loc != nil {
			w.loc = loc
		}
	}
}

// WithMonthlyTimeout overrides the per-run execution timeout.
func WithMonthlyTimeout(timeout time.Duration) MonthlyWorkerOption {
	return func(w *MonthlyBudgetWorker) {
		if timeout > 0 {
			w.jobTimeout = timeout
		}
	}
}

// WithMonthlyClock injects a custom clock function (primarily for deterministic testing).
func WithMonthlyClock(fn func() time.Time) MonthlyWorkerOption {
	return func(w *MonthlyBudgetWorker) {
		if fn != nil {
			w.nowFunc = fn
		}
	}
}

// MonthlyBudgetWorker initializes next-month budgets and applies rollover idempotently on month-end UTC.
type MonthlyBudgetWorker struct {
	budgetRepo    port.BudgetRepository
	budgetService port.BudgetService
	logger        *slog.Logger
	cron          *cron.Cron
	schedule      string
	loc           *time.Location
	jobTimeout    time.Duration
	nowFunc       func() time.Time

	mu      sync.Mutex
	running bool
	entryID cron.EntryID
	cancel  context.CancelFunc
}

// NewMonthlyBudgetWorker constructs a MonthlyBudgetWorker configured with optional overrides.
func NewMonthlyBudgetWorker(
	budgetRepo port.BudgetRepository,
	budgetService port.BudgetService,
	opts ...MonthlyWorkerOption,
) *MonthlyBudgetWorker {
	w := &MonthlyBudgetWorker{
		budgetRepo:    budgetRepo,
		budgetService: budgetService,
		logger:        slog.New(slog.NewTextHandler(io.Discard, nil)),
		schedule:      DefaultMonthlyBudgetSchedule,
		loc:           time.UTC,
		jobTimeout:    defaultMonthlyJobTimeout,
		nowFunc:       func() time.Time { return time.Now().UTC() },
	}

	for _, opt := range opts {
		if opt != nil {
			opt(w)
		}
	}

	w.cron = cron.New(
		cron.WithLocation(w.loc),
		cron.WithChain(cron.Recover(cron.DefaultLogger)),
	)
	return w
}

// IsMonthEndUTC returns true when t (in UTC) is the final calendar day of its month.
func IsMonthEndUTC(t time.Time) bool {
	return t.UTC().Add(24 * time.Hour).Day() == 1
}

// FinalizeMonth checks whether the current UTC date is month-end and applies rollover
// for every device holding active budgets in that closing period.
func (w *MonthlyBudgetWorker) FinalizeMonth(ctx context.Context) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	now := w.nowFunc().UTC()
	if !IsMonthEndUTC(now) {
		w.logger.Info("monthly budget finalizer skipped non-month-end trigger",
			"date_utc", now.Format("2006-01-02"),
		)
		return nil
	}

	priorPeriod := now.Format("2006-01")
	targetPeriod := time.Date(now.Year(), now.Month(), 1, 0, 0, 0, 0, time.UTC).
		AddDate(0, 1, 0).
		Format("2006-01")

	deviceIDs, err := w.budgetRepo.ListActiveDeviceIDsForPeriod(ctx, priorPeriod)
	if err != nil {
		return oops.
			In("monthly_budget_worker").
			Code("ERR_MONTHLY_LIST_DEVICES_FAILED").
			Wrapf(err, "failed to list active devices for budget rollover")
	}

	var errs []error
	processed := 0
	for _, deviceID := range deviceIDs {
		if ctxErr := ctx.Err(); ctxErr != nil {
			errs = append(errs, ctxErr)
			break
		}

		if _, applyErr := w.budgetService.ApplyRollover(ctx, deviceID, targetPeriod, &priorPeriod, nil); applyErr != nil {
			w.logger.Error("monthly budget rollover failed for device", "error", applyErr)
			errs = append(errs, applyErr)
			continue
		}
		processed++
	}

	w.logger.Info("monthly budget finalizer completed",
		"prior_period", priorPeriod,
		"target_period", targetPeriod,
		"devices_processed", processed,
		"devices_failed", len(errs),
	)

	if len(errs) > 0 {
		return oops.
			In("monthly_budget_worker").
			Code("ERR_MONTHLY_FINALIZE_PARTIAL").
			Wrap(errors.Join(errs...))
	}
	return nil
}

// Start registers the cron schedule and begins running until Stop is called or ctx is canceled.
func (w *MonthlyBudgetWorker) Start(ctx context.Context) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	w.mu.Lock()
	defer w.mu.Unlock()

	if w.running {
		return nil
	}

	runCtx, cancel := context.WithCancel(ctx)
	entryID, err := w.cron.AddFunc(w.schedule, func() {
		jobCtx, jobCancel := context.WithTimeout(runCtx, w.jobTimeout)
		defer jobCancel()

		if jobErr := w.FinalizeMonth(jobCtx); jobErr != nil && !errors.Is(jobErr, context.Canceled) {
			w.logger.Error("monthly budget cron job failed", "error", jobErr)
		}
	})
	if err != nil {
		cancel()
		return oops.
			In("monthly_budget_worker").
			Code("ERR_INVALID_CRON_SCHEDULE").
			With("schedule", w.schedule).
			Wrapf(err, "failed to schedule monthly budget cron job")
	}

	w.entryID = entryID
	w.cancel = cancel
	w.cron.Start()
	w.running = true

	// Auto-stop without polling when caller cancels parent context; Stop() cancels runCtx to exit cleanly.
	go func() {
		<-runCtx.Done()
		w.Stop()
	}()

	w.logger.Info("monthly budget worker started",
		"schedule", w.schedule,
		"timezone", w.loc.String(),
	)
	return nil
}

// Stop halts future cron scheduling and returns a channel closed once running jobs finish.
func (w *MonthlyBudgetWorker) Stop() <-chan struct{} {
	w.mu.Lock()
	defer w.mu.Unlock()

	if !w.running {
		closed := make(chan struct{})
		close(closed)
		return closed
	}

	if w.entryID != 0 {
		w.cron.Remove(w.entryID)
		w.entryID = 0
	}
	stopCtx := w.cron.Stop()
	w.running = false
	if w.cancel != nil {
		w.cancel()
		w.cancel = nil
	}

	w.logger.Info("monthly budget worker stopped")
	return stopCtx.Done()
}

// IsRunning reports whether the worker scheduler is currently active.
func (w *MonthlyBudgetWorker) IsRunning() bool {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.running
}
