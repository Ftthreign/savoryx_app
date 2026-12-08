import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_event.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_state.dart';

@injectable
class ReconciliationBloc
    extends Bloc<ReconciliationEvent, ReconciliationState> {
  ReconciliationBloc({
    required ReconcileAccountBalanceUseCase reconcileAccountBalanceUseCase,
  })  : _reconcileAccountBalanceUseCase = reconcileAccountBalanceUseCase,
        super(const ReconciliationState.initial()) {
    on<ReconciliationSubmitted>(_onSubmitted);
    on<ReconciliationReset>(_onReset);
  }

  final ReconcileAccountBalanceUseCase _reconcileAccountBalanceUseCase;

  Future<void> _onSubmitted(
    ReconciliationSubmitted event,
    Emitter<ReconciliationState> emit,
  ) async {
    emit(const ReconciliationState.submitting());
    try {
      final result = await _reconcileAccountBalanceUseCase(
        accountId: event.accountId,
        physicalBalance: event.physicalBalance,
        notes: event.notes,
      );
      emit(ReconciliationState.success(result));
    } on ValidationException catch (e) {
      emit(ReconciliationState.failure(e.message));
    } on DatabaseException catch (e) {
      emit(ReconciliationState.failure(e.message));
    } on ArgumentError catch (e) {
      emit(ReconciliationState.failure(e.message?.toString() ?? 'Invalid input'));
    } catch (e) {
      emit(ReconciliationState.failure(e.toString()));
    }
  }

  void _onReset(
    ReconciliationReset event,
    Emitter<ReconciliationState> emit,
  ) {
    emit(const ReconciliationState.initial());
  }
}
