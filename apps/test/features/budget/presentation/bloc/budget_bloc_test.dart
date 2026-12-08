import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';
import 'package:savoryx/features/budget/domain/usecases/calculate_rolling_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/upsert_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/watch_budgets_by_period_usecase.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_bloc.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_event.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_state.dart';

class _FakeBudgetRepo implements BudgetRepository {
  _FakeBudgetRepo({List<BudgetEntity>? initial})
      : _items = List<BudgetEntity>.from(initial ?? []);

  final List<BudgetEntity> _items;
  final _controller = StreamController<List<BudgetEntity>>.broadcast();

  @override
  Stream<List<BudgetEntity>> watchBudgetsByPeriod(String period) async* {
    yield await getBudgetsByPeriod(period);
    yield* _controller.stream.map(
      (list) => list.where((b) => b.period == period && b.isActive).toList(),
    );
  }

  @override
  Future<List<BudgetEntity>> getBudgetsByPeriod(String period) async {
    return _items
        .where((b) => b.period == period && b.isActive && !b.isDeleted)
        .toList();
  }

  @override
  Future<BudgetEntity> upsertBudget(BudgetEntity budget) async {
    final idx = _items.indexWhere(
      (b) => b.period == budget.period && b.categoryId == budget.categoryId,
    );
    if (idx >= 0) {
      _items[idx] = budget.copyWith(id: _items[idx].id);
      _controller.add(List<BudgetEntity>.from(_items));
      return _items[idx];
    }
    _items.add(budget);
    _controller.add(List<BudgetEntity>.from(_items));
    return budget;
  }

  @override
  Future<BudgetEntity> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  }) async {
    final idx = _items.indexWhere((b) => b.id == budgetId);
    final updated = _items[idx].copyWith(rolloverAmount: rolloverAmount);
    _items[idx] = updated;
    _controller.add(List<BudgetEntity>.from(_items));
    return updated;
  }

  void dispose() => _controller.close();
}

void main() {
  final now = DateTime.utc(2026, 12, 10);

  BudgetBloc buildBloc(_FakeBudgetRepo repo) => BudgetBloc(
        watchBudgetsByPeriodUseCase: WatchBudgetsByPeriodUseCase(repo),
        upsertBudgetUseCase: UpsertBudgetUseCase(repo),
        calculateRollingBudgetUseCase: CalculateRollingBudgetUseCase(repo),
        getDailySafeToSpendUseCase: GetDailySafeToSpendUseCase(repo),
      );

  group('BudgetBloc Tests', () {
    late _FakeBudgetRepo repo;

    setUp(() {
      repo = _FakeBudgetRepo(
        initial: [
          BudgetEntity(
            id: 'b-nov-food',
            categoryId: 'cat-food',
            period: '2026-11',
            allocatedAmount: BigInt.from(2000000),
            spentAmount: BigInt.from(1400000), // 600,000 surplus
            rolloverAmount: BigInt.zero,
            createdAt: now,
            updatedAt: now,
          ),
          BudgetEntity(
            id: 'b-dec-food',
            categoryId: 'cat-food',
            period: '2026-12',
            allocatedAmount: BigInt.from(3000000),
            spentAmount: BigInt.from(800000),
            rolloverAmount: BigInt.zero,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
    });

    tearDown(() => repo.dispose());

    test('initial state is BudgetInitial', () {
      final bloc = buildBloc(repo);
      expect(bloc.state, const BudgetState.initial());
      bloc.close();
    });

    blocTest<BudgetBloc, BudgetState>(
      'loads period and computes DailyRunwayEntity deterministically',
      build: () => buildBloc(repo),
      act: (bloc) => bloc.add(
        BudgetEvent.loadPeriod(
          period: '2026-12',
          referenceDate: DateTime.utc(2026, 12, 10),
        ),
      ),
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const BudgetState.loading(period: '2026-12', budgets: []),
        isA<BudgetLoaded>()
            .having(
              (s) => s.runway.totalEffectiveBudget,
              'effective',
              BigInt.from(3000000),
            )
            .having((s) => s.runway.totalSpent, 'spent', BigInt.from(800000))
            .having(
              (s) => s.runway.runway.remainingDaysInMonth,
              'remaining days',
              22,
            )
            .having(
              (s) => s.runway.runway.paceStatus,
              'pace status',
              SpendingPaceStatus.onTrack,
            ),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'applies prior-period rollover with surplus capping and updates effective budget',
      build: () => buildBloc(repo),
      act: (bloc) async {
        bloc.add(
          BudgetEvent.loadPeriod(
            period: '2026-12',
            referenceDate: DateTime.utc(2026, 12, 10),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));
        bloc.add(
          BudgetEvent.applyRolloverRequested(
            targetPeriod: '2026-12',
            priorPeriod: '2026-11',
            maxSurplusCarryForward: BigInt.from(400000),
          ),
        );
      },
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final state = bloc.state;
        expect(state, isA<BudgetLoaded>());
        final loaded = state as BudgetLoaded;
        expect(loaded.runway.totalRolloverApplied, BigInt.from(400000));
        expect(loaded.runway.totalEffectiveBudget, BigInt.from(3400000));
        expect(
          loaded.lastRollover?.totalRolloverApplied,
          BigInt.from(400000),
        );
      },
    );

    blocTest<BudgetBloc, BudgetState>(
      'emits BudgetFailure when upserting malformed period string',
      build: () => buildBloc(repo),
      act: (bloc) => bloc.add(
        BudgetEvent.upsertRequested(
          BudgetEntity(
            id: 'b-bad',
            categoryId: 'cat-food',
            period: '2026-99',
            allocatedAmount: BigInt.from(1000000),
            spentAmount: BigInt.zero,
            rolloverAmount: BigInt.zero,
            createdAt: now,
            updatedAt: now,
          ),
        ),
      ),
      expect: () => [
        isA<BudgetFailure>().having(
          (f) => f.message,
          'error message',
          contains('YYYY-MM'),
        ),
      ],
    );
  });
}
