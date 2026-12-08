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
    as _i21;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i20;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i22;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i23;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i25;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i24;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i26;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i27;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i28;
import '../../features/analytics/data/datasources/analytics_local_datasource.dart'
    as _i33;
import '../../features/analytics/data/repositories/analytics_repository_impl.dart'
    as _i37;
import '../../features/analytics/domain/repositories/analytics_repository.dart'
    as _i36;
import '../../features/analytics/domain/usecases/get_financial_velocity_usecase.dart'
    as _i67;
import '../../features/analytics/domain/usecases/watch_category_breakdown_usecase.dart'
    as _i68;
import '../../features/analytics/presentation/bloc/analytics_bloc.dart' as _i97;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i30;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i57;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i92;
import '../../features/budget/data/datasources/budget_local_datasource.dart'
    as _i35;
import '../../features/budget/data/repositories/budget_repository_impl.dart'
    as _i56;
import '../../features/budget/domain/repositories/budget_repository.dart'
    as _i55;
import '../../features/budget/domain/usecases/calculate_rolling_budget_usecase.dart'
    as _i84;
import '../../features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart'
    as _i85;
import '../../features/budget/domain/usecases/upsert_budget_usecase.dart'
    as _i86;
import '../../features/budget/domain/usecases/watch_budgets_by_period_usecase.dart'
    as _i87;
import '../../features/budget/presentation/bloc/budget_bloc.dart' as _i101;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i39;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i38;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i77;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i78;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i79;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i80;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i81;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i82;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i83;
import '../../features/debt/data/datasources/debt_local_datasource.dart'
    as _i17;
import '../../features/debt/data/repositories/debt_repository_impl.dart'
    as _i66;
import '../../features/debt/domain/repositories/debt_repository.dart' as _i65;
import '../../features/debt/domain/usecases/create_split_bill_usecase.dart'
    as _i73;
import '../../features/debt/domain/usecases/revert_settlement_usecase.dart'
    as _i75;
import '../../features/debt/domain/usecases/settle_debt_usecase.dart' as _i76;
import '../../features/debt/domain/usecases/watch_active_debts_usecase.dart'
    as _i74;
import '../../features/debt/presentation/bloc/debt_bloc.dart' as _i94;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i88;
import '../../features/navigation/presentation/bloc/overview_bloc.dart' as _i93;
import '../../features/notification_parser/data/datasources/notification_channel_bridge.dart'
    as _i16;
import '../../features/notification_parser/data/repositories/draft_transaction_repository_impl.dart'
    as _i19;
import '../../features/notification_parser/domain/repositories/draft_transaction_repository.dart'
    as _i18;
import '../../features/notification_parser/domain/repositories/notification_listener_gateway.dart'
    as _i15;
import '../../features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart'
    as _i49;
import '../../features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart'
    as _i50;
import '../../features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart'
    as _i51;
import '../../features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart'
    as _i52;
import '../../features/notification_parser/presentation/bloc/notification_parser_bloc.dart'
    as _i61;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i34;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i31;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i90;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i69;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i89;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i95;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i96;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i103;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i29;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i62;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i99;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i98;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i100;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i102;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i32;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i13;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i64;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i54;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i12;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i63;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i53;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i59;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i70;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i71;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i41;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i72;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i60;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i91;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i40;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i43;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i42;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i44;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i45;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i46;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i47;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i48;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i58;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i10;
import '../network/dio_client.dart' as _i14;
import '../network/interceptors/sync_security_interceptor.dart' as _i11;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i104;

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
    gh.lazySingleton<_i6.SyncLocalDataSource>(
        () => syncModule.syncLocalDataSource(
              gh<_i3.AppDatabase>(),
              gh<_i6.SyncCursorStorage>(),
            ));
    gh.lazySingleton<_i10.OutboxDao>(
        () => syncModule.outboxDao(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i11.SyncSecurityInterceptor>(
        () => syncModule.syncSecurityInterceptor(
              gh<_i5.DeviceCredentialsStorage>(),
              gh<_i4.HmacSigner>(),
              gh<_i4.UtcTimekeeper>(),
            ));
    gh.lazySingleton<_i12.ExchangeRateRepository>(() =>
        _i13.ExchangeRateRepositoryImpl.fromDatabase(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i14.DioClient>(() => syncModule.dioClient(
          gh<_i5.DeviceCredentialsStorage>(),
          gh<_i4.HmacSigner>(),
          gh<_i4.UtcTimekeeper>(),
          gh<_i11.SyncSecurityInterceptor>(),
        ));
    gh.lazySingleton<_i15.NotificationListenerGateway>(
        () => const _i16.NotificationChannelBridgeImpl());
    gh.lazySingleton<_i17.DebtLocalDataSource>(
        () => _i17.DebtLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i18.DraftTransactionRepository>(
        () => _i19.DraftTransactionRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i20.AccountRepository>(
        () => _i21.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i22.CreateAccountUseCase>(
        () => _i22.CreateAccountUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i23.DeleteAccountUseCase>(
        () => _i23.DeleteAccountUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i24.GetAccountsUseCase>(
        () => _i24.GetAccountsUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i25.GetAccountByIdUseCase>(
        () => _i25.GetAccountByIdUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i26.UpdateAccountBalanceUseCase>(
        () => _i26.UpdateAccountBalanceUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i27.UpdateAccountUseCase>(
        () => _i27.UpdateAccountUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i28.WatchAccountsUseCase>(
        () => _i28.WatchAccountsUseCase(gh<_i20.AccountRepository>()));
    gh.lazySingleton<_i29.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i30.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i31.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i32.TransactionLocalDataSource>(
        () => _i32.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i33.AnalyticsLocalDataSource>(
        () => _i33.AnalyticsLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i34.ReconciliationLocalDataSource>(
        () => _i34.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i35.BudgetLocalDataSource>(
        () => _i35.BudgetLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i36.AnalyticsRepository>(() =>
        _i37.AnalyticsRepositoryImpl(gh<_i33.AnalyticsLocalDataSource>()));
    gh.lazySingleton<_i38.CategoryRepository>(
        () => _i39.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i40.VaultLocalDataSource>(
        () => _i40.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i41.GetExchangeRatesUseCase>(
        () => _i41.GetExchangeRatesUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i42.VaultRepository>(
        () => _i43.VaultRepositoryImpl(gh<_i40.VaultLocalDataSource>()));
    gh.lazySingleton<_i44.AllocateVaultUseCase>(
        () => _i44.AllocateVaultUseCase(gh<_i42.VaultRepository>()));
    gh.lazySingleton<_i45.CreateVaultUseCase>(
        () => _i45.CreateVaultUseCase(gh<_i42.VaultRepository>()));
    gh.lazySingleton<_i46.DeleteVaultUseCase>(
        () => _i46.DeleteVaultUseCase(gh<_i42.VaultRepository>()));
    gh.lazySingleton<_i47.WatchVaultsByAccountUseCase>(
        () => _i47.WatchVaultsByAccountUseCase(gh<_i42.VaultRepository>()));
    gh.lazySingleton<_i48.WithdrawVaultUseCase>(
        () => _i48.WithdrawVaultUseCase(gh<_i42.VaultRepository>()));
    gh.lazySingleton<_i49.ApproveDraftTransactionUseCase>(() =>
        _i49.ApproveDraftTransactionUseCase(
            gh<_i18.DraftTransactionRepository>()));
    gh.lazySingleton<_i50.DismissDraftTransactionUseCase>(() =>
        _i50.DismissDraftTransactionUseCase(
            gh<_i18.DraftTransactionRepository>()));
    gh.lazySingleton<_i51.SaveParsedDraftUseCase>(() =>
        _i51.SaveParsedDraftUseCase(gh<_i18.DraftTransactionRepository>()));
    gh.lazySingleton<_i52.WatchPendingDraftsUseCase>(() =>
        _i52.WatchPendingDraftsUseCase(gh<_i18.DraftTransactionRepository>()));
    gh.lazySingleton<_i29.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i29.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i53.TransactionRepository>(() =>
        _i54.TransactionRepositoryImpl(gh<_i32.TransactionLocalDataSource>()));
    gh.lazySingleton<_i55.BudgetRepository>(
        () => _i56.BudgetRepositoryImpl(gh<_i35.BudgetLocalDataSource>()));
    gh.lazySingleton<_i57.AuthRepository>(() => syncModule.authRepository(
          gh<_i30.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i58.VaultBloc>(() => _i58.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i47.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i28.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i45.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i44.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i48.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i46.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i59.ConvertCurrencyUseCase>(
        () => _i59.ConvertCurrencyUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i60.CurrencyBloc>(() => _i60.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i41.GetExchangeRatesUseCase>()));
    gh.factory<_i61.NotificationParserBloc>(() => _i61.NotificationParserBloc(
          watchPendingDraftsUseCase: gh<_i52.WatchPendingDraftsUseCase>(),
          saveParsedDraftUseCase: gh<_i51.SaveParsedDraftUseCase>(),
          approveDraftTransactionUseCase:
              gh<_i49.ApproveDraftTransactionUseCase>(),
          dismissDraftTransactionUseCase:
              gh<_i50.DismissDraftTransactionUseCase>(),
          channelBridge: gh<_i15.NotificationListenerGateway>(),
        ));
    gh.lazySingleton<_i62.SyncRepository>(() => syncModule.syncRepository(
          gh<_i29.SyncPushService>(),
          gh<_i29.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i63.TransactionSyncableRepository>(() =>
        _i64.TransactionSyncableRepositoryImpl(
            gh<_i32.TransactionLocalDataSource>()));
    gh.lazySingleton<_i65.DebtRepository>(
        () => _i66.DebtRepositoryImpl(gh<_i17.DebtLocalDataSource>()));
    gh.lazySingleton<_i67.GetFinancialVelocityUseCase>(
        () => _i67.GetFinancialVelocityUseCase(gh<_i36.AnalyticsRepository>()));
    gh.lazySingleton<_i68.WatchCategoryBreakdownUseCase>(() =>
        _i68.WatchCategoryBreakdownUseCase(gh<_i36.AnalyticsRepository>()));
    gh.lazySingleton<_i69.ReconciliationAdjustmentPipeline>(
        () => _i69.ReconciliationAdjustmentPipeline(
              gh<_i34.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i70.CreateTransactionUseCase>(
        () => _i70.CreateTransactionUseCase(gh<_i53.TransactionRepository>()));
    gh.lazySingleton<_i71.DeleteTransactionUseCase>(
        () => _i71.DeleteTransactionUseCase(gh<_i53.TransactionRepository>()));
    gh.lazySingleton<_i72.WatchRecentTransactionsUseCase>(() =>
        _i72.WatchRecentTransactionsUseCase(gh<_i53.TransactionRepository>()));
    gh.lazySingleton<_i73.CreateSplitBillUseCase>(
        () => _i73.CreateSplitBillUseCase(gh<_i65.DebtRepository>()));
    gh.lazySingleton<_i74.WatchActiveDebtsUseCase>(
        () => _i74.WatchActiveDebtsUseCase(gh<_i65.DebtRepository>()));
    gh.lazySingleton<_i75.RevertSettlementUseCase>(
        () => _i75.RevertSettlementUseCase(gh<_i65.DebtRepository>()));
    gh.lazySingleton<_i76.SettleDebtUseCase>(
        () => _i76.SettleDebtUseCase(gh<_i65.DebtRepository>()));
    gh.lazySingleton<_i77.CreateCategoryUseCase>(
        () => _i77.CreateCategoryUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i78.DeleteCategoryUseCase>(
        () => _i78.DeleteCategoryUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i79.GetCategoriesUseCase>(
        () => _i79.GetCategoriesUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i80.GetCategoryByIdUseCase>(
        () => _i80.GetCategoryByIdUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i81.UpdateCategoryUseCase>(
        () => _i81.UpdateCategoryUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i82.WatchCategoriesByBudgetUseCase>(() =>
        _i82.WatchCategoriesByBudgetUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i83.WatchCategoriesUseCase>(
        () => _i83.WatchCategoriesUseCase(gh<_i38.CategoryRepository>()));
    gh.lazySingleton<_i84.CalculateRollingBudgetUseCase>(
        () => _i84.CalculateRollingBudgetUseCase(gh<_i55.BudgetRepository>()));
    gh.lazySingleton<_i85.GetDailySafeToSpendUseCase>(
        () => _i85.GetDailySafeToSpendUseCase(gh<_i55.BudgetRepository>()));
    gh.lazySingleton<_i86.UpsertBudgetUseCase>(
        () => _i86.UpsertBudgetUseCase(gh<_i55.BudgetRepository>()));
    gh.lazySingleton<_i87.WatchBudgetsByPeriodUseCase>(
        () => _i87.WatchBudgetsByPeriodUseCase(gh<_i55.BudgetRepository>()));
    gh.lazySingleton<_i88.StashImpulseFundUseCase>(
        () => _i88.StashImpulseFundUseCase(
              gh<_i20.AccountRepository>(),
              gh<_i53.TransactionRepository>(),
              gh<_i38.CategoryRepository>(),
            ));
    gh.lazySingleton<_i89.ReconciliationRepository>(
        () => _i90.ReconciliationRepositoryImpl(
              gh<_i69.ReconciliationAdjustmentPipeline>(),
              gh<_i34.ReconciliationLocalDataSource>(),
            ));
    gh.lazySingleton<_i91.TransactionBloc>(() => _i91.TransactionBloc(
          createTransactionUseCase: gh<_i70.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i72.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i71.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i92.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i57.AuthRepository>()));
    gh.factory<_i93.OverviewBloc>(() => _i93.OverviewBloc(
          watchAccountsUseCase: gh<_i28.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i72.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i88.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i42.VaultRepository>(),
        ));
    gh.factory<_i94.DebtBloc>(() => _i94.DebtBloc(
          watchActiveDebtsUseCase: gh<_i74.WatchActiveDebtsUseCase>(),
          createSplitBillUseCase: gh<_i73.CreateSplitBillUseCase>(),
          settleDebtUseCase: gh<_i76.SettleDebtUseCase>(),
          revertSettlementUseCase: gh<_i75.RevertSettlementUseCase>(),
        ));
    gh.lazySingleton<_i95.ReconcileAccountBalanceUseCase>(() =>
        _i95.ReconcileAccountBalanceUseCase(
            gh<_i89.ReconciliationRepository>()));
    gh.lazySingleton<_i96.WatchReconciliationLogsUseCase>(() =>
        _i96.WatchReconciliationLogsUseCase(
            gh<_i89.ReconciliationRepository>()));
    gh.factory<_i97.AnalyticsBloc>(() => _i97.AnalyticsBloc(
        watchCategoryBreakdownUseCase:
            gh<_i68.WatchCategoryBreakdownUseCase>()));
    gh.lazySingleton<_i98.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i62.SyncRepository>()));
    gh.lazySingleton<_i99.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i62.SyncRepository>()));
    gh.lazySingleton<_i100.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i62.SyncRepository>()));
    gh.factory<_i101.BudgetBloc>(() => _i101.BudgetBloc(
          watchBudgetsByPeriodUseCase: gh<_i87.WatchBudgetsByPeriodUseCase>(),
          upsertBudgetUseCase: gh<_i86.UpsertBudgetUseCase>(),
          calculateRollingBudgetUseCase:
              gh<_i84.CalculateRollingBudgetUseCase>(),
          getDailySafeToSpendUseCase: gh<_i85.GetDailySafeToSpendUseCase>(),
        ));
    gh.lazySingleton<_i102.SyncBloc>(() => syncModule.syncBloc(
          gh<_i98.PushMutationsUseCase>(),
          gh<_i99.PullDeltaUseCase>(),
          gh<_i100.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i103.ReconciliationBloc>(() => _i103.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i95.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i104.SyncModule {}
