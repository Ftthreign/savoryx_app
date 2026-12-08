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
    as _i16;
import '../../features/account/domain/repositories/account_repository.dart'
    as _i15;
import '../../features/account/domain/usecases/create_account_usecase.dart'
    as _i17;
import '../../features/account/domain/usecases/delete_account_usecase.dart'
    as _i18;
import '../../features/account/domain/usecases/get_account_by_id_usecase.dart'
    as _i20;
import '../../features/account/domain/usecases/get_accounts_usecase.dart'
    as _i19;
import '../../features/account/domain/usecases/update_account_balance_usecase.dart'
    as _i21;
import '../../features/account/domain/usecases/update_account_usecase.dart'
    as _i22;
import '../../features/account/domain/usecases/watch_accounts_usecase.dart'
    as _i23;
import '../../features/auth/data/datasources/auth_remote_datasource.dart'
    as _i25;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i42;
import '../../features/auth/domain/usecases/register_device_usecase.dart'
    as _i64;
import '../../features/category/data/repositories/category_repository_impl.dart'
    as _i30;
import '../../features/category/domain/repositories/category_repository.dart'
    as _i29;
import '../../features/category/domain/usecases/create_category_usecase.dart'
    as _i53;
import '../../features/category/domain/usecases/delete_category_usecase.dart'
    as _i54;
import '../../features/category/domain/usecases/get_categories_usecase.dart'
    as _i55;
import '../../features/category/domain/usecases/get_category_by_id_usecase.dart'
    as _i56;
import '../../features/category/domain/usecases/update_category_usecase.dart'
    as _i57;
import '../../features/category/domain/usecases/watch_categories_by_budget_usecase.dart'
    as _i58;
import '../../features/category/domain/usecases/watch_categories_usecase.dart'
    as _i59;
import '../../features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart'
    as _i8;
import '../../features/navigation/domain/usecases/stash_impulse_fund_usecase.dart'
    as _i60;
import '../../features/navigation/presentation/bloc/overview_bloc.dart' as _i65;
import '../../features/reconciliation/data/datasources/reconciliation_local_datasource.dart'
    as _i28;
import '../../features/reconciliation/data/datasources/reconciliation_remote_datasource.dart'
    as _i26;
import '../../features/reconciliation/data/repositories/reconciliation_repository_impl.dart'
    as _i62;
import '../../features/reconciliation/data/services/reconciliation_adjustment_pipeline.dart'
    as _i49;
import '../../features/reconciliation/domain/repositories/reconciliation_repository.dart'
    as _i61;
import '../../features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart'
    as _i66;
import '../../features/reconciliation/domain/usecases/watch_reconciliation_logs_usecase.dart'
    as _i67;
import '../../features/reconciliation/presentation/bloc/reconciliation_bloc.dart'
    as _i72;
import '../../features/settings/presentation/bloc/theme_cubit.dart' as _i9;
import '../../features/sync/data/datasources/connectivity_sync_listener.dart'
    as _i7;
import '../../features/sync/data/datasources/sync_local_datasource.dart' as _i6;
import '../../features/sync/data/datasources/sync_remote_datasource.dart'
    as _i24;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i46;
import '../../features/sync/domain/usecases/pull_delta_usecase.dart' as _i69;
import '../../features/sync/domain/usecases/push_mutations_usecase.dart'
    as _i68;
import '../../features/sync/domain/usecases/watch_pending_outbox_usecase.dart'
    as _i70;
import '../../features/sync/presentation/bloc/sync_bloc.dart' as _i71;
import '../../features/transaction/data/datasources/transaction_local_datasource.dart'
    as _i27;
import '../../features/transaction/data/repositories/exchange_rate_repository_impl.dart'
    as _i13;
import '../../features/transaction/data/repositories/syncable_repository_impl.dart'
    as _i48;
import '../../features/transaction/data/repositories/transaction_repository_impl.dart'
    as _i41;
import '../../features/transaction/domain/repositories/exchange_rate_repository.dart'
    as _i12;
import '../../features/transaction/domain/repositories/syncable_repository.dart'
    as _i47;
import '../../features/transaction/domain/repositories/transaction_repository.dart'
    as _i40;
import '../../features/transaction/domain/usecases/convert_currency_usecase.dart'
    as _i44;
import '../../features/transaction/domain/usecases/create_transaction_usecase.dart'
    as _i50;
import '../../features/transaction/domain/usecases/delete_transaction_usecase.dart'
    as _i51;
import '../../features/transaction/domain/usecases/get_exchange_rates_usecase.dart'
    as _i32;
import '../../features/transaction/domain/usecases/watch_recent_transactions_usecase.dart'
    as _i52;
import '../../features/transaction/presentation/bloc/currency_bloc.dart'
    as _i45;
import '../../features/transaction/presentation/bloc/transaction_bloc.dart'
    as _i63;
import '../../features/vault/data/datasources/vault_local_datasource.dart'
    as _i31;
import '../../features/vault/data/repositories/vault_repository_impl.dart'
    as _i34;
import '../../features/vault/domain/repositories/vault_repository.dart' as _i33;
import '../../features/vault/domain/usecases/allocate_vault_usecase.dart'
    as _i35;
import '../../features/vault/domain/usecases/create_vault_usecase.dart' as _i36;
import '../../features/vault/domain/usecases/delete_vault_usecase.dart' as _i37;
import '../../features/vault/domain/usecases/watch_vaults_by_account_usecase.dart'
    as _i38;
import '../../features/vault/domain/usecases/withdraw_vault_usecase.dart'
    as _i39;
import '../../features/vault/presentation/bloc/vault_bloc.dart' as _i43;
import '../database/app_database.dart' as _i3;
import '../database/daos/outbox_dao.dart' as _i10;
import '../network/dio_client.dart' as _i14;
import '../network/interceptors/sync_security_interceptor.dart' as _i11;
import '../security/device_credentials_storage.dart' as _i5;
import '../security/hmac_signer.dart' as _i4;
import 'injection_container.dart' as _i73;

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
    gh.lazySingleton<_i15.AccountRepository>(
        () => _i16.AccountRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i17.CreateAccountUseCase>(
        () => _i17.CreateAccountUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i18.DeleteAccountUseCase>(
        () => _i18.DeleteAccountUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i19.GetAccountsUseCase>(
        () => _i19.GetAccountsUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i20.GetAccountByIdUseCase>(
        () => _i20.GetAccountByIdUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i21.UpdateAccountBalanceUseCase>(
        () => _i21.UpdateAccountBalanceUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i22.UpdateAccountUseCase>(
        () => _i22.UpdateAccountUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i23.WatchAccountsUseCase>(
        () => _i23.WatchAccountsUseCase(gh<_i15.AccountRepository>()));
    gh.lazySingleton<_i24.SyncRemoteDataSource>(
        () => syncModule.syncRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i25.AuthRemoteDataSource>(
        () => syncModule.authRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i26.ReconciliationRemoteDataSource>(
        () => syncModule.reconciliationRemoteDataSource(gh<_i14.DioClient>()));
    gh.lazySingleton<_i7.ConnectivitySyncListener>(() => syncModule
        .connectivitySyncListener(gh<_i7.NetworkConnectivityMonitor>()));
    gh.lazySingleton<_i27.TransactionLocalDataSource>(
        () => _i27.TransactionLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i28.ReconciliationLocalDataSource>(
        () => _i28.ReconciliationLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i29.CategoryRepository>(
        () => _i30.CategoryRepositoryImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i31.VaultLocalDataSource>(
        () => _i31.VaultLocalDataSourceImpl(gh<_i3.AppDatabase>()));
    gh.lazySingleton<_i32.GetExchangeRatesUseCase>(
        () => _i32.GetExchangeRatesUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i33.VaultRepository>(
        () => _i34.VaultRepositoryImpl(gh<_i31.VaultLocalDataSource>()));
    gh.lazySingleton<_i35.AllocateVaultUseCase>(
        () => _i35.AllocateVaultUseCase(gh<_i33.VaultRepository>()));
    gh.lazySingleton<_i36.CreateVaultUseCase>(
        () => _i36.CreateVaultUseCase(gh<_i33.VaultRepository>()));
    gh.lazySingleton<_i37.DeleteVaultUseCase>(
        () => _i37.DeleteVaultUseCase(gh<_i33.VaultRepository>()));
    gh.lazySingleton<_i38.WatchVaultsByAccountUseCase>(
        () => _i38.WatchVaultsByAccountUseCase(gh<_i33.VaultRepository>()));
    gh.lazySingleton<_i39.WithdrawVaultUseCase>(
        () => _i39.WithdrawVaultUseCase(gh<_i33.VaultRepository>()));
    gh.lazySingleton<_i24.SyncPushService>(() => syncModule.syncPushService(
          gh<_i3.AppDatabase>(),
          gh<_i24.SyncRemoteDataSource>(),
        ));
    gh.lazySingleton<_i40.TransactionRepository>(() =>
        _i41.TransactionRepositoryImpl(gh<_i27.TransactionLocalDataSource>()));
    gh.lazySingleton<_i42.AuthRepository>(() => syncModule.authRepository(
          gh<_i25.AuthRemoteDataSource>(),
          gh<_i5.DeviceCredentialsStorage>(),
        ));
    gh.factory<_i43.VaultBloc>(() => _i43.VaultBloc(
          watchVaultsByAccountUseCase: gh<_i38.WatchVaultsByAccountUseCase>(),
          watchAccountsUseCase: gh<_i23.WatchAccountsUseCase>(),
          createVaultUseCase: gh<_i36.CreateVaultUseCase>(),
          allocateVaultUseCase: gh<_i35.AllocateVaultUseCase>(),
          withdrawVaultUseCase: gh<_i39.WithdrawVaultUseCase>(),
          deleteVaultUseCase: gh<_i37.DeleteVaultUseCase>(),
        ));
    gh.lazySingleton<_i44.ConvertCurrencyUseCase>(
        () => _i44.ConvertCurrencyUseCase(gh<_i12.ExchangeRateRepository>()));
    gh.lazySingleton<_i45.CurrencyBloc>(() => _i45.CurrencyBloc(
        getExchangeRatesUseCase: gh<_i32.GetExchangeRatesUseCase>()));
    gh.lazySingleton<_i46.SyncRepository>(() => syncModule.syncRepository(
          gh<_i24.SyncPushService>(),
          gh<_i24.SyncRemoteDataSource>(),
          gh<_i6.SyncLocalDataSource>(),
        ));
    gh.lazySingleton<_i47.TransactionSyncableRepository>(() =>
        _i48.TransactionSyncableRepositoryImpl(
            gh<_i27.TransactionLocalDataSource>()));
    gh.lazySingleton<_i49.ReconciliationAdjustmentPipeline>(
        () => _i49.ReconciliationAdjustmentPipeline(
              gh<_i28.ReconciliationLocalDataSource>(),
              gh<_i3.AppDatabase>(),
            ));
    gh.lazySingleton<_i50.CreateTransactionUseCase>(
        () => _i50.CreateTransactionUseCase(gh<_i40.TransactionRepository>()));
    gh.lazySingleton<_i51.DeleteTransactionUseCase>(
        () => _i51.DeleteTransactionUseCase(gh<_i40.TransactionRepository>()));
    gh.lazySingleton<_i52.WatchRecentTransactionsUseCase>(() =>
        _i52.WatchRecentTransactionsUseCase(gh<_i40.TransactionRepository>()));
    gh.lazySingleton<_i53.CreateCategoryUseCase>(
        () => _i53.CreateCategoryUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i54.DeleteCategoryUseCase>(
        () => _i54.DeleteCategoryUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i55.GetCategoriesUseCase>(
        () => _i55.GetCategoriesUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i56.GetCategoryByIdUseCase>(
        () => _i56.GetCategoryByIdUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i57.UpdateCategoryUseCase>(
        () => _i57.UpdateCategoryUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i58.WatchCategoriesByBudgetUseCase>(() =>
        _i58.WatchCategoriesByBudgetUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i59.WatchCategoriesUseCase>(
        () => _i59.WatchCategoriesUseCase(gh<_i29.CategoryRepository>()));
    gh.lazySingleton<_i60.StashImpulseFundUseCase>(
        () => _i60.StashImpulseFundUseCase(
              gh<_i15.AccountRepository>(),
              gh<_i40.TransactionRepository>(),
              gh<_i29.CategoryRepository>(),
            ));
    gh.lazySingleton<_i61.ReconciliationRepository>(
        () => _i62.ReconciliationRepositoryImpl(
              gh<_i49.ReconciliationAdjustmentPipeline>(),
              gh<_i28.ReconciliationLocalDataSource>(),
            ));
    gh.lazySingleton<_i63.TransactionBloc>(() => _i63.TransactionBloc(
          createTransactionUseCase: gh<_i50.CreateTransactionUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i52.WatchRecentTransactionsUseCase>(),
          deleteTransactionUseCase: gh<_i51.DeleteTransactionUseCase>(),
        ));
    gh.lazySingleton<_i64.RegisterDeviceUseCase>(
        () => syncModule.registerDeviceUseCase(gh<_i42.AuthRepository>()));
    gh.factory<_i65.OverviewBloc>(() => _i65.OverviewBloc(
          watchAccountsUseCase: gh<_i23.WatchAccountsUseCase>(),
          watchRecentTransactionsUseCase:
              gh<_i52.WatchRecentTransactionsUseCase>(),
          calculateSafeToSpendUseCase: gh<_i8.CalculateSafeToSpendUseCase>(),
          stashImpulseFundUseCase: gh<_i60.StashImpulseFundUseCase>(),
          vaultRepository: gh<_i33.VaultRepository>(),
        ));
    gh.lazySingleton<_i66.ReconcileAccountBalanceUseCase>(() =>
        _i66.ReconcileAccountBalanceUseCase(
            gh<_i61.ReconciliationRepository>()));
    gh.lazySingleton<_i67.WatchReconciliationLogsUseCase>(() =>
        _i67.WatchReconciliationLogsUseCase(
            gh<_i61.ReconciliationRepository>()));
    gh.lazySingleton<_i68.PushMutationsUseCase>(
        () => syncModule.pushMutationsUseCase(gh<_i46.SyncRepository>()));
    gh.lazySingleton<_i69.PullDeltaUseCase>(
        () => syncModule.pullDeltaUseCase(gh<_i46.SyncRepository>()));
    gh.lazySingleton<_i70.WatchPendingOutboxUseCase>(
        () => syncModule.watchPendingOutboxUseCase(gh<_i46.SyncRepository>()));
    gh.lazySingleton<_i71.SyncBloc>(() => syncModule.syncBloc(
          gh<_i68.PushMutationsUseCase>(),
          gh<_i69.PullDeltaUseCase>(),
          gh<_i70.WatchPendingOutboxUseCase>(),
          gh<_i7.ConnectivitySyncListener>(),
        ));
    gh.factory<_i72.ReconciliationBloc>(() => _i72.ReconciliationBloc(
        reconcileAccountBalanceUseCase:
            gh<_i66.ReconcileAccountBalanceUseCase>()));
    return this;
  }
}

class _$SyncModule extends _i73.SyncModule {}
