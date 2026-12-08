import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/vault/domain/entities/vault_entity.dart';
import 'package:savoryx/features/vault/domain/usecases/allocate_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/create_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/delete_vault_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/watch_vaults_by_account_usecase.dart';
import 'package:savoryx/features/vault/domain/usecases/withdraw_vault_usecase.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_event.dart';
import 'package:savoryx/features/vault/presentation/bloc/vault_state.dart';
import 'package:uuid/uuid.dart';

@injectable
class VaultBloc extends Bloc<VaultEvent, VaultState> {
  VaultBloc({
    required WatchVaultsByAccountUseCase watchVaultsByAccountUseCase,
    required WatchAccountsUseCase watchAccountsUseCase,
    required CreateVaultUseCase createVaultUseCase,
    required AllocateVaultUseCase allocateVaultUseCase,
    required WithdrawVaultUseCase withdrawVaultUseCase,
    required DeleteVaultUseCase deleteVaultUseCase,
  })  : _watchVaultsByAccountUseCase = watchVaultsByAccountUseCase,
        _watchAccountsUseCase = watchAccountsUseCase,
        _createVaultUseCase = createVaultUseCase,
        _allocateVaultUseCase = allocateVaultUseCase,
        _withdrawVaultUseCase = withdrawVaultUseCase,
        _deleteVaultUseCase = deleteVaultUseCase,
        super(const VaultState.initial()) {
    on<VaultLoadAccountVaults>(_onLoadAccountVaults);
    on<VaultsUpdated>(_onVaultsUpdated);
    on<VaultAccountsUpdated>(_onAccountsUpdated);
    on<VaultCreated>(_onCreated);
    on<VaultFundsAllocated>(_onFundsAllocated);
    on<VaultFundsWithdrawn>(_onFundsWithdrawn);
    on<VaultDeleted>(_onDeleted);
  }

  final WatchVaultsByAccountUseCase _watchVaultsByAccountUseCase;
  final WatchAccountsUseCase _watchAccountsUseCase;
  final CreateVaultUseCase _createVaultUseCase;
  final AllocateVaultUseCase _allocateVaultUseCase;
  final WithdrawVaultUseCase _withdrawVaultUseCase;
  final DeleteVaultUseCase _deleteVaultUseCase;

  static const Uuid _uuid = Uuid();

  StreamSubscription<List<VaultEntity>>? _vaultsSub;
  StreamSubscription<List<AccountEntity>>? _accountsSub;

  String? _activeAccountId;
  BigInt _activeAccountBalance = BigInt.zero;
  List<VaultEntity> _latestVaults = const [];

  Future<void> _onLoadAccountVaults(
    VaultLoadAccountVaults event,
    Emitter<VaultState> emit,
  ) async {
    _activeAccountId = event.accountId;
    emit(VaultState.loading(accountId: event.accountId, vaults: _latestVaults));

    await _vaultsSub?.cancel();
    await _accountsSub?.cancel();

    _accountsSub = _watchAccountsUseCase().listen(
      (accounts) => add(VaultEvent.accountsUpdated(accounts)),
    );
    _vaultsSub = _watchVaultsByAccountUseCase(event.accountId).listen(
      (vaults) => add(VaultEvent.vaultsUpdated(vaults)),
    );
  }

  void _onAccountsUpdated(
    VaultAccountsUpdated event,
    Emitter<VaultState> emit,
  ) {
    final accountId = _activeAccountId;
    if (accountId == null) return;

    for (final acc in event.accounts) {
      if (acc.id == accountId) {
        _activeAccountBalance = BigInt.from(acc.balance);
        break;
      }
    }
    _emitLoaded(accountId, emit);
  }

  void _onVaultsUpdated(
    VaultsUpdated event,
    Emitter<VaultState> emit,
  ) {
    final accountId = _activeAccountId;
    if (accountId == null) return;
    _latestVaults = event.vaults;
    _emitLoaded(accountId, emit);
  }

  Future<void> _onCreated(
    VaultCreated event,
    Emitter<VaultState> emit,
  ) async {
    try {
      final now = DateTime.now().toUtc();
      await _createVaultUseCase(
        VaultEntity(
          id: _uuid.v7(),
          accountId: event.accountId,
          name: event.name,
          targetAmount: event.targetAmount,
          currentBalance: event.initialBalance ?? BigInt.zero,
          targetDate: event.targetDate,
          icon: event.icon,
          colorHex: event.colorHex,
          isLocked: event.isLocked,
          createdAt: now,
          updatedAt: now,
        ),
      );
    } on ValidationException catch (e) {
      _emitFailure(e.message, emit);
    } on DatabaseException catch (e) {
      _emitFailure(e.message, emit);
    } catch (e) {
      _emitFailure(e.toString(), emit);
    }
  }

  Future<void> _onFundsAllocated(
    VaultFundsAllocated event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _allocateVaultUseCase(
        vaultId: event.vaultId,
        amount: event.amount,
      );
    } on ValidationException catch (e) {
      _emitFailure(e.message, emit);
    } on DatabaseException catch (e) {
      _emitFailure(e.message, emit);
    } catch (e) {
      _emitFailure(e.toString(), emit);
    }
  }

  Future<void> _onFundsWithdrawn(
    VaultFundsWithdrawn event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _withdrawVaultUseCase(
        vaultId: event.vaultId,
        amount: event.amount,
      );
    } on ValidationException catch (e) {
      _emitFailure(e.message, emit);
    } on DatabaseException catch (e) {
      _emitFailure(e.message, emit);
    } catch (e) {
      _emitFailure(e.toString(), emit);
    }
  }

  Future<void> _onDeleted(
    VaultDeleted event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _deleteVaultUseCase(event.vaultId);
    } on ValidationException catch (e) {
      _emitFailure(e.message, emit);
    } on DatabaseException catch (e) {
      _emitFailure(e.message, emit);
    } catch (e) {
      _emitFailure(e.toString(), emit);
    }
  }

  void _emitLoaded(String accountId, Emitter<VaultState> emit) {
    final segregation = BalanceSegregator.segregate(
      physicalBalance: _activeAccountBalance,
      vaultBalances: _latestVaults.map((v) => v.currentBalance),
    );
    emit(
      VaultState.loaded(
        accountId: accountId,
        vaults: _latestVaults,
        segregation: segregation,
      ),
    );
  }

  void _emitFailure(String message, Emitter<VaultState> emit) {
    final accountId = _activeAccountId;
    final segregation = accountId == null
        ? null
        : BalanceSegregator.segregate(
            physicalBalance: _activeAccountBalance,
            vaultBalances: _latestVaults.map((v) => v.currentBalance),
          );
    emit(
      VaultState.failure(
        message: message,
        accountId: accountId,
        vaults: _latestVaults,
        segregation: segregation,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _vaultsSub?.cancel();
    await _accountsSub?.cancel();
    return super.close();
  }
}
