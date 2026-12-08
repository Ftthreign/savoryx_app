import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/usecases/watch_category_breakdown_usecase.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_state.dart';

/// Orchestrates offline analytics period switching, reactive category breakdown slices,
/// radial financial velocity gauge data, and donut segment selection sync.
@injectable
class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  AnalyticsBloc({
    required WatchCategoryBreakdownUseCase watchCategoryBreakdownUseCase,
  })  : _watchCategoryBreakdownUseCase = watchCategoryBreakdownUseCase,
        super(const AnalyticsState.initial()) {
    on<AnalyticsStarted>(_onStarted);
    on<AnalyticsPeriodChanged>(_onPeriodChanged);
    on<AnalyticsSegmentToggled>(_onSegmentToggled);
    on<AnalyticsSummaryUpdated>(_onSummaryUpdated);
  }

  final WatchCategoryBreakdownUseCase _watchCategoryBreakdownUseCase;

  StreamSubscription<AnalyticsSummaryEntity>? _summarySub;
  AnalyticsPeriod _currentPeriod = AnalyticsPeriod.currentMonth;
  int? _selectedSegmentIndex;
  int _subscriptionGeneration = 0;

  Future<void> _onStarted(
    AnalyticsStarted event,
    Emitter<AnalyticsState> emit,
  ) async {
    await _subscribeToPeriod(event.period, emit);
  }

  Future<void> _onPeriodChanged(
    AnalyticsPeriodChanged event,
    Emitter<AnalyticsState> emit,
  ) async {
    if (event.period == _currentPeriod && state is AnalyticsLoaded) {
      return;
    }
    _selectedSegmentIndex = null;
    await _subscribeToPeriod(event.period, emit);
  }

  Future<void> _subscribeToPeriod(
    AnalyticsPeriod period,
    Emitter<AnalyticsState> emit,
  ) async {
    _currentPeriod = period;
    if (state is! AnalyticsLoaded) {
      emit(AnalyticsState.loading(period: period));
    }

    final int generation = ++_subscriptionGeneration;
    final previousSub = _summarySub;
    if (previousSub != null) {
      unawaited(previousSub.cancel());
    }

    _summarySub = _watchCategoryBreakdownUseCase(period).listen(
      (summary) {
        if (!isClosed && generation == _subscriptionGeneration) {
          add(AnalyticsEvent.summaryUpdated(summary));
        }
      },
      onError: (Object error) {
        if (!isClosed && generation == _subscriptionGeneration) {
          addError(error);
        }
      },
    );
  }

  void _onSummaryUpdated(
    AnalyticsSummaryUpdated event,
    Emitter<AnalyticsState> emit,
  ) {
    final summary = event.summary;
    final int? clampedSelection = switch (_selectedSegmentIndex) {
      final int idx when idx >= 0 && idx < summary.slices.length => idx,
      _ => null,
    };
    _selectedSegmentIndex = clampedSelection;

    emit(
      AnalyticsState.loaded(
        period: summary.period,
        slices: summary.slices,
        velocity: summary.velocity,
        totalExpenseMinorUnits: summary.totalExpenseMinorUnits,
        selectedSegmentIndex: clampedSelection,
      ),
    );
  }

  void _onSegmentToggled(
    AnalyticsSegmentToggled event,
    Emitter<AnalyticsState> emit,
  ) {
    final current = state;
    if (current is! AnalyticsLoaded) {
      return;
    }
    final nextIndex =
        current.selectedSegmentIndex == event.index ? null : event.index;
    _selectedSegmentIndex = nextIndex;
    emit(current.copyWith(selectedSegmentIndex: nextIndex));
  }

  @override
  Future<void> close() async {
    await _summarySub?.cancel();
    return super.close();
  }
}
