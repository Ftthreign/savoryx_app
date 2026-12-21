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
    as _i24;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i23;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i25;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i26;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i28;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i27;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i29;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i30;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i31;
import '../../features/analytics/data/datasources/analytics_local_datasource.dart'
    as _i36;
import '../../features/analytics/data/repositories/analytics_repository_impl.dart'
    as _i40;
import '../../features/analytics/domain/repositories/analytics_repository.dart'
    as _i39;
import '../../features/analytics/domain/usecases/get_financial_velocity_usecase.dart'
    as _i72;
import '../../features/analytics/domain/usecases/watch_category_breakdown_usecase.dart'
    as _i73;
import '../../features/analytics/presentation/bloc/analytics_bloc.dart'
    as _i106;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i33;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i62;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i101;
import '../../features/budget/data/datasources/budget_local_datasource.dart'
    as _i38;
import '../../features/budget/data/repositories/budget_repository_impl.dart'
    as _i61;
import '../../features/budget/domain/repositories/budget_repository.dart'
    as _i60;
import '../../features/budget/domain/usecases/calculate_rolling_budget_usecase.dart'
    as _i92;
import '../../features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart'
    as _i93;
import '../../features/budget/domain/usecases/upsert_budget_usecase.dart'
    as _i94;
import '../../features/budget/domain/usecases/watch_budgets_by_period_usecase.dart'
    as _i95;
import '../../features/budget/presentation/bloc/budget_bloc.dart' as _i110;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i42;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i41;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i84;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i85;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i86;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i87;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i88;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i89;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i90;
import '../../features/debt/data/datasources/debt_local_datasource.dart'
    as _i20;
import '../../features/debt/data/repositories/debt_repository_impl.dart'
    as _i71;
import '../../features/debt/domain/repositories/debt_repository.dart' as _i70;
import '../../features/debt/domain/usecases/create_split_bill_usecase.dart'
    as _i80;
import '../../features/debt/domain/usecases/revert_settlement_usecase.dart'
    as _i82;
import '../../features/debt/domain/usecases/settle_debt_usecase.dart' as _i83;
import '../../features/debt/domain/usecases/watch_active_debts_usecase.dart'
    as _i81;
import '../../features/debt/presentation/bloc/debt_bloc.dart' as _i103;
import '../../features/health_card/data/datasources/health_card_local_datasource.dart'
    as _i44;
import '../../features/health_card/data/datasources/report_export_engine.dart'
    as _i16;
import '../../features/health_card/data/repositories/health_card_repository_impl.dart'
    as _i75;
import '../../features/health_card/domain/repositories/health_card_repository.dart'
    as _i74;
import '../../features/health_card/domain/repositories/report_export_gateway.dart'
    as _i15;
import '../../features/health_card/domain/usecases/compute_executive_health_usecase.dart'
    as _i10;
import '../../features/health_card/domain/usecases/export_health_report_usecase.dart'
    as _i59;
import '../../features/health_card/domain/usecases/watch_executive_health_usecase.dart'
    as _i91;
import '../../features/health_card/presentation/bloc/health_card_bloc.dart'
    as _i99;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i96;
import '../../features/navigation/presentation/bloc/overview_bloc.dart'
    as _i102;
import '../../features/notification_parser/data/datasources/notification_channel_bridge.dart'
    as _i19;
import '../../features/notification_parser/data/repositories/draft_transaction_repository_impl.dart'
    as _i22;
import '../../features/notification_parser/domain/repositories/draft_transaction_repository.dart'
    as _i21;
import '../../features/notification_parser/domain/repositories/notification_listener_gateway.dart'
    as _i18;
import '../../features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart'
    as _i53;
import '../../features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart'
    as _i54;
import '../../features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart'
    as _i55;
import '../../features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart'
    as _i56;
import '../../features/notification_parser/presentation/bloc/notification_parser_bloc.dart'
    as _i66;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i37;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i34;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i98;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i76;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i97;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i104;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i105;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i112;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i32;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i67;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i108;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i107;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i109;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i111;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i35;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i14;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i69;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i58;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i13;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i68;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i57;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i64;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i77;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i78;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i45;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i79;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i65;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i100;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i43;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i47;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i46;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i48;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i49;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i50;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i51;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i52;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i63;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i11;
import '../network/dio_client.dart' as _i17;
import '../network/interceptors/sync_security_interceptor.dart' as _i12;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i113;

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
    gh.lazySingleton<_i15.ReportExportGateway>(
        () => const _i16.ReportExportEngine());
    gh.lazySingleton<_i17.DioClient>(() => syncModule.dioClient(
          gh<_i5.DeviceCredentialsStorage>(),
          gh<_i4.HmacSigner>(),
          gh<_i4.UtcTimekeeper>(),
          gh<_i12.SyncSecurityInterceptor>(),
        ));
    gh.lazySingleton<_i18.NotificationListenerGateway>(
        () => const _i19.NotificationChannelBridgeImpl());
    gh.lazySingleton<_i20.DebtLocalDataSource>(
        () => _i20.DebtLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i21.DraftTransactionRepository>(
        () => _i22.DraftTransactionRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i23.AccountRepository>(
        () => _i24.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i25.CreateAccountUseCase>(
        () => _i25.CreateAccountUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i26.DeleteAccountUseCase>(
        () => _i26.DeleteAccountUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i27.GetAccountsUseCase>(
        () => _i27.GetAccountsUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i28.GetAccountByIdUseCase>(
        () => _i28.GetAccountByIdUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i29.UpdateAccountBalanceUseCase>(
        () => _i29.UpdateAccountBalanceUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i30.UpdateAccountUseCase>(
        () => _i30.UpdateAccountUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i31.WatchAccountsUseCase>(
        () => _i31.WatchAccountsUseCase(gh<_i23.AccountRepository>()));
    gh.lazySingleton<_i32.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i17.DioClient>()));
    gh.lazySingleton<_i33.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i17.DioClient>()));
    gh.lazySingleton<_i34.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i17.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i35.TransactionLocalDataSource>(
        () => _i35.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i36.AnalyticsLocalDataSource>(
        () => _i36.AnalyticsLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i37.ReconciliationLocalDataSource>(
        () => _i37.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i38.BudgetLocalDataSource>(
        () => _i38.BudgetLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i39.AnalyticsRepository>(() =>
        _i40.AnalyticsRepositoryImpl(gh<_i36.AnalyticsLocalDataSource>()));
    gh.lazySingleton<_i41.CategoryRepository>(
        () => _i42.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i43.VaultLocalDataSource>(
        () => _i43.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i44.HealthCardLocalDataSource>(
        () => _i44.HealthCardLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i45.GetExchangeRatesUseCase>(
        () => _i45.GetExchangeRatesUseCase(gh<_i13.ExchangeRateRepository>()));
    gh.lazySingleton<_i46.VaultRepository>(
        () => _i47.VaultRepositoryImpl(gh<_i43.VaultLocalDataSource>()));
    gh.lazySingleton<_i48.AllocateVaultUseCase>(
        () => _i48.AllocateVaultUseCase(gh<_i46.VaultRepository>()));
    gh.lazySingleton<_i49.CreateVaultUseCase>(
        () => _i49.CreateVaultUseCase(gh<_i46.VaultRepository>()));
    gh.lazySingleton<_i50.DeleteVaultUseCase>(
        () => _i50.DeleteVaultUseCase(gh<_i46.VaultRepository>()));
    gh.lazySingleton<_i51.WatchVaultsByAccountUseCase>(
        () => _i51.WatchVaultsByAccountUseCase(gh<_i46.VaultRepository>()));
    gh.lazySingleton<_i52.WithdrawVaultUseCase>(
        () => _i52.WithdrawVaultUseCase(gh<_i46.VaultRepository>()));
    gh.lazySingleton<_i53.ApproveDraftTransactionUseCase>(() =>
        _i53.ApproveDraftTransactionUseCase(
            gh<_i21.DraftTransactionRepository>()));
    gh.lazySingleton<_i54.DismissDraftTransactionUseCase>(() =>
        _i54.DismissDraftTransactionUseCase(
            gh<_i21.DraftTransactionRepository>()));
    gh.lazySingleton<_i55.SaveParsedDraftUseCase>(() =>
        _i55.SaveParsedDraftUseCase(gh<_i21.DraftTransactionRepository>()));
    gh.lazySingleton<_i56.WatchPendingDraftsUseCase>(() =>
        _i56.WatchPendingDraftsUseCase(gh<_i21.DraftTransactionRepository>()));
    gh.lazySingleton<_i32.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i32.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i57.TransactionRepository>(() =>
        _i58.TransactionRepositoryImpl(gh<_i35.TransactionLocalDataSource>()));
    gh.lazySingleton<_i59.ExportHealthReportUseCase>(
        () => _i59.ExportHealthReportUseCase(gh<_i15.ReportExportGateway>()));
    gh.lazySingleton<_i60.BudgetRepository>(
        () => _i61.BudgetRepositoryImpl(gh<_i38.BudgetLocalDataSource>()));
    gh.lazySingleton<_i62.AuthRepository>(() => syncModule.authRepository(
          gh<_i33.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i63.VaultBloc>(() => _i63.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i51.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i31.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i49.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i48.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i52.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i50.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i64.ConvertCurrencyUseCase>(
        () => _i64.ConvertCurrencyUseCase(gh<_i13.ExchangeRateRepository>()));
    gh.lazySingleton<_i65.CurrencyBloc>(() => _i65.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i45.GetExchangeRatesUseCase>()));
    gh.factory<_i66.NotificationParserBloc>(() => _i66.NotificationParserBloc(
          watchPendingDraftsUseCase: gh<_i56.WatchPendingDraftsUseCase>(),
          saveParsedDraftUseCase: gh<_i55.SaveParsedDraftUseCase>(),
          approveDraftTransactionUseCase:
              gh<_i53.ApproveDraftTransactionUseCase>(),
          dismissDraftTransactionUseCase:
              gh<_i54.DismissDraftTransactionUseCase>(),
          channelBridge: gh<_i18.NotificationListenerGateway>(),
        ));
    gh.lazySingleton<_i67.SyncRepository>(() => syncModule.syncRepository(
          gh<_i32.SyncPushService>(),
          gh<_i32.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i68.TransactionSyncableRepository>(() =>
        _i69.TransactionSyncableRepositoryImpl(
            gh<_i35.TransactionLocalDataSource>()));
    gh.lazySingleton<_i70.DebtRepository>(
        () => _i71.DebtRepositoryImpl(gh<_i20.DebtLocalDataSource>()));
    gh.lazySingleton<_i72.GetFinancialVelocityUseCase>(
        () => _i72.GetFinancialVelocityUseCase(gh<_i39.AnalyticsRepository>()));
    gh.lazySingleton<_i73.WatchCategoryBreakdownUseCase>(() =>
        _i73.WatchCategoryBreakdownUseCase(gh<_i39.AnalyticsRepository>()));
    gh.lazySingleton<_i74.HealthCardRepository>(() =>
        _i75.HealthCardRepositoryImpl(gh<_i44.HealthCardLocalDataSource>()));
    gh.lazySingleton<_i76.ReconciliationAdjustmentPipeline>(
        () => _i76.ReconciliationAdjustmentPipeline(
              gh<_i37.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i77.CreateTransactionUseCase>(
        () => _i77.CreateTransactionUseCase(gh<_i57.TransactionRepository>()));
    gh.lazySingleton<_i78.DeleteTransactionUseCase>(
        () => _i78.DeleteTransactionUseCase(gh<_i57.TransactionRepository>()));
    gh.lazySingleton<_i79.WatchRecentTransactionsUseCase>(() =>
        _i79.WatchRecentTransactionsUseCase(gh<_i57.TransactionRepository>()));
    gh.lazySingleton<_i80.CreateSplitBillUseCase>(
        () => _i80.CreateSplitBillUseCase(gh<_i70.DebtRepository>()));
    gh.lazySingleton<_i81.WatchActiveDebtsUseCase>(
        () => _i81.WatchActiveDebtsUseCase(gh<_i70.DebtRepository>()));
    gh.lazySingleton<_i82.RevertSettlementUseCase>(
        () => _i82.RevertSettlementUseCase(gh<_i70.DebtRepository>()));
    gh.lazySingleton<_i83.SettleDebtUseCase>(
        () => _i83.SettleDebtUseCase(gh<_i70.DebtRepository>()));
    gh.lazySingleton<_i84.CreateCategoryUseCase>(
        () => _i84.CreateCategoryUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i85.DeleteCategoryUseCase>(
        () => _i85.DeleteCategoryUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i86.GetCategoriesUseCase>(
        () => _i86.GetCategoriesUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i87.GetCategoryByIdUseCase>(
        () => _i87.GetCategoryByIdUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i88.UpdateCategoryUseCase>(
        () => _i88.UpdateCategoryUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i89.WatchCategoriesByBudgetUseCase>(() =>
        _i89.WatchCategoriesByBudgetUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i90.WatchCategoriesUseCase>(
        () => _i90.WatchCategoriesUseCase(gh<_i41.CategoryRepository>()));
    gh.lazySingleton<_i91.WatchExecutiveHealthUseCase>(
        () => _i91.WatchExecutiveHealthUseCase(
              gh<_i74.HealthCardRepository>(),
              gh<_i10.ComputeExecutiveHealthUseCase>(),
            ));
    gh.lazySingleton<_i92.CalculateRollingBudgetUseCase>(
        () => _i92.CalculateRollingBudgetUseCase(gh<_i60.BudgetRepository>()));
    gh.lazySingleton<_i93.GetDailySafeToSpendUseCase>(
        () => _i93.GetDailySafeToSpendUseCase(gh<_i60.BudgetRepository>()));
    gh.lazySingleton<_i94.UpsertBudgetUseCase>(
        () => _i94.UpsertBudgetUseCase(gh<_i60.BudgetRepository>()));
    gh.lazySingleton<_i95.WatchBudgetsByPeriodUseCase>(
        () => _i95.WatchBudgetsByPeriodUseCase(gh<_i60.BudgetRepository>()));
    gh.lazySingleton<_i96.StashImpulseFundUseCase>(
        () => _i96.StashImpulseFundUseCase(
              gh<_i23.AccountRepository>(),
              gh<_i57.TransactionRepository>(),
              gh<_i41.CategoryRepository>(),
            ));
    gh.lazySingleton<_i97.ReconciliationRepository>(
        () => _i98.ReconciliationRepositoryImpl(
              gh<_i76.ReconciliationAdjustmentPipeline>(),
              gh<_i37.ReconciliationLocalDataSource>(),
            ));
    gh.factory<_i99.HealthCardBloc>(() => _i99.HealthCardBloc(
        watchExecutiveHealthUseCase: gh<_i91.WatchExecutiveHealthUseCase>()));
    gh.lazySingleton<_i100.TransactionBloc>(() => _i100.TransactionBloc(
          createTransactionUseCase: gh<_i77.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i79.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i78.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i101.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i62.AuthRepository>()));
    gh.factory<_i102.OverviewBloc>(() => _i102.OverviewBloc(
          watchAccountsUseCase: gh<_i31.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i79.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i96.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i46.VaultRepository>(),
        ));
    gh.factory<_i103.DebtBloc>(() => _i103.DebtBloc(
          watchActiveDebtsUseCase: gh<_i81.WatchActiveDebtsUseCase>(),
          createSplitBillUseCase: gh<_i80.CreateSplitBillUseCase>(),
          settleDebtUseCase: gh<_i83.SettleDebtUseCase>(),
          revertSettlementUseCase: gh<_i82.RevertSettlementUseCase>(),
        ));
    gh.lazySingleton<_i104.ReconcileAccountBalanceUseCase>(() =>
        _i104.ReconcileAccountBalanceUseCase(
            gh<_i97.ReconciliationRepository>()));
    gh.lazySingleton<_i105.WatchReconciliationLogsUseCase>(() =>
        _i105.WatchReconciliationLogsUseCase(
            gh<_i97.ReconciliationRepository>()));
    gh.factory<_i106.AnalyticsBloc>(() => _i106.AnalyticsBloc(
        watchCategoryBreakdownUseCase:
            gh<_i73.WatchCategoryBreakdownUseCase>()));
    gh.lazySingleton<_i107.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i67.SyncRepository>()));
    gh.lazySingleton<_i108.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i67.SyncRepository>()));
    gh.lazySingleton<_i109.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i67.SyncRepository>()));
    gh.factory<_i110.BudgetBloc>(() => _i110.BudgetBloc(
          watchBudgetsByPeriodUseCase: gh<_i95.WatchBudgetsByPeriodUseCase>(),
          upsertBudgetUseCase: gh<_i94.UpsertBudgetUseCase>(),
          calculateRollingBudgetUseCase:
              gh<_i92.CalculateRollingBudgetUseCase>(),
          getDailySafeToSpendUseCase: gh<_i93.GetDailySafeToSpendUseCase>(),
        ));
    gh.lazySingleton<_i111.SyncBloc>(() => syncModule.syncBloc(
          gh<_i107.PushMutationsUseCase>(),
          gh<_i108.PullDeltaUseCase>(),
          gh<_i109.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i112.ReconciliationBloc>(() => _i112.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i104.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i113.SyncModule {}
