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
    as _i18;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i17;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i19;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i20;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i22;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i21;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i23;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i24;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i25;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i27;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i46;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i68;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i34;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i33;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i57;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i58;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i59;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i60;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i61;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i62;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i63;
import '../../features/debt/data/repositories/debt_repository_impl.dart'
    as _i16;
import '../../features/debt/domain/repositories/debt_repository.dart' as _i15;
import '../../features/debt/domain/usecases/create_split_bill_usecase.dart'
    as _i29;
import '../../features/debt/domain/usecases/watch_active_debts_usecase.dart'
    as _i30;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i64;
import '../../features/navigation/presentation/bloc/overview_bloc.dart' as _i69;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i32;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i28;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i66;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i53;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i65;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i70;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i71;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i76;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i26;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i50;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i73;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i72;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i74;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i75;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i31;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i13;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i52;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i45;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i12;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i51;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i44;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i48;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i54;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i55;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i36;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i56;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i49;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i67;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i35;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i38;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i37;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i39;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i40;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i41;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i42;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i43;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i47;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i10;
import '../network/dio_client.dart' as _i14;
import '../network/interceptors/sync_security_interceptor.dart' as _i11;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i77;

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
    gh.lazySingleton<_i15.DebtRepository>(
        () => _i16.DebtRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i17.AccountRepository>(
        () => _i18.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i19.CreateAccountUseCase>(
        () => _i19.CreateAccountUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i20.DeleteAccountUseCase>(
        () => _i20.DeleteAccountUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i21.GetAccountsUseCase>(
        () => _i21.GetAccountsUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i22.GetAccountByIdUseCase>(
        () => _i22.GetAccountByIdUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i23.UpdateAccountBalanceUseCase>(
        () => _i23.UpdateAccountBalanceUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i24.UpdateAccountUseCase>(
        () => _i24.UpdateAccountUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i25.WatchAccountsUseCase>(
        () => _i25.WatchAccountsUseCase(gh<_i17.AccountRepository>()));
    gh.lazySingleton<_i26.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i27.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i28.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i29.CreateSplitBillUseCase>(
        () => _i29.CreateSplitBillUseCase(gh<_i15.DebtRepository>()));
    gh.lazySingleton<_i30.WatchActiveDebtsUseCase>(
        () => _i30.WatchActiveDebtsUseCase(gh<_i15.DebtRepository>()));
    gh.lazySingleton<_i31.TransactionLocalDataSource>(
        () => _i31.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i32.ReconciliationLocalDataSource>(
        () => _i32.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i33.CategoryRepository>(
        () => _i34.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i35.VaultLocalDataSource>(
        () => _i35.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i36.GetExchangeRatesUseCase>(
        () => _i36.GetExchangeRatesUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i37.VaultRepository>(
        () => _i38.VaultRepositoryImpl(gh<_i35.VaultLocalDataSource>()));
    gh.lazySingleton<_i39.AllocateVaultUseCase>(
        () => _i39.AllocateVaultUseCase(gh<_i37.VaultRepository>()));
    gh.lazySingleton<_i40.CreateVaultUseCase>(
        () => _i40.CreateVaultUseCase(gh<_i37.VaultRepository>()));
    gh.lazySingleton<_i41.DeleteVaultUseCase>(
        () => _i41.DeleteVaultUseCase(gh<_i37.VaultRepository>()));
    gh.lazySingleton<_i42.WatchVaultsByAccountUseCase>(
        () => _i42.WatchVaultsByAccountUseCase(gh<_i37.VaultRepository>()));
    gh.lazySingleton<_i43.WithdrawVaultUseCase>(
        () => _i43.WithdrawVaultUseCase(gh<_i37.VaultRepository>()));
    gh.lazySingleton<_i26.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i26.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i44.TransactionRepository>(() =>
        _i45.TransactionRepositoryImpl(gh<_i31.TransactionLocalDataSource>()));
    gh.lazySingleton<_i46.AuthRepository>(() => syncModule.authRepository(
          gh<_i27.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i47.VaultBloc>(() => _i47.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i42.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i25.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i40.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i39.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i43.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i41.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i48.ConvertCurrencyUseCase>(
        () => _i48.ConvertCurrencyUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i49.CurrencyBloc>(() => _i49.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i36.GetExchangeRatesUseCase>()));
    gh.lazySingleton<_i50.SyncRepository>(() => syncModule.syncRepository(
          gh<_i26.SyncPushService>(),
          gh<_i26.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i51.TransactionSyncableRepository>(() =>
        _i52.TransactionSyncableRepositoryImpl(
            gh<_i31.TransactionLocalDataSource>()));
    gh.lazySingleton<_i53.ReconciliationAdjustmentPipeline>(
        () => _i53.ReconciliationAdjustmentPipeline(
              gh<_i32.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i54.CreateTransactionUseCase>(
        () => _i54.CreateTransactionUseCase(gh<_i44.TransactionRepository>()));
    gh.lazySingleton<_i55.DeleteTransactionUseCase>(
        () => _i55.DeleteTransactionUseCase(gh<_i44.TransactionRepository>()));
    gh.lazySingleton<_i56.WatchRecentTransactionsUseCase>(() =>
        _i56.WatchRecentTransactionsUseCase(gh<_i44.TransactionRepository>()));
    gh.lazySingleton<_i57.CreateCategoryUseCase>(
        () => _i57.CreateCategoryUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i58.DeleteCategoryUseCase>(
        () => _i58.DeleteCategoryUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i59.GetCategoriesUseCase>(
        () => _i59.GetCategoriesUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i60.GetCategoryByIdUseCase>(
        () => _i60.GetCategoryByIdUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i61.UpdateCategoryUseCase>(
        () => _i61.UpdateCategoryUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i62.WatchCategoriesByBudgetUseCase>(() =>
        _i62.WatchCategoriesByBudgetUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i63.WatchCategoriesUseCase>(
        () => _i63.WatchCategoriesUseCase(gh<_i33.CategoryRepository>()));
    gh.lazySingleton<_i64.StashImpulseFundUseCase>(
        () => _i64.StashImpulseFundUseCase(
              gh<_i17.AccountRepository>(),
              gh<_i44.TransactionRepository>(),
              gh<_i33.CategoryRepository>(),
            ));
    gh.lazySingleton<_i65.ReconciliationRepository>(
        () => _i66.ReconciliationRepositoryImpl(
              gh<_i53.ReconciliationAdjustmentPipeline>(),
              gh<_i32.ReconciliationLocalDataSource>(),
            ));
    gh.lazySingleton<_i67.TransactionBloc>(() => _i67.TransactionBloc(
          createTransactionUseCase: gh<_i54.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i56.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i55.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i68.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i46.AuthRepository>()));
    gh.factory<_i69.OverviewBloc>(() => _i69.OverviewBloc(
          watchAccountsUseCase: gh<_i25.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i56.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i64.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i37.VaultRepository>(),
        ));
    gh.lazySingleton<_i70.ReconcileAccountBalanceUseCase>(() =>
        _i70.ReconcileAccountBalanceUseCase(
            gh<_i65.ReconciliationRepository>()));
    gh.lazySingleton<_i71.WatchReconciliationLogsUseCase>(() =>
        _i71.WatchReconciliationLogsUseCase(
            gh<_i65.ReconciliationRepository>()));
    gh.lazySingleton<_i72.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i50.SyncRepository>()));
    gh.lazySingleton<_i73.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i50.SyncRepository>()));
    gh.lazySingleton<_i74.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i50.SyncRepository>()));
    gh.lazySingleton<_i75.SyncBloc>(() => syncModule.syncBloc(
          gh<_i72.PushMutationsUseCase>(),
          gh<_i73.PullDeltaUseCase>(),
          gh<_i74.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i76.ReconciliationBloc>(() => _i76.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i70.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i77.SyncModule {}
