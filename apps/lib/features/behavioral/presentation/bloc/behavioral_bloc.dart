import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';
import 'package:savoryx/features/behavioral/domain/usecases/cost_per_use_usecases.dart';
import 'package:savoryx/features/behavioral/domain/usecases/regret_audit_usecases.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_event.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_state.dart';

/// Orchestrates offline Cost-per-Use tracking and 14-Day Regret Audit workflows.
@injectable
class BehavioralBloc extends Bloc<BehavioralEvent, BehavioralState> {
  BehavioralBloc({
    required WatchCostPerUseItemsUseCase watchItemsUseCase,
    required AddCostPerUseItemUseCase addItemUseCase,
    required LogItemUsageUseCase logUsageUseCase,
    required WatchDueRegretAuditsUseCase watchDueAuditsUseCase,
    required WatchRegretAuditSummaryUseCase watchSummaryUseCase,
    required SubmitRegretVerdictUseCase submitVerdictUseCase,
  })  : _watchItemsUseCase = watchItemsUseCase,
        _addItemUseCase = addItemUseCase,
        _logUsageUseCase = logUsageUseCase,
        _watchDueAuditsUseCase = watchDueAuditsUseCase,
        _watchSummaryUseCase = watchSummaryUseCase,
        _submitVerdictUseCase = submitVerdictUseCase,
        super(const BehavioralState.initial()) {
    on<BehavioralStarted>(_onStarted);
    on<BehavioralItemsUpdated>(_onItemsUpdated);
    on<BehavioralDueAuditsUpdated>(_onDueAuditsUpdated);
    on<BehavioralSummaryUpdated>(_onSummaryUpdated);
    on<BehavioralAddItemRequested>(_onAddItemRequested);
    on<BehavioralLogUsageRequested>(_onLogUsageRequested);
    on<BehavioralSubmitVerdictRequested>(_onSubmitVerdictRequested);
  }

  final WatchCostPerUseItemsUseCase _watchItemsUseCase;
  final AddCostPerUseItemUseCase _addItemUseCase;
  final LogItemUsageUseCase _logUsageUseCase;
  final WatchDueRegretAuditsUseCase _watchDueAuditsUseCase;
  final WatchRegretAuditSummaryUseCase _watchSummaryUseCase;
  final SubmitRegretVerdictUseCase _submitVerdictUseCase;

  StreamSubscription<List<CostPerUseItemEntity>>? _itemsSub;
  StreamSubscription<List<DueRegretTransactionEntity>>? _dueSub;
  StreamSubscription<RegretAuditSummaryEntity>? _summarySub;

  List<CostPerUseItemEntity> _latestItems = const <CostPerUseItemEntity>[];
  List<DueRegretTransactionEntity> _latestDue =
      const <DueRegretTransactionEntity>[];
  RegretAuditSummaryEntity _latestSummary = const RegretAuditSummaryEntity(
    totalAudited: 0,
    satisfiedCount: 0,
    neutralCount: 0,
    regretCount: 0,
    satisfactionRateBasisPoints: 0,
  );

  Future<void> _onStarted(
    BehavioralStarted event,
    Emitter<BehavioralState> emit,
  ) async {
    if (state is! BehavioralLoaded) {
      emit(const BehavioralState.loading());
    }

    await _itemsSub?.cancel();
    await _dueSub?.cancel();
    await _summarySub?.cancel();

    _itemsSub = _watchItemsUseCase().listen(
      (items) {
        if (!isClosed) {
          add(BehavioralEvent.itemsUpdated(items));
        }
      },
      onError: (Object error) => addError(error),
    );

    _dueSub = _watchDueAuditsUseCase(referenceUtc: event.referenceUtc).listen(
      (due) {
        if (!isClosed) {
          add(BehavioralEvent.dueAuditsUpdated(due));
        }
      },
      onError: (Object error) => addError(error),
    );

    _summarySub = _watchSummaryUseCase().listen(
      (summary) {
        if (!isClosed) {
          add(BehavioralEvent.summaryUpdated(summary));
        }
      },
      onError: (Object error) => addError(error),
    );

    emit(_buildLoaded());
  }

  void _onItemsUpdated(
    BehavioralItemsUpdated event,
    Emitter<BehavioralState> emit,
  ) {
    _latestItems = List<CostPerUseItemEntity>.unmodifiable(event.items);
    emit(_buildLoaded());
  }

  void _onDueAuditsUpdated(
    BehavioralDueAuditsUpdated event,
    Emitter<BehavioralState> emit,
  ) {
    _latestDue = List<DueRegretTransactionEntity>.unmodifiable(event.dueAudits);
    emit(_buildLoaded());
  }

  void _onSummaryUpdated(
    BehavioralSummaryUpdated event,
    Emitter<BehavioralState> emit,
  ) {
    _latestSummary = event.summary;
    emit(_buildLoaded());
  }

  Future<void> _onAddItemRequested(
    BehavioralAddItemRequested event,
    Emitter<BehavioralState> emit,
  ) async {
    try {
      await _addItemUseCase(
        itemName: event.itemName,
        purchasePriceMinorUnits: event.purchasePriceMinorUnits,
        purchasedAt: event.purchasedAt,
      );
      emit(_buildLoaded(statusMessage: 'Barang ditambahkan ke pelacak Cost-per-Use.'));
    } on ValidationException catch (e) {
      emit(_buildFailure(e.message));
    } on ArgumentError catch (e) {
      emit(_buildFailure(e.message?.toString() ?? 'Input tidak valid.'));
    } catch (e) {
      emit(_buildFailure('Gagal menambah barang: $e'));
    }
  }

  Future<void> _onLogUsageRequested(
    BehavioralLogUsageRequested event,
    Emitter<BehavioralState> emit,
  ) async {
    try {
      await _logUsageUseCase(event.itemId);
      emit(_buildLoaded(statusMessage: 'Pemakaian dicatat (+1).'));
    } on DatabaseException catch (e) {
      emit(_buildFailure(e.message));
    } catch (e) {
      emit(_buildFailure('Gagal mencatat pemakaian: $e'));
    }
  }

  Future<void> _onSubmitVerdictRequested(
    BehavioralSubmitVerdictRequested event,
    Emitter<BehavioralState> emit,
  ) async {
    try {
      await _submitVerdictUseCase(
        transactionId: event.transactionId,
        verdict: event.verdict,
        reflectionNote: event.reflectionNote,
      );
      _latestDue = List<DueRegretTransactionEntity>.unmodifiable(
        _latestDue.where((d) => d.transactionId != event.transactionId),
      );
      emit(_buildLoaded(statusMessage: 'Evaluasi 14 hari tersimpan.'));
    } on ValidationException catch (e) {
      emit(_buildFailure(e.message));
    } catch (e) {
      emit(_buildFailure('Gagal menyimpan evaluasi: $e'));
    }
  }

  BehavioralState _buildLoaded({String? statusMessage}) {
    return BehavioralState.loaded(
      items: _latestItems,
      dueRegretAudits: _latestDue,
      auditSummary: _latestSummary,
      statusMessage: statusMessage,
    );
  }

  BehavioralState _buildFailure(String message) {
    return BehavioralState.failure(
      message: message,
      items: _latestItems,
      dueRegretAudits: _latestDue,
    );
  }

  @override
  Future<void> close() async {
    await _itemsSub?.cancel();
    await _dueSub?.cancel();
    await _summarySub?.cancel();
    return super.close();
  }
}
