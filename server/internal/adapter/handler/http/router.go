package http

import (
	"log/slog"
	"net/http"
	"strings"

	"github.com/ftthreign/savoryx_app/server/docs"
	"github.com/ftthreign/savoryx_app/server/internal/port"
	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
)

type RouterOptions struct {
	AuthService            port.AuthService
	AccountService         port.AccountService
	CategoryService        port.CategoryService
	TransactionService     port.TransactionService
	SyncService            port.SyncService
	ExchangeRateService    port.ExchangeRateService
	VaultService           port.VaultService
	ReconciliationService  port.ReconciliationService
	DebtService            port.DebtService
	BudgetService          port.BudgetService
	AnalyticsService       port.AnalyticsService
	ExecutiveHealthService port.ExecutiveHealthService
	BackupService          port.BackupService
	TokenManager           port.TokenManager
	FXRateLimiter          *RateLimiter
	AnalyticsRateLimiter   *RateLimiter
	BackupRateLimiter      *RateLimiter
	SyncRateLimiter        *SlidingWindowLimiter
	HMACSecretKey          string
	DeviceSecretResolver   DeviceSecretResolver
	CORSAllowedOrigins     []string
	PoolStatsProvider      PoolStatsProvider
}

type RouterOption func(*RouterOptions)

func WithAuthService(authService port.AuthService) RouterOption {
	return func(o *RouterOptions) {
		o.AuthService = authService
	}
}

func WithAccountService(accountService port.AccountService) RouterOption {
	return func(o *RouterOptions) {
		o.AccountService = accountService
	}
}

func WithCategoryService(categoryService port.CategoryService) RouterOption {
	return func(o *RouterOptions) {
		o.CategoryService = categoryService
	}
}

func WithTransactionService(transactionService port.TransactionService) RouterOption {
	return func(o *RouterOptions) {
		o.TransactionService = transactionService
	}
}

func WithSyncService(syncService port.SyncService) RouterOption {
	return func(o *RouterOptions) {
		o.SyncService = syncService
	}
}

func WithTokenManager(tokenManager port.TokenManager) RouterOption {
	return func(o *RouterOptions) {
		o.TokenManager = tokenManager
	}
}

func WithExchangeRateService(exchangeRateService port.ExchangeRateService) RouterOption {
	return func(o *RouterOptions) {
		o.ExchangeRateService = exchangeRateService
	}
}

func WithVaultService(vaultService port.VaultService) RouterOption {
	return func(o *RouterOptions) {
		o.VaultService = vaultService
	}
}

func WithReconciliationService(reconciliationService port.ReconciliationService) RouterOption {
	return func(o *RouterOptions) {
		o.ReconciliationService = reconciliationService
	}
}

func WithDebtService(debtService port.DebtService) RouterOption {
	return func(o *RouterOptions) {
		o.DebtService = debtService
	}
}

func WithBudgetService(budgetService port.BudgetService) RouterOption {
	return func(o *RouterOptions) {
		o.BudgetService = budgetService
	}
}

func WithAnalyticsService(analyticsService port.AnalyticsService) RouterOption {
	return func(o *RouterOptions) {
		o.AnalyticsService = analyticsService
	}
}

func WithExecutiveHealthService(executiveHealthService port.ExecutiveHealthService) RouterOption {
	return func(o *RouterOptions) {
		o.ExecutiveHealthService = executiveHealthService
	}
}

func WithBackupService(backupService port.BackupService) RouterOption {
	return func(o *RouterOptions) {
		o.BackupService = backupService
	}
}

func WithBackupRateLimiter(limiter *RateLimiter) RouterOption {
	return func(o *RouterOptions) {
		o.BackupRateLimiter = limiter
	}
}

// WithFXRateLimiter overrides the default per-device limiter guarding FX endpoints.
func WithFXRateLimiter(limiter *RateLimiter) RouterOption {
	return func(o *RouterOptions) {
		o.FXRateLimiter = limiter
	}
}

// WithAnalyticsRateLimiter overrides the default 30 req/min per-device limiter guarding analytics endpoints.
func WithAnalyticsRateLimiter(limiter *RateLimiter) RouterOption {
	return func(o *RouterOptions) {
		o.AnalyticsRateLimiter = limiter
	}
}

// WithSyncRateLimiter overrides the default 120 req/min sliding window limiter guarding sync endpoints.
func WithSyncRateLimiter(limiter *SlidingWindowLimiter) RouterOption {
	return func(o *RouterOptions) {
		o.SyncRateLimiter = limiter
	}
}

// WithHMACSecretKey enables HMAC-SHA256 payload signature verification on mutation routes.
func WithHMACSecretKey(secretKey string) RouterOption {
	return func(o *RouterOptions) {
		o.HMACSecretKey = secretKey
	}
}

// WithDeviceSecretResolver enables per-device HMAC secret resolution for authenticated devices.
func WithDeviceSecretResolver(resolver DeviceSecretResolver) RouterOption {
	return func(o *RouterOptions) {
		o.DeviceSecretResolver = resolver
	}
}

// WithCORSAllowedOrigins configures explicit CORS allowed origins.
func WithCORSAllowedOrigins(origins []string) RouterOption {
	return func(o *RouterOptions) {
		o.CORSAllowedOrigins = origins
	}
}

func WithPoolStatsProvider(provider PoolStatsProvider) RouterOption {
	return func(o *RouterOptions) {
		o.PoolStatsProvider = provider
	}
}

func SetupRouter(
	logger *slog.Logger,
	healthService port.HealthService,
	appVersion, appEnv string,
	opts ...RouterOption,
) *chi.Mux {
	options := &RouterOptions{}
	for _, opt := range opts {
		opt(options)
	}

	r := chi.NewRouter()

	r.Use(middleware.RequestID)
	r.Use(StructuredLogger(logger))
	r.Use(OopsRecoverer(logger))
	r.Use(SecurityHeaders)
	r.Use(CORSWithOrigins(options.CORSAllowedOrigins))
	r.Use(MaxBodyBytes(DefaultMaxRequestBodyBytes))
	r.Use(RequireJSONContentType)
	r.Use(middleware.Timeout(DefaultRequestTimeout))

	metricsRegistry := NewMetricsRegistry(options.PoolStatsProvider)
	r.Use(metricsRegistry.Middleware())

	healthHandler := NewHealthHandler(healthService, appVersion, appEnv)
	opsHandler := NewOpsHandler(healthHandler, metricsRegistry)

	r.Get("/healthz", healthHandler.Readiness)
	r.Get("/livez", healthHandler.Liveness)
	r.Get("/ready", opsHandler.Ready)
	r.Get("/metrics", opsHandler.Metrics)

	r.Route("/api/v1", func(api chi.Router) {
		api.Get("/ping", healthHandler.Ping)

		if options.AuthService != nil {
			authHandler := NewAuthHandler(options.AuthService)
			api.Route("/auth", func(auth chi.Router) {
				auth.Post("/register-device", authHandler.RegisterDevice)
			})
		}

		if options.TokenManager != nil {
			if options.BackupService != nil {
				backupLimiter := options.BackupRateLimiter
				if backupLimiter == nil {
					backupLimiter = NewRateLimiter(DefaultBackupRateLimitPerMinute)
				}
				backupHandler := NewBackupHandler(options.BackupService)
				api.Route("/backups", func(backups chi.Router) {
					backups.Use(AuthMiddleware(options.TokenManager))
					backups.Use(RateLimitMiddleware(backupLimiter))
					backups.Post("/upload", backupHandler.Upload)
					backups.Get("/snapshots", backupHandler.ListSnapshots)
					backups.Get("/download/{id}", backupHandler.DownloadSnapshot)
					backups.Delete("/{id}", backupHandler.DeleteSnapshot)
				})
			}

			api.Group(func(protected chi.Router) {
				protected.Use(AuthMiddleware(options.TokenManager))
				protected.Use(VerifyHMACSignatureWithResolver(options.HMACSecretKey, options.DeviceSecretResolver))

				if options.AccountService != nil {
					accountHandler := NewAccountHandler(options.AccountService)
					protected.Route("/accounts", func(acc chi.Router) {
						acc.Get("/", accountHandler.ListAccounts)
						acc.Post("/", accountHandler.CreateAccount)
						acc.Get("/{id}", accountHandler.GetAccount)
						acc.Put("/{id}", accountHandler.UpdateAccount)
						acc.Put("/{id}/balance", accountHandler.UpdateBalance)
						acc.Patch("/{id}/balance", accountHandler.UpdateBalance)
						acc.Delete("/{id}", accountHandler.DeleteAccount)
					})
				}

				if options.VaultService != nil {
					vaultHandler := NewVaultHandler(options.VaultService)
					protected.Get("/accounts/{accountId}/vaults", vaultHandler.ListVaultsByAccount)
					protected.Post("/accounts/{accountId}/vaults", vaultHandler.CreateVault)
					protected.Route("/vaults", func(v chi.Router) {
						v.Post("/{id}/allocate", vaultHandler.AllocateToVault)
						v.Post("/{id}/withdraw", vaultHandler.WithdrawFromVault)
						v.Delete("/{id}", vaultHandler.DeleteVault)
					})
				}

				if options.ReconciliationService != nil {
					reconcileHandler := NewReconciliationHandler(options.ReconciliationService)
					protected.Post("/accounts/{id}/reconcile", reconcileHandler.ReconcileAccount)
					protected.Get("/accounts/{id}/reconciliations", reconcileHandler.ListReconciliationLogs)
				}

				if options.DebtService != nil {
					debtHandler := NewDebtHandler(options.DebtService)
					protected.Route("/debts", func(debts chi.Router) {
						debts.Get("/", debtHandler.ListDebts)
						debts.Post("/", debtHandler.CreateDebt)
						debts.Post("/{id}/settle", debtHandler.SettleDebt)
						debts.Delete("/{id}", debtHandler.DeleteDebt)
					})
				}

				if options.BudgetService != nil {
					budgetHandler := NewBudgetHandler(options.BudgetService)
					protected.Route("/budgets", func(budgets chi.Router) {
						budgets.Get("/", budgetHandler.ListBudgetsByPeriod)
						budgets.Post("/", budgetHandler.UpsertBudget)
						budgets.Post("/rollover", budgetHandler.ApplyRollover)
					})
				}

				if options.AnalyticsService != nil || options.ExecutiveHealthService != nil {
					analyticsLimiter := options.AnalyticsRateLimiter
					if analyticsLimiter == nil {
						analyticsLimiter = NewRateLimiter(DefaultAnalyticsRateLimitPerMinute)
					}

					protected.Route("/analytics", func(analytics chi.Router) {
						analytics.Use(RateLimitMiddleware(analyticsLimiter))
						if options.AnalyticsService != nil {
							analyticsHandler := NewAnalyticsHandler(options.AnalyticsService)
							analytics.Get("/breakdown", analyticsHandler.GetBreakdown)
							analytics.Get("/trends", analyticsHandler.GetTrends)
							analytics.Get("/velocity", analyticsHandler.GetVelocity)
						}
						if options.ExecutiveHealthService != nil {
							healthCardHandler := NewExecutiveHealthHandler(options.ExecutiveHealthService)
							analytics.Get("/health-card", healthCardHandler.GetHealthCard)
						}
					})
				}

				if options.CategoryService != nil {
					categoryHandler := NewCategoryHandler(options.CategoryService)
					protected.Route("/categories", func(cat chi.Router) {
						cat.Get("/", categoryHandler.ListCategories)
						cat.Post("/", categoryHandler.CreateCategory)
						cat.Get("/{id}", categoryHandler.GetCategory)
						cat.Put("/{id}", categoryHandler.UpdateCategory)
						cat.Delete("/{id}", categoryHandler.DeleteCategory)
					})
				}

				if options.TransactionService != nil {
					txHandler := NewTransactionHandler(options.TransactionService)
					protected.Route("/transactions", func(tx chi.Router) {
						tx.Get("/", txHandler.ListTransactions)
						tx.Post("/", txHandler.CreateTransaction)
						tx.Get("/{id}", txHandler.GetTransaction)
						tx.Delete("/{id}", txHandler.DeleteTransaction)
					})
				}

				if options.SyncService != nil {
					syncLimiter := options.SyncRateLimiter
					if syncLimiter == nil {
						syncLimiter = NewSlidingWindowLimiter(DefaultSyncRateLimitPerMinute)
					}

					syncHandler := NewSyncHandler(options.SyncService, logger)
					protected.Route("/sync", func(sync chi.Router) {
						sync.Use(SyncRateLimiter(syncLimiter))
						sync.Post("/pull", syncHandler.PullChanges)
						sync.Post("/push", syncHandler.PushChanges)
					})
				}

				if options.ExchangeRateService != nil {
					fxLimiter := options.FXRateLimiter
					if fxLimiter == nil {
						fxLimiter = NewRateLimiter(DefaultRateLimitPerMinute)
					}

					fxHandler := NewFXHandler(options.ExchangeRateService)
					protected.Group(func(fx chi.Router) {
						fx.Use(RateLimitMiddleware(fxLimiter))
						fx.Get("/currencies", fxHandler.ListCurrencies)
						fx.Route("/rates", func(rates chi.Router) {
							rates.Get("/latest", fxHandler.GetLatestRates)
							rates.Get("/historical", fxHandler.GetHistoricalRate)
						})
					})
				}
			})
		} else {
			unavailable := func(w http.ResponseWriter, r *http.Request) {
				WriteError(w, http.StatusServiceUnavailable, "service_unavailable", "Database service is currently unavailable")
			}
			if options.AuthService == nil {
				api.HandleFunc("/auth/*", unavailable)
			}
			api.HandleFunc("/accounts", unavailable)
			api.HandleFunc("/accounts/*", unavailable)
			api.HandleFunc("/vaults/*", unavailable)
			api.HandleFunc("/debts", unavailable)
			api.HandleFunc("/debts/*", unavailable)
			api.HandleFunc("/budgets", unavailable)
			api.HandleFunc("/budgets/*", unavailable)
			api.HandleFunc("/analytics/*", unavailable)
			api.HandleFunc("/categories", unavailable)
			api.HandleFunc("/categories/*", unavailable)
			api.HandleFunc("/transactions", unavailable)
			api.HandleFunc("/transactions/*", unavailable)
			api.HandleFunc("/sync/*", unavailable)
			api.HandleFunc("/currencies", unavailable)
			api.HandleFunc("/rates/*", unavailable)
		}
	})

	// OpenAPI 3.0 Specification & Swagger UI (disabled in production)
	if !strings.EqualFold(strings.TrimSpace(appEnv), "production") {
		r.Get("/docs/openapi.yaml", func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Type", "application/yaml; charset=utf-8")
			_, _ = w.Write(docs.OpenAPISpec)
		})

		serveSwaggerUI := func(w http.ResponseWriter, r *http.Request) {
			w.Header().Set("Content-Security-Policy", "default-src 'self'; script-src 'self' 'unsafe-inline' https://unpkg.com; style-src 'self' 'unsafe-inline' https://unpkg.com; img-src 'self' data:")
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			_, _ = w.Write([]byte(swaggerUIHTML))
		}

		r.Get("/swagger", serveSwaggerUI)
		r.Get("/swagger/", serveSwaggerUI)
		r.Get("/swagger/*", serveSwaggerUI)
		r.Get("/docs", serveSwaggerUI)
		r.Get("/docs/", serveSwaggerUI)
	}

	return r
}

const swaggerUIHTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Savoryx Financial OS — API Documentation</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui.css" />
  <style>
    body { margin: 0; background: #fafafa; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }
    .topbar { display: none; }
  </style>
</head>
<body>
<div id="swagger-ui"></div>
<script src="https://unpkg.com/swagger-ui-dist@5.11.0/swagger-ui-bundle.js" crossorigin></script>
<script>
  window.onload = () => {
    window.ui = SwaggerUIBundle({
      url: '/docs/openapi.yaml',
      dom_id: '#swagger-ui',
      deepLinking: true,
      presets: [
        SwaggerUIBundle.presets.apis,
        SwaggerUIBundle.SwaggerUIStandalonePreset
      ],
      layout: "BaseLayout"
    });
  };
</script>
</body>
</html>`
