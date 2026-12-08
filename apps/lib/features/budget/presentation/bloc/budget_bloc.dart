import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/usecases/calculate_rolling_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/upsert_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/watch_budgets_by_period_usecase.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_event.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_state.dart';

@injectable
class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  BudgetBloc({
    required WatchBudgetsByPeriodUseCase watchBudgetsByPeriodUseCase,
    required UpsertBudgetUseCase upsertBudgetUseCase,
    required CalculateRollingBudgetUseCase calculateRollingBudgetUseCase,
    required GetDailySafeToSpendUseCase getDailySafeToSpendUseCase,
  })  : _watchBudgetsByPeriodUseCase = watchBudgetsByPeriodUseCase,
        _upsertBudgetUseCase = upsertBudgetUseCase,
        _calculateRollingBudgetUseCase = calculateRollingBudgetUseCase,
        _getDailySafeToSpendUseCase = getDailySafeToSpendUseCase,
        super(const BudgetState.initial()) {
    on<BudgetLoadPeriod>(_onLoadPeriod);
    on<BudgetsUpdated>(_onBudgetsUpdated);
    on<BudgetUpsertRequested>(_onUpsertRequested);
    on<BudgetApplyRolloverRequested>(_onApplyRolloverRequested);
  }

  final WatchBudgetsByPeriodUseCase _watchBudgetsByPeriodUseCase;
  final UpsertBudgetUseCase _upsertBudgetUseCase;
  final CalculateRollingBudgetUseCase _calculateRollingBudgetUseCase;
  final GetDailySafeToSpendUseCase _getDailySafeToSpendUseCase;

  StreamSubscription<List<BudgetEntity>>? _budgetsSub;
  String? _activePeriod;
  DateTime? _referenceDate;
  List<BudgetEntity> _latestBudgets = const [];
  RolloverResultEntity? _lastRollover;

  Future<void> _onLoadPeriod(
    BudgetLoadPeriod event,
    Emitter<BudgetState> emit,
  ) async {
    _activePeriod = event.period;
    _referenceDate = event.referenceDate;
    emit(BudgetState.loading(period: event.period, budgets: _latestBudgets));

    await _budgetsSub?.cancel();
    _budgetsSub = _watchBudgetsByPeriodUseCase(event.period).listen(
      (budgets) => add(BudgetEvent.budgetsUpdated(budgets)),
      onError: (Object error) => emit(_failureFromError(error)),
    );
  }

  Future<void> _onBudgetsUpdated(
    BudgetsUpdated event,
    Emitter<BudgetState> emit,
  ) async {
    _latestBudgets = event.budgets;
    final period = _activePeriod;
    if (period == null) return;

    try {
      final runway = await _getDailySafeToSpendUseCase(
        period: period,
        budgets: _latestBudgets,
        referenceDate: _referenceDate,
      );
      emit(
        BudgetState.loaded(
          runway: runway,
          lastRollover: _lastRollover,
        ),
      );
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  Future<void> _onUpsertRequested(
    BudgetUpsertRequested event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      final saved = await _upsertBudgetUseCase(event.budget);
      final targetPeriod = _activePeriod ?? saved.period;
      _activePeriod ??= saved.period;

      final List<BudgetEntity> nextList = List<BudgetEntity>.from(_latestBudgets);
      final idx = nextList.indexWhere((b) => b.id == saved.id);
      if (idx >= 0) {
        nextList[idx] = saved;
      } else if (saved.period == targetPeriod) {
        nextList.add(saved);
      }
      _latestBudgets = nextList;

      final runway = await _getDailySafeToSpendUseCase(
        period: targetPeriod,
        budgets: _latestBudgets,
        referenceDate: _referenceDate,
      );
      emit(BudgetState.loaded(runway: runway, lastRollover: _lastRollover));
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  Future<void> _onApplyRolloverRequested(
    BudgetApplyRolloverRequested event,
    Emitter<BudgetState> emit,
  ) async {
    try {
      final result = await _calculateRollingBudgetUseCase(
        targetPeriod: event.targetPeriod,
        priorPeriod: event.priorPeriod,
        maxSurplusCarryForward: event.maxSurplusCarryForward,
      );
      _lastRollover = result;
      _activePeriod = event.targetPeriod;
      _latestBudgets = result.updatedBudgets;

      final runway = await _getDailySafeToSpendUseCase(
        period: event.targetPeriod,
        budgets: _latestBudgets,
        referenceDate: _referenceDate,
      );
      emit(BudgetState.loaded(runway: runway, lastRollover: result));
    } catch (e) {
      emit(_failureFromError(e));
    }
  }

  BudgetState _failureFromError(Object error) {
    final String msg = switch (error) {
      ValidationException(:final message) => message,
      DatabaseException(:final message) => message,
      ArgumentError(:final message) => message?.toString() ?? error.toString(),
      _ => error.toString(),
    };
    return BudgetState.failure(
      message: msg,
      period: _activePeriod,
      budgets: _latestBudgets,
    );
  }

  @override
  Future<void> close() async {
    await _budgetsSub?.cancel();
    return super.close();
  }
}
