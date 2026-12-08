import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/app_theme.dart';
import 'package:savoryx/core/typography/font_manager.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/navigation/presentation/widgets/vaults_tab.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';
import 'package:savoryx/features/reconciliation/domain/repositories/reconciliation_repository.dart';
import 'package:savoryx/features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_bloc.dart';
import 'package:savoryx/features/reconciliation/presentation/screens/reconciliation_wizard_screen.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';
import 'package:savoryx/features/vault/domain/usecases/allocate_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/create_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/delete_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/watch_vaults_by_account_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/withdraw_vault_usecase.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_bloc.dart';

class _TestAccountRepo implements AccountRepository {
  _TestAccountRepo(this._accounts);
  final List<AccountEntity> _accounts;

  @override
  Stream<List<AccountEntity>> watchActiveAccounts() => Stream.value(_accounts);

  @override
  Future<List<AccountEntity>> getActiveAccounts() async => _accounts;

  @override
  Future<AccountEntity?> getAccountById(String id) async => null;

  @override
  Future<void> createAccount(AccountEntity account) async {}

  @override
  Future<void> updateAccount(AccountEntity account) async {}

  @override
  Future<void> updateBalance(String id, BigInt newBalance) async {}

  @override
  Future<void> deleteAccount(String id) async {}
}

class _TestVaultRepo implements VaultRepository {
  _TestVaultRepo(this._vaults);
  final List<VaultEntity> _vaults;

  @override
  Stream<List<VaultEntity>> watchAllActiveVaults() => Stream.value(_vaults);

  @override
  Stream<List<VaultEntity>> watchVaultsByAccount(String accountId) =>
      Stream.value(_vaults.where((v) => v.accountId == accountId).toList());

  @override
  Future<List<VaultEntity>> getVaultsByAccount(String accountId) async =>
      _vaults.where((v) => v.accountId == accountId).toList();

  @override
  Future<BigInt> getTotalBalanceByAccount(String accountId) async =>
      _vaults.fold<BigInt>(BigInt.zero, (s, v) => s + v.currentBalance);

  @override
  Future<VaultEntity> createVault(VaultEntity vault) async => vault;

  @override
  Future<VaultEntity> allocateToVault({
    required String vaultId,
    required BigInt amount,
  }) async =>
      _vaults.first;

  @override
  Future<VaultEntity> withdrawFromVault({
    required String vaultId,
    required BigInt amount,
  }) async =>
      _vaults.first;

  @override
  Future<void> deleteVault(String vaultId) async {}
}

class _TestReconciliationRepo implements ReconciliationRepository {
  @override
  Future<ReconciliationResultEntity> reconcileAccount({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) async {
    return ReconciliationResultEntity(
      logId: 'log-1',
      accountId: accountId,
      previousBalance: BigInt.from(2000000),
      physicalBalance: physicalBalance,
      difference: physicalBalance - BigInt.from(2000000),
      totalAllocatedVaults: BigInt.from(500000),
      isOverAllocated: false,
      reconciledAt: DateTime.utc(2026, 12, 1),
    );
  }

  @override
  Stream<List<ReconciliationLogEntity>> watchLogsByAccount(String accountId) =>
      const Stream.empty();
}

void main() {
  group('VaultsTab Integration Widget Tests (Task #68)', () {
    setUpAll(() {
      FontManager.useTestFallback = true;
    });

    setUp(() async {
      await getIt.reset();
      getIt.registerFactory<ReconciliationBloc>(
        () => ReconciliationBloc(
          reconcileAccountBalanceUseCase: ReconcileAccountBalanceUseCase(
            _TestReconciliationRepo(),
          ),
        ),
      );
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets(
      'displays reactive Safe-to-Spend, vault cards, and opens ReconciliationWizardScreen',
      (tester) async {
        final now = DateTime.utc(2026, 12, 1);
        final accounts = [
          AccountEntity(
            id: 'acc-1',
            name: 'Tabungan Audit',
            type: AccountType.bank,
            balance: 2000000,
            createdAt: now,
            updatedAt: now,
          ),
        ];
        final vaults = [
          VaultEntity(
            id: 'vault-1',
            accountId: 'acc-1',
            name: 'Dana Darurat',
            targetAmount: BigInt.from(5000000),
            currentBalance: BigInt.from(500000),
            createdAt: now,
            updatedAt: now,
          ),
        ];

        final accountRepo = _TestAccountRepo(accounts);
        final vaultRepo = _TestVaultRepo(vaults);
        final vaultBloc = VaultBloc(
          watchVaultsByAccountUseCase: WatchVaultsByAccountUseCase(vaultRepo),
          watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
          createVaultUseCase: CreateVaultUseCase(vaultRepo),
          allocateVaultUseCase: AllocateVaultUseCase(vaultRepo),
          withdrawVaultUseCase: WithdrawVaultUseCase(vaultRepo),
          deleteVaultUseCase: DeleteVaultUseCase(vaultRepo),
        );
        addTearDown(vaultBloc.close);

        final controller = StreamController<List<AccountEntity>>.broadcast();
        addTearDown(controller.close);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.clayLight(),
            home: Scaffold(
              body: VaultsTab(
                vaultBloc: vaultBloc,
                accountsStream: controller.stream,
              ),
            ),
          ),
        );

        controller.add(accounts);
        await tester.pumpAndSettle();

        expect(find.text('VIRTUAL VAULTS'), findsOneWidget);
        expect(find.text('Sinking Funds'), findsOneWidget);
        expect(find.text('Dana Darurat'), findsOneWidget);
        expect(find.text('Safe-to-Spend'), findsOneWidget);
        expect(find.text('Rp 1.500.000'), findsOneWidget);

        await tester.tap(find.text('Audit Saldo Fisik'));
        await tester.pumpAndSettle();

        expect(find.byType(ReconciliationWizardScreen), findsOneWidget);
      },
    );
  });
}
