import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/repositories/vault_repository.dart';
import 'package:savoryx/features/vault/domain/usecases/allocate_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/create_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/delete_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/watch_vaults_by_account_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/withdraw_vault_usecase.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_bloc.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_event.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_state.dart';

class _FakeAccountRepo implements AccountRepository {
  _FakeAccountRepo(this._accounts);

  final List<AccountEntity> _accounts;
  final _controller = StreamController<List<AccountEntity>>.broadcast();

  @override
  Stream<List<AccountEntity>> watchActiveAccounts() async* {
    yield List<AccountEntity>.from(_accounts);
    yield* _controller.stream;
  }

  @override
  Future<List<AccountEntity>> getActiveAccounts() async => _accounts;

  @override
  Future<AccountEntity?> getAccountById(String id) async {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<void> createAccount(AccountEntity account) async {}

  @override
  Future<void> updateAccount(AccountEntity account) async {}

  @override
  Future<void> updateBalance(String id, BigInt newBalance) async {}

  @override
  Future<void> deleteAccount(String id) async {}

  void dispose() => _controller.close();
}

class _FakeVaultRepo implements VaultRepository {
  _FakeVaultRepo({required this.accountBalance});

  final BigInt accountBalance;
  final List<VaultEntity> _vaults = [];
  final _controller = StreamController<List<VaultEntity>>.broadcast();

  @override
  Stream<List<VaultEntity>> watchAllActiveVaults() async* {
    yield List<VaultEntity>.from(_vaults);
    yield* _controller.stream;
  }

  @override
  Stream<List<VaultEntity>> watchVaultsByAccount(String accountId) async* {
    yield _vaults.where((v) => v.accountId == accountId).toList();
    yield* _controller.stream.map(
      (list) => list.where((v) => v.accountId == accountId).toList(),
    );
  }

  @override
  Future<List<VaultEntity>> getVaultsByAccount(String accountId) async =>
      _vaults.where((v) => v.accountId == accountId).toList();

  @override
  Future<BigInt> getTotalBalanceByAccount(String accountId) async =>
      _vaults.fold<BigInt>(BigInt.zero, (s, v) => s + v.currentBalance);

  @override
  Future<VaultEntity> createVault(VaultEntity vault) async {
    _vaults.add(vault);
    _controller.add(List<VaultEntity>.from(_vaults));
    return vault;
  }

  @override
  Future<VaultEntity> allocateToVault({
    required String vaultId,
    required BigInt amount,
  }) async {
    final idx = _vaults.indexWhere((v) => v.id == vaultId);
    if (idx == -1) {
      throw const DatabaseException('Vault not found', code: 'VAULT_NOT_FOUND');
    }
    final total = _vaults.fold<BigInt>(BigInt.zero, (s, v) => s + v.currentBalance);
    if (total + amount > accountBalance) {
      throw const ValidationException('Insufficient Safe-to-Spend balance');
    }
    final updated = _vaults[idx].copyWith(
      currentBalance: _vaults[idx].currentBalance + amount,
    );
    _vaults[idx] = updated;
    _controller.add(List<VaultEntity>.from(_vaults));
    return updated;
  }

  @override
  Future<VaultEntity> withdrawFromVault({
    required String vaultId,
    required BigInt amount,
  }) async {
    final idx = _vaults.indexWhere((v) => v.id == vaultId);
    if (idx == -1) {
      throw const DatabaseException('Vault not found', code: 'VAULT_NOT_FOUND');
    }
    if (_vaults[idx].isLocked) {
      throw const ValidationException('Vault is locked');
    }
    final updated = _vaults[idx].copyWith(
      currentBalance: _vaults[idx].currentBalance - amount,
    );
    _vaults[idx] = updated;
    _controller.add(List<VaultEntity>.from(_vaults));
    return updated;
  }

  @override
  Future<void> deleteVault(String vaultId) async {
    _vaults.removeWhere((v) => v.id == vaultId);
    _controller.add(List<VaultEntity>.from(_vaults));
  }

  void dispose() => _controller.close();
}

void main() {
  group('VaultBloc Unit Tests (Task #67)', () {
    final now = DateTime.utc(2026, 12, 1);
    late _FakeAccountRepo accountRepo;
    late _FakeVaultRepo vaultRepo;

    VaultBloc buildBloc() => VaultBloc(
          watchVaultsByAccountUseCase: WatchVaultsByAccountUseCase(vaultRepo),
          watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
          createVaultUseCase: CreateVaultUseCase(vaultRepo),
          allocateVaultUseCase: AllocateVaultUseCase(vaultRepo),
          withdrawVaultUseCase: WithdrawVaultUseCase(vaultRepo),
          deleteVaultUseCase: DeleteVaultUseCase(vaultRepo),
        );

    setUp(() {
      accountRepo = _FakeAccountRepo([
        AccountEntity(
          id: 'acc-1',
          name: 'Main Bank',
          type: AccountType.bank,
          balance: 1000000,
          createdAt: now,
          updatedAt: now,
        ),
      ]);
      vaultRepo = _FakeVaultRepo(accountBalance: BigInt.from(1000000));
    });

    tearDown(() {
      accountRepo.dispose();
      vaultRepo.dispose();
    });

    blocTest<VaultBloc, VaultState>(
      'loads vaults and computes initial Safe-to-Spend',
      build: buildBloc,
      act: (bloc) => bloc.add(const VaultEvent.loadAccountVaults('acc-1')),
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state, isA<VaultLoaded>());
        final loaded = bloc.state as VaultLoaded;
        expect(loaded.segregation.physicalBalance, equals(BigInt.from(1000000)));
        expect(loaded.segregation.safeToSpend, equals(BigInt.from(1000000)));
      },
    );

    blocTest<VaultBloc, VaultState>(
      'creates vault, allocates funds, and updates Safe-to-Spend reactively',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const VaultEvent.loadAccountVaults('acc-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          VaultEvent.created(
            accountId: 'acc-1',
            name: 'Emergency',
            targetAmount: BigInt.from(5000000),
            initialBalance: BigInt.from(300000),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final loaded = bloc.state as VaultLoaded;
        bloc.add(
          VaultEvent.fundsAllocated(
            vaultId: loaded.vaults.first.id,
            amount: BigInt.from(200000),
          ),
        );
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final loaded = bloc.state as VaultLoaded;
        expect(loaded.vaults.length, equals(1));
        expect(loaded.vaults.first.currentBalance, equals(BigInt.from(500000)));
        expect(loaded.segregation.totalAllocated, equals(BigInt.from(500000)));
        expect(loaded.segregation.safeToSpend, equals(BigInt.from(500000)));
      },
    );

    blocTest<VaultBloc, VaultState>(
      'emits VaultFailure when over-allocating beyond Safe-to-Spend',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const VaultEvent.loadAccountVaults('acc-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          const VaultEvent.created(
            accountId: 'acc-1',
            name: 'Travel',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final loaded = bloc.state as VaultLoaded;
        bloc.add(
          VaultEvent.fundsAllocated(
            vaultId: loaded.vaults.first.id,
            amount: BigInt.from(1500000),
          ),
        );
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state, isA<VaultFailure>());
        final failure = bloc.state as VaultFailure;
        expect(failure.message, contains('Safe-to-Spend'));
      },
    );

    blocTest<VaultBloc, VaultState>(
      'withdraws and deletes vault cleanly',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const VaultEvent.loadAccountVaults('acc-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          VaultEvent.created(
            accountId: 'acc-1',
            name: 'Temp Goal',
            initialBalance: BigInt.from(100000),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final vId = (bloc.state as VaultLoaded).vaults.first.id;
        bloc.add(
          VaultEvent.fundsWithdrawn(
            vaultId: vId,
            amount: BigInt.from(100000),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(VaultEvent.deleted(vId));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final loaded = bloc.state as VaultLoaded;
        expect(loaded.vaults, isEmpty);
        expect(loaded.segregation.safeToSpend, equals(BigInt.from(1000000)));
      },
    );
  });
}
