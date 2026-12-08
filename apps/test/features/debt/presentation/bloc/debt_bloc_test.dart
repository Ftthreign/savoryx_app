import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/create_split_bill_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/revert_settlement_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/watch_active_debts_usecase.dart';
import 'package:savoryx/features/debt/presentation/bloc/debt_bloc.dart';
import 'package:savoryx/features/debt/presentation/bloc/debt_event.dart';
import 'package:savoryx/features/debt/presentation/bloc/debt_state.dart';

class _FakeDebtRepo implements DebtRepository {
  _FakeDebtRepo({List<DebtEntity>? initial})
      : _items = List<DebtEntity>.from(initial ?? []);

  final List<DebtEntity> _items;
  final _controller = StreamController<List<DebtEntity>>.broadcast();
  bool shouldThrowOnSettle = false;

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) async* {
    yield _filtered(type: type, includeSettled: includeSettled);
    yield* _controller.stream
        .map((_) => _filtered(type: type, includeSettled: includeSettled));
  }

  List<DebtEntity> _filtered({DebtType? type, required bool includeSettled}) {
    return _items.where((d) {
      if (type != null && d.type != type) return false;
      if (!includeSettled && d.isSettled) return false;
      return true;
    }).toList();
  }

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {
    final now = request.transactionTime ?? DateTime.utc(2026, 12, 8);
    _items.add(
      DebtEntity(
        id: 'debt-split-${_items.length + 1}',
        accountId: request.accountId,
        personName: request.personName,
        type: DebtType.lent,
        totalAmount: request.talanganAmount,
        remainingAmount: request.talanganAmount,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _controller.add(List<DebtEntity>.from(_items));
  }

  @override
  Future<DebtSettlementReceipt> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) async {
    if (shouldThrowOnSettle) {
      throw const ValidationException(
        'Insufficient account balance to repay debt.',
      );
    }
    final idx = _items.indexWhere((d) => d.id == debtId);
    final current = _items[idx];
    final settleAmt = amount ?? current.remainingAmount;
    final nextRemaining = current.remainingAmount - settleAmt;
    final updated = current.copyWith(
      remainingAmount: nextRemaining,
      isSettled: nextRemaining == BigInt.zero,
    );
    _items[idx] = updated;
    _controller.add(List<DebtEntity>.from(_items));
    return DebtSettlementReceipt(
      debt: updated,
      accountId: accountId,
      settledAmount: settleAmt,
      settlementTransactionId: 'tx-settle-$debtId',
    );
  }

  @override
  Future<DebtEntity> revertSettlement(DebtSettlementReceipt receipt) async {
    final idx = _items.indexWhere((d) => d.id == receipt.debt.id);
    final current = _items[idx];
    final reverted = current.copyWith(
      remainingAmount: current.remainingAmount + receipt.settledAmount,
      isSettled: false,
    );
    _items[idx] = reverted;
    _controller.add(List<DebtEntity>.from(_items));
    return reverted;
  }

  void dispose() => _controller.close();
}

void main() {
  final now = DateTime.utc(2026, 12, 8);

  DebtBloc buildBloc(_FakeDebtRepo repo) => DebtBloc(
        watchActiveDebtsUseCase: WatchActiveDebtsUseCase(repo),
        createSplitBillUseCase: CreateSplitBillUseCase(repo),
        settleDebtUseCase: SettleDebtUseCase(repo),
        revertSettlementUseCase: RevertSettlementUseCase(repo),
      );

  group('DebtBloc Tests', () {
    late _FakeDebtRepo repo;

    setUp(() {
      repo = _FakeDebtRepo(
        initial: [
          DebtEntity(
            id: 'd-lent-1',
            accountId: 'acc-1',
            personName: 'Andi',
            type: DebtType.lent,
            totalAmount: BigInt.from(150000),
            remainingAmount: BigInt.from(150000),
            createdAt: now,
            updatedAt: now,
          ),
          DebtEntity(
            id: 'd-lent-settled',
            accountId: 'acc-1',
            personName: 'Bunga',
            type: DebtType.lent,
            totalAmount: BigInt.from(50000),
            remainingAmount: BigInt.zero,
            isSettled: true,
            createdAt: now,
            updatedAt: now,
          ),
          DebtEntity(
            id: 'd-borrowed-1',
            accountId: 'acc-1',
            personName: 'Candra',
            type: DebtType.borrowed,
            totalAmount: BigInt.from(200000),
            remainingAmount: BigInt.from(200000),
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
    });

    tearDown(() => repo.dispose());

    test('initial state is DebtInitial', () {
      final bloc = buildBloc(repo);
      expect(bloc.state, const DebtState.initial());
      bloc.close();
    });

    blocTest<DebtBloc, DebtState>(
      'emits [DebtLoading, DebtLoaded] with active lent and borrowed totals',
      build: () => buildBloc(repo),
      act: (bloc) => bloc.add(const DebtEvent.loadDebts()),
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const DebtState.loading(debts: []),
        isA<DebtLoaded>()
            .having((s) => s.debts.length, 'debts length', 3)
            .having((s) => s.totalActiveLent, 'lent total', BigInt.from(150000))
            .having(
              (s) => s.totalActiveBorrowed,
              'borrowed total',
              BigInt.from(200000),
            ),
      ],
    );

    blocTest<DebtBloc, DebtState>(
      'settles debt atomically with receipt and reverts cleanly on settlementReverted',
      build: () => buildBloc(repo),
      act: (bloc) async {
        bloc.add(const DebtEvent.loadDebts());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        bloc.add(
          DebtEvent.debtSettled(
            debtId: 'd-lent-1',
            accountId: 'acc-1',
            amount: BigInt.from(150000),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));
        final loaded = bloc.state as DebtLoaded;
        bloc.add(DebtEvent.settlementReverted(loaded.lastSettlementReceipt!));
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final state = bloc.state;
        expect(state, isA<DebtLoaded>());
        final loaded = state as DebtLoaded;
        expect(loaded.totalActiveLent, BigInt.from(150000));
        expect(loaded.lastSettlementReceipt, isNull);
      },
    );

    blocTest<DebtBloc, DebtState>(
      'creates split bill via DebtSplitBillCreated and updates active lent total',
      build: () => buildBloc(repo),
      act: (bloc) async {
        bloc.add(const DebtEvent.loadDebts());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        bloc.add(
          DebtEvent.splitBillCreated(
            SplitBillRequest(
              accountId: 'acc-1',
              personName: 'Dina',
              personalShare: BigInt.from(50000),
              talanganAmount: BigInt.from(75000),
            ),
          ),
        );
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final state = bloc.state as DebtLoaded;
        expect(state.totalActiveLent, BigInt.from(225000));
      },
    );

    blocTest<DebtBloc, DebtState>(
      'emits DebtFailure when settleDebt throws ValidationException',
      build: () {
        repo.shouldThrowOnSettle = true;
        return buildBloc(repo);
      },
      act: (bloc) async {
        bloc.add(const DebtEvent.loadDebts());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        bloc.add(
          DebtEvent.debtSettled(
            debtId: 'd-borrowed-1',
            accountId: 'acc-1',
            amount: BigInt.from(200000),
          ),
        );
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const DebtState.loading(debts: []),
        isA<DebtLoaded>(),
        isA<DebtFailure>().having(
          (f) => f.message,
          'error message',
          contains('Insufficient account balance'),
        ),
      ],
    );
  });
}
