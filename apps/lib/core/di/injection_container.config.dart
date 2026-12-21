// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i1;
import 'package:injectable/injectable.dart' as _i2;

import '../../features/account/data/repositories/account_repository_impl.dart'
    as _i22;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i21;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i23;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i24;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i26;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i25;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i27;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i28;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i29;
import '../../features/analytics/data/datasources/analytics_local_datasource.dart'
    as _i34;
import '../../features/analytics/data/repositories/analytics_repository_impl.dart'
    as _i38;
import '../../features/analytics/domain/repositories/analytics_repository.dart'
    as _i37;
import '../../features/analytics/domain/usecases/get_financial_velocity_usecase.dart'
    as _i69;
import '../../features/analytics/domain/usecases/watch_category_breakdown_usecase.dart'
    as _i70;
import '../../features/analytics/presentation/bloc/analytics_bloc.dart'
    as _i103;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i31;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i59;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i98;
import '../../features/budget/data/datasources/budget_local_datasource.dart'
    as _i36;
import '../../features/budget/data/repositories/budget_repository_impl.dart'
    as _i58;
import '../../features/budget/domain/repositories/budget_repository.dart'
    as _i57;
import '../../features/budget/domain/usecases/calculate_rolling_budget_usecase.dart'
    as _i89;
import '../../features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart'
    as _i90;
import '../../features/budget/domain/usecases/upsert_budget_usecase.dart'
    as _i91;
import '../../features/budget/domain/usecases/watch_budgets_by_period_usecase.dart'
    as _i92;
import '../../features/budget/presentation/bloc/budget_bloc.dart' as _i107;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i40;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i39;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i81;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i82;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i83;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i84;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i85;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i86;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i87;
import '../../features/debt/data/datasources/debt_local_datasource.dart'
    as _i18;
import '../../features/debt/data/repositories/debt_repository_impl.dart'
    as _i68;
import '../../features/debt/domain/repositories/debt_repository.dart' as _i67;
import '../../features/debt/domain/usecases/create_split_bill_usecase.dart'
    as _i77;
import '../../features/debt/domain/usecases/revert_settlement_usecase.dart'
    as _i79;
import '../../features/debt/domain/usecases/settle_debt_usecase.dart' as _i80;
import '../../features/debt/domain/usecases/watch_active_debts_usecase.dart'
    as _i78;
import '../../features/debt/presentation/bloc/debt_bloc.dart' as _i100;
import '../../features/health_card/data/datasources/health_card_local_datasource.dart'
    as _i42;
import '../../features/health_card/data/repositories/health_card_repository_impl.dart'
    as _i72;
import '../../features/health_card/domain/repositories/health_card_repository.dart'
    as _i71;
import '../../features/health_card/domain/usecases/compute_executive_health_usecase.dart'
    as _i10;
import '../../features/health_card/domain/usecases/watch_executive_health_usecase.dart'
    as _i88;
import '../../features/health_card/presentation/bloc/health_card_bloc.dart'
    as _i96;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i93;
import '../../features/navigation/presentation/bloc/overview_bloc.dart' as _i99;
import '../../features/notification_parser/data/datasources/notification_channel_bridge.dart'
    as _i17;
import '../../features/notification_parser/data/repositories/draft_transaction_repository_impl.dart'
    as _i20;
import '../../features/notification_parser/domain/repositories/draft_transaction_repository.dart'
    as _i19;
import '../../features/notification_parser/domain/repositories/notification_listener_gateway.dart'
    as _i16;
import '../../features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart'
    as _i51;
import '../../features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart'
    as _i52;
import '../../features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart'
    as _i53;
import '../../features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart'
    as _i54;
import '../../features/notification_parser/presentation/bloc/notification_parser_bloc.dart'
    as _i63;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i35;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i32;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i95;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i73;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i94;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i101;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i102;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i109;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i30;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i64;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i105;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i104;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i106;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i108;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i33;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i14;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i66;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i56;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i13;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i65;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i55;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i61;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i74;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i75;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i43;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i76;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i62;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i97;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i41;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i45;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i44;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i46;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i47;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i48;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i49;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i50;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i60;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i11;
import '../network/dio_client.dart' as _i15;
import '../network/interceptors/sync_security_interceptor.dart' as _i12;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i110;

extension GetItInjectableX on _i1.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i1.GetIt init({
    String? environment,
    _i2.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i2.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final syncModule = _$SyncModule();
    gh.lazySingleton<_i3.AppDatabase>(() => _i3.AppDatabase());
    gh.lazySingleton<_i4.HmacSigner>(() => syncModule.hmacSigner);
    gh.lazySingleton<_i4.UtcTimekeeper>(() => syncModule.utcTimekeeper());
    gh.lazySingleton<_i5.DeviceCredentialsStorage>(
        () => syncModule.deviceCredentialsStorage());
    gh.lazySingleton<_i6.SyncCursorStorage>(
        () => syncModule.syncCursorStorage());
    gh.lazySingleton<_i7.NetworkConnectivityMonitor>(
        () => syncModule.networkConnectivityMonitor());
    gh.lazySingleton<_i8.CalculateSafeToSpendUseCase>(
        () => const _i8.CalculateSafeToSpendUseCase());
    gh.lazySingleton<_i9.ThemeCubit>(() => _i9.ThemeCubit());
    gh.lazySingleton<_i10.ComputeExecutiveHealthUseCase>(
        () => const _i10.ComputeExecutiveHealthUseCase());
    gh.lazySingleton<_i6.SyncLocalDataSource>(
        () => syncModule.syncLocalDataSource(
              gh<_i3.AppDatabase>(),
              gh<_i6.SyncCursorStorage>(),
            ));
    gh.lazySingleton<_i11.OutboxDao>(
        () => syncModule.outboxDao(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i12.SyncSecurityInterceptor>(
        () => syncModule.syncSecurityInterceptor(
              gh<_i5.DeviceCredentialsStorage>(),
              gh<_i4.HmacSigner>(),
              gh<_i4.UtcTimekeeper>(),
            ));
    gh.lazySingleton<_i13.ExchangeRateRepository>(() =>
        _i14.ExchangeRateRepositoryImpl.fromDatabase(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i15.DioClient>(() => syncModule.dioClient(
          gh<_i5.DeviceCredentialsStorage>(),
          gh<_i4.HmacSigner>(),
          gh<_i4.UtcTimekeeper>(),
          gh<_i12.SyncSecurityInterceptor>(),
        ));
    gh.lazySingleton<_i16.NotificationListenerGateway>(
        () => const _i17.NotificationChannelBridgeImpl());
    gh.lazySingleton<_i18.DebtLocalDataSource>(
        () => _i18.DebtLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i19.DraftTransactionRepository>(
        () => _i20.DraftTransactionRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i21.AccountRepository>(
        () => _i22.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i23.CreateAccountUseCase>(
        () => _i23.CreateAccountUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i24.DeleteAccountUseCase>(
        () => _i24.DeleteAccountUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i25.GetAccountsUseCase>(
        () => _i25.GetAccountsUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i26.GetAccountByIdUseCase>(
        () => _i26.GetAccountByIdUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i27.UpdateAccountBalanceUseCase>(
        () => _i27.UpdateAccountBalanceUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i28.UpdateAccountUseCase>(
        () => _i28.UpdateAccountUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i29.WatchAccountsUseCase>(
        () => _i29.WatchAccountsUseCase(gh<_i21.AccountRepository>()));
    gh.lazySingleton<_i30.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i15.DioClient>()));
    gh.lazySingleton<_i31.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i15.DioClient>()));
    gh.lazySingleton<_i32.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i15.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i33.TransactionLocalDataSource>(
        () => _i33.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i34.AnalyticsLocalDataSource>(
        () => _i34.AnalyticsLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i35.ReconciliationLocalDataSource>(
        () => _i35.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i36.BudgetLocalDataSource>(
        () => _i36.BudgetLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i37.AnalyticsRepository>(() =>
        _i38.AnalyticsRepositoryImpl(gh<_i34.AnalyticsLocalDataSource>()));
    gh.lazySingleton<_i39.CategoryRepository>(
        () => _i40.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i41.VaultLocalDataSource>(
        () => _i41.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i42.HealthCardLocalDataSource>(
        () => _i42.HealthCardLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i43.GetExchangeRatesUseCase>(
        () => _i43.GetExchangeRatesUseCase(gh<_i13.ExchangeRateRepository>()));
    gh.lazySingleton<_i44.VaultRepository>(
        () => _i45.VaultRepositoryImpl(gh<_i41.VaultLocalDataSource>()));
    gh.lazySingleton<_i46.AllocateVaultUseCase>(
        () => _i46.AllocateVaultUseCase(gh<_i44.VaultRepository>()));
    gh.lazySingleton<_i47.CreateVaultUseCase>(
        () => _i47.CreateVaultUseCase(gh<_i44.VaultRepository>()));
    gh.lazySingleton<_i48.DeleteVaultUseCase>(
        () => _i48.DeleteVaultUseCase(gh<_i44.VaultRepository>()));
    gh.lazySingleton<_i49.WatchVaultsByAccountUseCase>(
        () => _i49.WatchVaultsByAccountUseCase(gh<_i44.VaultRepository>()));
    gh.lazySingleton<_i50.WithdrawVaultUseCase>(
        () => _i50.WithdrawVaultUseCase(gh<_i44.VaultRepository>()));
    gh.lazySingleton<_i51.ApproveDraftTransactionUseCase>(() =>
        _i51.ApproveDraftTransactionUseCase(
            gh<_i19.DraftTransactionRepository>()));
    gh.lazySingleton<_i52.DismissDraftTransactionUseCase>(() =>
        _i52.DismissDraftTransactionUseCase(
            gh<_i19.DraftTransactionRepository>()));
    gh.lazySingleton<_i53.SaveParsedDraftUseCase>(() =>
        _i53.SaveParsedDraftUseCase(gh<_i19.DraftTransactionRepository>()));
    gh.lazySingleton<_i54.WatchPendingDraftsUseCase>(() =>
        _i54.WatchPendingDraftsUseCase(gh<_i19.DraftTransactionRepository>()));
    gh.lazySingleton<_i30.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i30.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i55.TransactionRepository>(() =>
        _i56.TransactionRepositoryImpl(gh<_i33.TransactionLocalDataSource>()));
    gh.lazySingleton<_i57.BudgetRepository>(
        () => _i58.BudgetRepositoryImpl(gh<_i36.BudgetLocalDataSource>()));
    gh.lazySingleton<_i59.AuthRepository>(() => syncModule.authRepository(
          gh<_i31.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i60.VaultBloc>(() => _i60.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i49.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i29.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i47.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i46.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i50.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i48.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i61.ConvertCurrencyUseCase>(
        () => _i61.ConvertCurrencyUseCase(gh<_i13.ExchangeRateRepository>()));
    gh.lazySingleton<_i62.CurrencyBloc>(() => _i62.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i43.GetExchangeRatesUseCase>()));
    gh.factory<_i63.NotificationParserBloc>(() => _i63.NotificationParserBloc(
          watchPendingDraftsUseCase: gh<_i54.WatchPendingDraftsUseCase>(),
          saveParsedDraftUseCase: gh<_i53.SaveParsedDraftUseCase>(),
          approveDraftTransactionUseCase:
              gh<_i51.ApproveDraftTransactionUseCase>(),
          dismissDraftTransactionUseCase:
              gh<_i52.DismissDraftTransactionUseCase>(),
          channelBridge: gh<_i16.NotificationListenerGateway>(),
        ));
    gh.lazySingleton<_i64.SyncRepository>(() => syncModule.syncRepository(
          gh<_i30.SyncPushService>(),
          gh<_i30.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i65.TransactionSyncableRepository>(() =>
        _i66.TransactionSyncableRepositoryImpl(
            gh<_i33.TransactionLocalDataSource>()));
    gh.lazySingleton<_i67.DebtRepository>(
        () => _i68.DebtRepositoryImpl(gh<_i18.DebtLocalDataSource>()));
    gh.lazySingleton<_i69.GetFinancialVelocityUseCase>(
        () => _i69.GetFinancialVelocityUseCase(gh<_i37.AnalyticsRepository>()));
    gh.lazySingleton<_i70.WatchCategoryBreakdownUseCase>(() =>
        _i70.WatchCategoryBreakdownUseCase(gh<_i37.AnalyticsRepository>()));
    gh.lazySingleton<_i71.HealthCardRepository>(() =>
        _i72.HealthCardRepositoryImpl(gh<_i42.HealthCardLocalDataSource>()));
    gh.lazySingleton<_i73.ReconciliationAdjustmentPipeline>(
        () => _i73.ReconciliationAdjustmentPipeline(
              gh<_i35.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i74.CreateTransactionUseCase>(
        () => _i74.CreateTransactionUseCase(gh<_i55.TransactionRepository>()));
    gh.lazySingleton<_i75.DeleteTransactionUseCase>(
        () => _i75.DeleteTransactionUseCase(gh<_i55.TransactionRepository>()));
    gh.lazySingleton<_i76.WatchRecentTransactionsUseCase>(() =>
        _i76.WatchRecentTransactionsUseCase(gh<_i55.TransactionRepository>()));
    gh.lazySingleton<_i77.CreateSplitBillUseCase>(
        () => _i77.CreateSplitBillUseCase(gh<_i67.DebtRepository>()));
    gh.lazySingleton<_i78.WatchActiveDebtsUseCase>(
        () => _i78.WatchActiveDebtsUseCase(gh<_i67.DebtRepository>()));
    gh.lazySingleton<_i79.RevertSettlementUseCase>(
        () => _i79.RevertSettlementUseCase(gh<_i67.DebtRepository>()));
    gh.lazySingleton<_i80.SettleDebtUseCase>(
        () => _i80.SettleDebtUseCase(gh<_i67.DebtRepository>()));
    gh.lazySingleton<_i81.CreateCategoryUseCase>(
        () => _i81.CreateCategoryUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i82.DeleteCategoryUseCase>(
        () => _i82.DeleteCategoryUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i83.GetCategoriesUseCase>(
        () => _i83.GetCategoriesUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i84.GetCategoryByIdUseCase>(
        () => _i84.GetCategoryByIdUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i85.UpdateCategoryUseCase>(
        () => _i85.UpdateCategoryUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i86.WatchCategoriesByBudgetUseCase>(() =>
        _i86.WatchCategoriesByBudgetUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i87.WatchCategoriesUseCase>(
        () => _i87.WatchCategoriesUseCase(gh<_i39.CategoryRepository>()));
    gh.lazySingleton<_i88.WatchExecutiveHealthUseCase>(
        () => _i88.WatchExecutiveHealthUseCase(
              gh<_i71.HealthCardRepository>(),
              gh<_i10.ComputeExecutiveHealthUseCase>(),
            ));
    gh.lazySingleton<_i89.CalculateRollingBudgetUseCase>(
        () => _i89.CalculateRollingBudgetUseCase(gh<_i57.BudgetRepository>()));
    gh.lazySingleton<_i90.GetDailySafeToSpendUseCase>(
        () => _i90.GetDailySafeToSpendUseCase(gh<_i57.BudgetRepository>()));
    gh.lazySingleton<_i91.UpsertBudgetUseCase>(
        () => _i91.UpsertBudgetUseCase(gh<_i57.BudgetRepository>()));
    gh.lazySingleton<_i92.WatchBudgetsByPeriodUseCase>(
        () => _i92.WatchBudgetsByPeriodUseCase(gh<_i57.BudgetRepository>()));
    gh.lazySingleton<_i93.StashImpulseFundUseCase>(
        () => _i93.StashImpulseFundUseCase(
              gh<_i21.AccountRepository>(),
              gh<_i55.TransactionRepository>(),
              gh<_i39.CategoryRepository>(),
            ));
    gh.lazySingleton<_i94.ReconciliationRepository>(
        () => _i95.ReconciliationRepositoryImpl(
              gh<_i73.ReconciliationAdjustmentPipeline>(),
              gh<_i35.ReconciliationLocalDataSource>(),
            ));
    gh.factory<_i96.HealthCardBloc>(() => _i96.HealthCardBloc(
        watchExecutiveHealthUseCase: gh<_i88.WatchExecutiveHealthUseCase>()));
    gh.lazySingleton<_i97.TransactionBloc>(() => _i97.TransactionBloc(
          createTransactionUseCase: gh<_i74.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i76.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i75.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i98.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i59.AuthRepository>()));
    gh.factory<_i99.OverviewBloc>(() => _i99.OverviewBloc(
          watchAccountsUseCase: gh<_i29.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i76.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i93.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i44.VaultRepository>(),
        ));
    gh.factory<_i100.DebtBloc>(() => _i100.DebtBloc(
          watchActiveDebtsUseCase: gh<_i78.WatchActiveDebtsUseCase>(),
          createSplitBillUseCase: gh<_i77.CreateSplitBillUseCase>(),
          settleDebtUseCase: gh<_i80.SettleDebtUseCase>(),
          revertSettlementUseCase: gh<_i79.RevertSettlementUseCase>(),
        ));
    gh.lazySingleton<_i101.ReconcileAccountBalanceUseCase>(() =>
        _i101.ReconcileAccountBalanceUseCase(
            gh<_i94.ReconciliationRepository>()));
    gh.lazySingleton<_i102.WatchReconciliationLogsUseCase>(() =>
        _i102.WatchReconciliationLogsUseCase(
            gh<_i94.ReconciliationRepository>()));
    gh.factory<_i103.AnalyticsBloc>(() => _i103.AnalyticsBloc(
        watchCategoryBreakdownUseCase:
            gh<_i70.WatchCategoryBreakdownUseCase>()));
    gh.lazySingleton<_i104.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i64.SyncRepository>()));
    gh.lazySingleton<_i105.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i64.SyncRepository>()));
    gh.lazySingleton<_i106.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i64.SyncRepository>()));
    gh.factory<_i107.BudgetBloc>(() => _i107.BudgetBloc(
          watchBudgetsByPeriodUseCase: gh<_i92.WatchBudgetsByPeriodUseCase>(),
          upsertBudgetUseCase: gh<_i91.UpsertBudgetUseCase>(),
          calculateRollingBudgetUseCase:
              gh<_i89.CalculateRollingBudgetUseCase>(),
          getDailySafeToSpendUseCase: gh<_i90.GetDailySafeToSpendUseCase>(),
        ));
    gh.lazySingleton<_i108.SyncBloc>(() => syncModule.syncBloc(
          gh<_i104.PushMutationsUseCase>(),
          gh<_i105.PullDeltaUseCase>(),
          gh<_i106.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i109.ReconciliationBloc>(() => _i109.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i101.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i110.SyncModule {}
