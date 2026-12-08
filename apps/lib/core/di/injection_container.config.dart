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
    as _i20;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i19;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i21;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i22;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i24;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i23;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i25;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i26;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i27;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i29;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i53;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i86;
import '../../features/budget/data/datasources/budget_local_datasource.dart'
    as _i33;
import '../../features/budget/data/repositories/budget_repository_impl.dart'
    as _i52;
import '../../features/budget/domain/repositories/budget_repository.dart'
    as _i51;
import '../../features/budget/domain/usecases/calculate_rolling_budget_usecase.dart'
    as _i78;
import '../../features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart'
    as _i79;
import '../../features/budget/domain/usecases/upsert_budget_usecase.dart'
    as _i80;
import '../../features/budget/domain/usecases/watch_budgets_by_period_usecase.dart'
    as _i81;
import '../../features/budget/presentation/bloc/budget_bloc.dart' as _i94;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i35;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i34;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i71;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i72;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i73;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i74;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i75;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i76;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i77;
import '../../features/debt/data/datasources/debt_local_datasource.dart'
    as _i16;
import '../../features/debt/data/repositories/debt_repository_impl.dart'
    as _i61;
import '../../features/debt/domain/repositories/debt_repository.dart' as _i60;
import '../../features/debt/domain/usecases/create_split_bill_usecase.dart'
    as _i67;
import '../../features/debt/domain/usecases/revert_settlement_usecase.dart'
    as _i69;
import '../../features/debt/domain/usecases/settle_debt_usecase.dart' as _i70;
import '../../features/debt/domain/usecases/watch_active_debts_usecase.dart'
    as _i68;
import '../../features/debt/presentation/bloc/debt_bloc.dart' as _i88;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i82;
import '../../features/navigation/presentation/bloc/overview_bloc.dart' as _i87;
import '../../features/notification_parser/data/datasources/notification_channel_bridge.dart'
    as _i15;
import '../../features/notification_parser/data/repositories/draft_transaction_repository_impl.dart'
    as _i18;
import '../../features/notification_parser/domain/repositories/draft_transaction_repository.dart'
    as _i17;
import '../../features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart'
    as _i45;
import '../../features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart'
    as _i46;
import '../../features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart'
    as _i47;
import '../../features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart'
    as _i48;
import '../../features/notification_parser/presentation/bloc/notification_parser_bloc.dart'
    as _i62;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i32;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i30;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i84;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i63;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i83;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i89;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i90;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i96;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i28;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i57;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i92;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i91;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i93;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i95;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i31;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i13;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i59;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i50;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i12;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i58;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i49;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i55;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i64;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i65;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i37;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i66;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i56;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i85;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i36;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i39;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i38;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i40;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i41;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i42;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i43;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i44;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i54;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i10;
import '../network/dio_client.dart' as _i14;
import '../network/interceptors/sync_security_interceptor.dart' as _i11;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i97;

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
    gh.lazySingleton<_i15.NotificationChannelBridge>(
        () => const _i15.NotificationChannelBridgeImpl());
    gh.lazySingleton<_i16.DebtLocalDataSource>(
        () => _i16.DebtLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i17.DraftTransactionRepository>(
        () => _i18.DraftTransactionRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i19.AccountRepository>(
        () => _i20.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i21.CreateAccountUseCase>(
        () => _i21.CreateAccountUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i22.DeleteAccountUseCase>(
        () => _i22.DeleteAccountUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i23.GetAccountsUseCase>(
        () => _i23.GetAccountsUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i24.GetAccountByIdUseCase>(
        () => _i24.GetAccountByIdUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i25.UpdateAccountBalanceUseCase>(
        () => _i25.UpdateAccountBalanceUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i26.UpdateAccountUseCase>(
        () => _i26.UpdateAccountUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i27.WatchAccountsUseCase>(
        () => _i27.WatchAccountsUseCase(gh<_i19.AccountRepository>()));
    gh.lazySingleton<_i28.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i29.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i30.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i31.TransactionLocalDataSource>(
        () => _i31.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i32.ReconciliationLocalDataSource>(
        () => _i32.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i33.BudgetLocalDataSource>(
        () => _i33.BudgetLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i34.CategoryRepository>(
        () => _i35.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i36.VaultLocalDataSource>(
        () => _i36.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i37.GetExchangeRatesUseCase>(
        () => _i37.GetExchangeRatesUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i38.VaultRepository>(
        () => _i39.VaultRepositoryImpl(gh<_i36.VaultLocalDataSource>()));
    gh.lazySingleton<_i40.AllocateVaultUseCase>(
        () => _i40.AllocateVaultUseCase(gh<_i38.VaultRepository>()));
    gh.lazySingleton<_i41.CreateVaultUseCase>(
        () => _i41.CreateVaultUseCase(gh<_i38.VaultRepository>()));
    gh.lazySingleton<_i42.DeleteVaultUseCase>(
        () => _i42.DeleteVaultUseCase(gh<_i38.VaultRepository>()));
    gh.lazySingleton<_i43.WatchVaultsByAccountUseCase>(
        () => _i43.WatchVaultsByAccountUseCase(gh<_i38.VaultRepository>()));
    gh.lazySingleton<_i44.WithdrawVaultUseCase>(
        () => _i44.WithdrawVaultUseCase(gh<_i38.VaultRepository>()));
    gh.lazySingleton<_i45.ApproveDraftTransactionUseCase>(() =>
        _i45.ApproveDraftTransactionUseCase(
            gh<_i17.DraftTransactionRepository>()));
    gh.lazySingleton<_i46.DismissDraftTransactionUseCase>(() =>
        _i46.DismissDraftTransactionUseCase(
            gh<_i17.DraftTransactionRepository>()));
    gh.lazySingleton<_i47.SaveParsedDraftUseCase>(() =>
        _i47.SaveParsedDraftUseCase(gh<_i17.DraftTransactionRepository>()));
    gh.lazySingleton<_i48.WatchPendingDraftsUseCase>(() =>
        _i48.WatchPendingDraftsUseCase(gh<_i17.DraftTransactionRepository>()));
    gh.lazySingleton<_i28.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i28.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i49.TransactionRepository>(() =>
        _i50.TransactionRepositoryImpl(gh<_i31.TransactionLocalDataSource>()));
    gh.lazySingleton<_i51.BudgetRepository>(
        () => _i52.BudgetRepositoryImpl(gh<_i33.BudgetLocalDataSource>()));
    gh.lazySingleton<_i53.AuthRepository>(() => syncModule.authRepository(
          gh<_i29.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i54.VaultBloc>(() => _i54.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i43.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i27.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i41.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i40.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i44.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i42.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i55.ConvertCurrencyUseCase>(
        () => _i55.ConvertCurrencyUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i56.CurrencyBloc>(() => _i56.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i37.GetExchangeRatesUseCase>()));
    gh.lazySingleton<_i57.SyncRepository>(() => syncModule.syncRepository(
          gh<_i28.SyncPushService>(),
          gh<_i28.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i58.TransactionSyncableRepository>(() =>
        _i59.TransactionSyncableRepositoryImpl(
            gh<_i31.TransactionLocalDataSource>()));
    gh.lazySingleton<_i60.DebtRepository>(
        () => _i61.DebtRepositoryImpl(gh<_i16.DebtLocalDataSource>()));
    gh.factory<_i62.NotificationParserBloc>(() => _i62.NotificationParserBloc(
          watchPendingDraftsUseCase: gh<_i48.WatchPendingDraftsUseCase>(),
          saveParsedDraftUseCase: gh<_i47.SaveParsedDraftUseCase>(),
          approveDraftTransactionUseCase:
              gh<_i45.ApproveDraftTransactionUseCase>(),
          dismissDraftTransactionUseCase:
              gh<_i46.DismissDraftTransactionUseCase>(),
          channelBridge: gh<_i15.NotificationChannelBridge>(),
        ));
    gh.lazySingleton<_i63.ReconciliationAdjustmentPipeline>(
        () => _i63.ReconciliationAdjustmentPipeline(
              gh<_i32.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i64.CreateTransactionUseCase>(
        () => _i64.CreateTransactionUseCase(gh<_i49.TransactionRepository>()));
    gh.lazySingleton<_i65.DeleteTransactionUseCase>(
        () => _i65.DeleteTransactionUseCase(gh<_i49.TransactionRepository>()));
    gh.lazySingleton<_i66.WatchRecentTransactionsUseCase>(() =>
        _i66.WatchRecentTransactionsUseCase(gh<_i49.TransactionRepository>()));
    gh.lazySingleton<_i67.CreateSplitBillUseCase>(
        () => _i67.CreateSplitBillUseCase(gh<_i60.DebtRepository>()));
    gh.lazySingleton<_i68.WatchActiveDebtsUseCase>(
        () => _i68.WatchActiveDebtsUseCase(gh<_i60.DebtRepository>()));
    gh.lazySingleton<_i69.RevertSettlementUseCase>(
        () => _i69.RevertSettlementUseCase(gh<_i60.DebtRepository>()));
    gh.lazySingleton<_i70.SettleDebtUseCase>(
        () => _i70.SettleDebtUseCase(gh<_i60.DebtRepository>()));
    gh.lazySingleton<_i71.CreateCategoryUseCase>(
        () => _i71.CreateCategoryUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i72.DeleteCategoryUseCase>(
        () => _i72.DeleteCategoryUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i73.GetCategoriesUseCase>(
        () => _i73.GetCategoriesUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i74.GetCategoryByIdUseCase>(
        () => _i74.GetCategoryByIdUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i75.UpdateCategoryUseCase>(
        () => _i75.UpdateCategoryUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i76.WatchCategoriesByBudgetUseCase>(() =>
        _i76.WatchCategoriesByBudgetUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i77.WatchCategoriesUseCase>(
        () => _i77.WatchCategoriesUseCase(gh<_i34.CategoryRepository>()));
    gh.lazySingleton<_i78.CalculateRollingBudgetUseCase>(
        () => _i78.CalculateRollingBudgetUseCase(gh<_i51.BudgetRepository>()));
    gh.lazySingleton<_i79.GetDailySafeToSpendUseCase>(
        () => _i79.GetDailySafeToSpendUseCase(gh<_i51.BudgetRepository>()));
    gh.lazySingleton<_i80.UpsertBudgetUseCase>(
        () => _i80.UpsertBudgetUseCase(gh<_i51.BudgetRepository>()));
    gh.lazySingleton<_i81.WatchBudgetsByPeriodUseCase>(
        () => _i81.WatchBudgetsByPeriodUseCase(gh<_i51.BudgetRepository>()));
    gh.lazySingleton<_i82.StashImpulseFundUseCase>(
        () => _i82.StashImpulseFundUseCase(
              gh<_i19.AccountRepository>(),
              gh<_i49.TransactionRepository>(),
              gh<_i34.CategoryRepository>(),
            ));
    gh.lazySingleton<_i83.ReconciliationRepository>(
        () => _i84.ReconciliationRepositoryImpl(
              gh<_i63.ReconciliationAdjustmentPipeline>(),
              gh<_i32.ReconciliationLocalDataSource>(),
            ));
    gh.lazySingleton<_i85.TransactionBloc>(() => _i85.TransactionBloc(
          createTransactionUseCase: gh<_i64.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i66.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i65.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i86.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i53.AuthRepository>()));
    gh.factory<_i87.OverviewBloc>(() => _i87.OverviewBloc(
          watchAccountsUseCase: gh<_i27.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i66.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i82.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i38.VaultRepository>(),
        ));
    gh.factory<_i88.DebtBloc>(() => _i88.DebtBloc(
          watchActiveDebtsUseCase: gh<_i68.WatchActiveDebtsUseCase>(),
          createSplitBillUseCase: gh<_i67.CreateSplitBillUseCase>(),
          settleDebtUseCase: gh<_i70.SettleDebtUseCase>(),
          revertSettlementUseCase: gh<_i69.RevertSettlementUseCase>(),
        ));
    gh.lazySingleton<_i89.ReconcileAccountBalanceUseCase>(() =>
        _i89.ReconcileAccountBalanceUseCase(
            gh<_i83.ReconciliationRepository>()));
    gh.lazySingleton<_i90.WatchReconciliationLogsUseCase>(() =>
        _i90.WatchReconciliationLogsUseCase(
            gh<_i83.ReconciliationRepository>()));
    gh.lazySingleton<_i91.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i57.SyncRepository>()));
    gh.lazySingleton<_i92.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i57.SyncRepository>()));
    gh.lazySingleton<_i93.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i57.SyncRepository>()));
    gh.factory<_i94.BudgetBloc>(() => _i94.BudgetBloc(
          watchBudgetsByPeriodUseCase: gh<_i81.WatchBudgetsByPeriodUseCase>(),
          upsertBudgetUseCase: gh<_i80.UpsertBudgetUseCase>(),
          calculateRollingBudgetUseCase:
              gh<_i78.CalculateRollingBudgetUseCase>(),
          getDailySafeToSpendUseCase: gh<_i79.GetDailySafeToSpendUseCase>(),
        ));
    gh.lazySingleton<_i95.SyncBloc>(() => syncModule.syncBloc(
          gh<_i91.PushMutationsUseCase>(),
          gh<_i92.PullDeltaUseCase>(),
          gh<_i93.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i96.ReconciliationBloc>(() => _i96.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i89.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i97.SyncModule {}
