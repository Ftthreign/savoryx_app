package main

import (
	"context"
	"crypto/tls"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/ftthreign/savoryx_app/server/internal/adapter/cache"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/fx"
	httpAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/handler/http"
	logAdapter "github.com/ftthreign/savoryx_app/server/internal/adapter/log"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/repository/postgres"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/security"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/storage/localfs"
	"github.com/ftthreign/savoryx_app/server/internal/adapter/worker"
	"github.com/ftthreign/savoryx_app/server/internal/core/service"
)

const AppVersion = "1.0.0"

func main() {
	logger := logAdapter.NewMaskedLogger(os.Stdout, slog.LevelInfo)
	slog.SetDefault(logger)

	cfg, err := LoadConfig()
	if err != nil {
		logger.Error("failed to load configuration", "error", err)
		os.Exit(1)
	}

	logger.Info("starting Savoryx API server", "env", cfg.AppEnv, "port", cfg.Port)

	// Context for database initialization
	initCtx, initCancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer initCancel()

	// Initialize Database Connection Pool
	var dbConn *postgres.DB
	if cfg.DatabaseURL != "" {
		db, err := postgres.NewDB(initCtx, cfg.DatabaseURL)
		if err != nil {
			logger.Warn("database connection failed; continuing in degraded mode", "error", err.Error())
		} else {
			dbConn = db
			logger.Info("database connection pool successfully established")
		}
	}

	// Instantiate Domain Services
	healthService := service.NewHealthService(dbConn)

	var fxWorker *worker.FXCronWorker
	var monthlyBudgetWorker *worker.MonthlyBudgetWorker
	routerOpts := []httpAdapter.RouterOption{
		httpAdapter.WithCORSAllowedOrigins(cfg.ParsedCORSOrigins()),
	}
	if cfg.HMACSecretKey != "" {
		routerOpts = append(routerOpts, httpAdapter.WithHMACSecretKey(cfg.HMACSecretKey))
	}
	if dbConn != nil {
		routerOpts = append(routerOpts, httpAdapter.WithPoolStatsProvider(func() *httpAdapter.PoolStatsSnapshot {
			stat := dbConn.Stat()
			if stat == nil {
				return nil
			}
			return &httpAdapter.PoolStatsSnapshot{
				AcquiredConns: stat.AcquiredConns(),
				IdleConns:     stat.IdleConns(),
				TotalConns:    stat.TotalConns(),
				MaxConns:      stat.MaxConns(),
			}
		}))
		deviceRepo := postgres.NewDeviceRepository(dbConn)
		accountRepo := postgres.NewAccountRepository(dbConn)
		categoryRepo := postgres.NewCategoryRepository(dbConn)
		txRepo := postgres.NewTransactionRepository(dbConn)
		syncLogRepo := postgres.NewSyncLogRepository(dbConn)
		vaultRepo := postgres.NewVaultRepository(dbConn)
		reconcileRepo := postgres.NewReconciliationRepository(dbConn)
		debtRepo := postgres.NewDebtRepository(dbConn)
		budgetRepo := postgres.NewBudgetRepository(dbConn)
		analyticsRepo := postgres.NewAnalyticsRepository(dbConn)
		analyticsCache := cache.NewMemoryAnalyticsCache(cache.DefaultAnalyticsCacheTTL)
		analyticsService := service.NewAnalyticsService(analyticsRepo, service.WithAnalyticsCache(analyticsCache))
		executiveHealthService := service.NewExecutiveHealthService(analyticsRepo)

		tokenManager, err := security.NewPasetoTokenManager(cfg.EffectivePasetoSymmetricKey())
		if err != nil {
			logger.Error("failed to initialize paseto token manager", "error", err)
			os.Exit(1)
		} else {
			txManager := postgres.NewTxManager(dbConn)
			authService := service.NewAuthService(deviceRepo, tokenManager)
			accountService := service.NewAccountService(accountRepo, txManager)
			categoryService := service.NewCategoryService(categoryRepo)
			transactionService := service.NewTransactionServiceWithOptions(
				txRepo,
				accountRepo,
				categoryRepo,
				txManager,
				service.WithTransactionAnalyticsInvalidator(analyticsCache),
			)
			vaultService := service.NewVaultService(vaultRepo, accountRepo, txManager)
			reconcileService := service.NewReconciliationService(reconcileRepo, accountRepo, txRepo, vaultRepo, txManager)
			debtService := service.NewDebtService(debtRepo, accountRepo, txRepo, txManager)
			budgetService := service.NewBudgetService(budgetRepo, txManager)
			syncService := service.NewSyncServiceWithOptions(
				accountRepo,
				categoryRepo,
				txRepo,
				service.WithSyncTxManager(txManager),
				service.WithSyncLogRepository(syncLogRepo),
				service.WithSyncAnalyticsInvalidator(analyticsCache),
			)
			syncLimiter := httpAdapter.NewSlidingWindowLimiter(httpAdapter.DefaultSyncRateLimitPerMinute)

			if blobStorage, storageErr := localfs.NewBlobStorage(cfg.BackupStorageDir); storageErr != nil {
				logger.Warn("backup blob storage initialization failed; cloud vault disabled", "error", storageErr.Error())
			} else {
				backupRepo := postgres.NewBackupRepository(dbConn)
				backupService := service.NewBackupService(backupRepo, blobStorage, txManager)
				routerOpts = append(routerOpts, httpAdapter.WithBackupService(backupService))
			}

			routerOpts = append(routerOpts,
				httpAdapter.WithAuthService(authService),
				httpAdapter.WithAccountService(accountService),
				httpAdapter.WithCategoryService(categoryService),
				httpAdapter.WithTransactionService(transactionService),
				httpAdapter.WithVaultService(vaultService),
				httpAdapter.WithReconciliationService(reconcileService),
				httpAdapter.WithDebtService(debtService),
				httpAdapter.WithBudgetService(budgetService),
				httpAdapter.WithAnalyticsService(analyticsService),
				httpAdapter.WithExecutiveHealthService(executiveHealthService),
				httpAdapter.WithSyncService(syncService),
				httpAdapter.WithSyncRateLimiter(syncLimiter),
				httpAdapter.WithTokenManager(tokenManager),
				httpAdapter.WithDeviceSecretResolver(authService),
			)
		}

		exchangeRateRepo := postgres.NewExchangeRateRepository(dbConn)
		fxClient := fx.NewFrankfurterClient()
		fxCache := cache.NewMemoryFXCache(cache.DefaultCacheTTL)
		fxService := service.NewExchangeRateService(exchangeRateRepo, fxCache, fxClient)
		routerOpts = append(routerOpts, httpAdapter.WithExchangeRateService(fxService))

		fxWorker = worker.NewFXCronWorker(exchangeRateRepo, fxClient, logger, worker.WithCache(fxCache))
		if err := fxWorker.Start(context.Background()); err != nil {
			logger.Error("failed to start fx cron worker", "error", err)
		}

		if budgetService := service.NewBudgetService(budgetRepo, postgres.NewTxManager(dbConn)); budgetService != nil {
			monthlyBudgetWorker = worker.NewMonthlyBudgetWorker(budgetRepo, budgetService, worker.WithMonthlyLogger(logger))
			if err := monthlyBudgetWorker.Start(context.Background()); err != nil {
				logger.Error("failed to start monthly budget worker", "error", err)
			}
		}
	}

	r := httpAdapter.SetupRouter(logger, healthService, AppVersion, cfg.AppEnv, routerOpts...)

	serverAddr := fmt.Sprintf(":%d", cfg.Port)
	srv := &http.Server{
		Addr:              serverAddr,
		Handler:           r,
		ReadHeaderTimeout: 3 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	serverErrors := make(chan error, 1)
	go func() {
		if cfg.TLSEnabled() {
			srv.TLSConfig = &tls.Config{
				MinVersion: tls.VersionTLS12,
			}
			logger.Info("HTTPS server is listening with TLS 1.2+", "addr", serverAddr)
			serverErrors <- srv.ListenAndServeTLS(cfg.TLSCertFile, cfg.TLSKeyFile)
			return
		}
		logger.Info("HTTP server is listening", "addr", serverAddr)
		serverErrors <- srv.ListenAndServe()
	}()

	shutdown := make(chan os.Signal, 1)
	signal.Notify(shutdown, os.Interrupt, syscall.SIGTERM)

	select {
	case err := <-serverErrors:
		if err != nil && err != http.ErrServerClosed {
			logger.Error("server encountered fatal error", "error", err)
			os.Exit(1)
		}
	case sig := <-shutdown:
		logger.Info("shutdown signal received, commencing graceful termination", "signal", sig.String())

		ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()

		if err := srv.Shutdown(ctx); err != nil {
			logger.Error("graceful shutdown failed; forcing termination", "error", err)
			if closeErr := srv.Close(); closeErr != nil {
				logger.Warn("forceful server close encountered error", "error", closeErr)
			}
		}

		if fxWorker != nil {
			logger.Info("stopping fx cron worker")
			select {
			case <-fxWorker.Stop().Done():
				logger.Info("fx cron worker stopped gracefully")
			case <-time.After(5 * time.Second):
				logger.Warn("fx cron worker stop timed out")
			}
		}

		if monthlyBudgetWorker != nil {
			logger.Info("stopping monthly budget worker")
			select {
			case <-monthlyBudgetWorker.Stop():
				logger.Info("monthly budget worker stopped gracefully")
			case <-time.After(5 * time.Second):
				logger.Warn("monthly budget worker stop timed out")
			}
		}

		if dbConn != nil {
			logger.Info("closing database connection pool")
			dbConn.Close()
		}

		logger.Info("server shutdown completed successfully")
	}
}
