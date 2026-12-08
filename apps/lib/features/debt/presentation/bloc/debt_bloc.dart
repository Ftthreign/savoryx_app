import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/create_split_bill_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/revert_settlement_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/watch_active_debts_usecase.dart';
import 'package:savoryx/features/debt/presentation/bloc/debt_event.dart';
import 'package:savoryx/features/debt/presentation/bloc/debt_state.dart';

@injectable
class DebtBloc extends Bloc<DebtEvent, DebtState> {
  DebtBloc({
    required WatchActiveDebtsUseCase watchActiveDebtsUseCase,
    required CreateSplitBillUseCase createSplitBillUseCase,
    required SettleDebtUseCase settleDebtUseCase,
    required RevertSettlementUseCase revertSettlementUseCase,
  })  : _watchActiveDebtsUseCase = watchActiveDebtsUseCase,
        _createSplitBillUseCase = createSplitBillUseCase,
        _settleDebtUseCase = settleDebtUseCase,
        _revertSettlementUseCase = revertSettlementUseCase,
        super(const DebtState.initial()) {
    on<DebtLoadDebts>(_onLoadDebts);
    on<DebtsUpdated>(_onDebtsUpdated);
    on<DebtSplitBillCreated>(_onSplitBillCreated);
    on<DebtSettled>(_onDebtSettled);
    on<DebtSettlementReverted>(_onSettlementReverted);
  }

  final WatchActiveDebtsUseCase _watchActiveDebtsUseCase;
  final CreateSplitBillUseCase _createSplitBillUseCase;
  final SettleDebtUseCase _settleDebtUseCase;
  final RevertSettlementUseCase _revertSettlementUseCase;

  StreamSubscription<List<DebtEntity>>? _debtsSub;
  List<DebtEntity> _latestDebts = const [];
  DebtSettlementReceipt? _lastReceipt;

  Future<void> _onLoadDebts(
    DebtLoadDebts event,
    Emitter<DebtState> emit,
  ) async {
    emit(DebtState.loading(debts: _latestDebts));
    await _debtsSub?.cancel();
    _debtsSub = _watchActiveDebtsUseCase(includeSettled: event.includeSettled)
        .listen(
      (debts) => add(DebtEvent.debtsUpdated(debts)),
      onError: (Object error) => emit(_failureFromError(error)),
    );
  }

  void _onDebtsUpdated(
    DebtsUpdated event,
    Emitter<DebtState> emit,
  ) {
    _latestDebts = event.debts.where((d) => !d.isDeleted).toList(growable: false);
    emit(_buildLoadedState(_latestDebts, lastReceipt: _lastReceipt));
  }

  Future<void> _onSplitBillCreated(
    DebtSplitBillCreated event,
    Emitter<DebtState> emit,
  ) async {
    try {
      await _createSplitBillUseCase(event.request);
      emit(_buildLoadedState(_latestDebts));
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  Future<void> _onDebtSettled(
    DebtSettled event,
    Emitter<DebtState> emit,
  ) async {
    try {
      final receipt = await _settleDebtUseCase(
        debtId: event.debtId,
        accountId: event.accountId,
        amount: event.amount,
      );
      _lastReceipt = receipt;
      final updatedList = _latestDebts
          .map((d) => d.id == receipt.debt.id ? receipt.debt : d)
          .toList(growable: false);
      _latestDebts = updatedList;
      emit(_buildLoadedState(updatedList, lastReceipt: receipt));
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  Future<void> _onSettlementReverted(
    DebtSettlementReverted event,
    Emitter<DebtState> emit,
  ) async {
    try {
      final reverted = await _revertSettlementUseCase(event.receipt);
      _lastReceipt = null;
      final updatedList = _latestDebts
          .map((d) => d.id == reverted.id ? reverted : d)
          .toList(growable: false);
      _latestDebts = updatedList;
      emit(_buildLoadedState(updatedList));
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  DebtState _buildLoadedState(
    List<DebtEntity> debts, {
    DebtSettlementReceipt? lastReceipt,
  }) {
    final lent = _sumActive(debts, DebtType.lent);
    final borrowed = _sumActive(debts, DebtType.borrowed);
    return DebtState.loaded(
      debts: debts,
      totalActiveLent: lent,
      totalActiveBorrowed: borrowed,
      lastSettlementReceipt: lastReceipt,
    );
  }

  DebtState _failureFromError(Object error) {
    final String msg = switch (error) {
      ValidationException(:final message) => message,
      DatabaseException(:final message) => message,
      ArgumentError(:final message) => message?.toString() ?? error.toString(),
      _ => error.toString(),
    };
    return DebtState.failure(
      message: msg,
      debts: _latestDebts,
      totalActiveLent: _sumActive(_latestDebts, DebtType.lent),
      totalActiveBorrowed: _sumActive(_latestDebts, DebtType.borrowed),
    );
  }

  static BigInt _sumActive(List<DebtEntity> debts, DebtType type) {
    return debts
        .where((d) => !d.isDeleted && !d.isSettled && d.type == type)
        .fold<BigInt>(BigInt.zero, (acc, d) => acc + d.remainingAmount);
  }

  @override
  Future<void> close() async {
    await _debtsSub?.cancel();
    return super.close();
  }
}
