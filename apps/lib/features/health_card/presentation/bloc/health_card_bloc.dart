import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/usecases/watch_executive_health_usecase.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_event.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_state.dart';

/// Orchestrates reactive offline evaluation of [ExecutiveHealthEntity]
/// for the monthly 1-page Financial Health Card.
@injectable
class HealthCardBloc extends Bloc<HealthCardEvent, HealthCardState> {
  HealthCardBloc({
    required WatchExecutiveHealthUseCase watchExecutiveHealthUseCase,
  })  : _watchExecutiveHealthUseCase = watchExecutiveHealthUseCase,
        super(const HealthCardState.initial()) {
    on<HealthCardStarted>(_onStarted);
    on<HealthCardSummaryUpdated>(_onSummaryUpdated);
    on<HealthCardPrivacyToggled>(_onPrivacyToggled);
  }

  final WatchExecutiveHealthUseCase _watchExecutiveHealthUseCase;

  // ignore: cancel_subscriptions
  StreamSubscription<ExecutiveHealthEntity>? _reportSub;
  int _subscriptionGeneration = 0;
  bool _isPrivacyMasked = false;

  Future<void> _onStarted(
    HealthCardStarted event,
    Emitter<HealthCardState> emit,
  ) async {
    if (state is! HealthCardLoaded) {
      emit(const HealthCardState.loading());
    }

    final int generation = ++_subscriptionGeneration;
    final previousSub = _reportSub;
    if (previousSub != null) {
      unawaited(previousSub.cancel());
    }

    _reportSub = _watchExecutiveHealthUseCase(
      referenceDateUtc: event.referenceDateUtc,
    ).listen(
      (report) {
        if (!isClosed && generation == _subscriptionGeneration) {
          add(HealthCardEvent.summaryUpdated(report));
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
    HealthCardSummaryUpdated event,
    Emitter<HealthCardState> emit,
  ) {
    emit(
      HealthCardState.loaded(
        report: event.report,
        isPrivacyMasked: _isPrivacyMasked,
      ),
    );
  }

  void _onPrivacyToggled(
    HealthCardPrivacyToggled event,
    Emitter<HealthCardState> emit,
  ) {
    _isPrivacyMasked = !_isPrivacyMasked;
    final current = state;
    if (current is HealthCardLoaded) {
      emit(current.copyWith(isPrivacyMasked: _isPrivacyMasked));
    }
  }

  @override
  Future<void> close() async {
    final sub = _reportSub;
    _reportSub = null;
    if (sub != null) {
      await sub.cancel();
    }
    return super.close();
  }
}
