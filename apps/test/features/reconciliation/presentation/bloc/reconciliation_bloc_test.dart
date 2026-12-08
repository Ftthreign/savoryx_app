import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/features/reconciliation/domain/entities/reconciliation_result_entity.dart';
import 'package:savoryx/features/reconciliation/domain/repositories/reconciliation_repository.dart';
import 'package:savoryx/features/reconciliation/domain/usecases/reconcile_account_balance_usecase.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_bloc.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_event.dart';
import 'package:savoryx/features/reconciliation/presentation/bloc/reconciliation_state.dart';

class _FakeReconciliationRepo implements ReconciliationRepository {
  _FakeReconciliationRepo({this.shouldThrowDatabaseError = false});

  final bool shouldThrowDatabaseError;

  @override
  Future<ReconciliationResultEntity> reconcileAccount({
    required String accountId,
    required BigInt physicalBalance,
    String notes = '',
  }) async {
    if (shouldThrowDatabaseError) {
      throw const DatabaseException(
        'Account not found',
        code: 'ACCOUNT_NOT_FOUND',
      );
    }

    final previous = BigInt.from(1000000);
    final diff = physicalBalance - previous;
    return ReconciliationResultEntity(
      logId: 'log-1',
      accountId: accountId,
      previousBalance: previous,
      physicalBalance: physicalBalance,
      difference: diff,
      totalAllocatedVaults: BigInt.from(400000),
      isOverAllocated: physicalBalance < BigInt.from(400000),
      adjustmentTransactionId: diff == BigInt.zero ? null : 'tx-adj-1',
      reconciledAt: DateTime.utc(2026, 12, 1),
    );
  }

  @override
  Stream<List<ReconciliationLogEntity>> watchLogsByAccount(String accountId) =>
      const Stream.empty();
}

void main() {
  group('ReconciliationBloc Unit Tests (Task #67)', () {
    blocTest<ReconciliationBloc, ReconciliationState>(
      'emits [submitting, success] for surplus physical balance reconciliation',
      build: () => ReconciliationBloc(
        reconcileAccountBalanceUseCase: ReconcileAccountBalanceUseCase(
          _FakeReconciliationRepo(),
        ),
      ),
      act: (bloc) => bloc.add(
        ReconciliationEvent.submitted(
          accountId: 'acc-1',
          physicalBalance: BigInt.from(1150000),
          notes: 'Extra cash',
        ),
      ),
      expect: () => [
        const ReconciliationState.submitting(),
        isA<ReconciliationSuccess>()
            .having((s) => s.result.isSurplus, 'isSurplus', isTrue)
            .having(
              (s) => s.result.difference,
              'difference',
              BigInt.from(150000),
            )
            .having((s) => s.result.hasAdjustment, 'hasAdjustment', isTrue),
      ],
    );

    blocTest<ReconciliationBloc, ReconciliationState>(
      'emits [submitting, failure] when negative physical balance submitted',
      build: () => ReconciliationBloc(
        reconcileAccountBalanceUseCase: ReconcileAccountBalanceUseCase(
          _FakeReconciliationRepo(),
        ),
      ),
      act: (bloc) => bloc.add(
        ReconciliationEvent.submitted(
          accountId: 'acc-1',
          physicalBalance: BigInt.from(-10),
        ),
      ),
      expect: () => [
        const ReconciliationState.submitting(),
        isA<ReconciliationFailure>().having(
          (f) => f.message,
          'message',
          contains('negative'),
        ),
      ],
    );

    blocTest<ReconciliationBloc, ReconciliationState>(
      'emits [submitting, failure] when repository throws DatabaseException',
      build: () => ReconciliationBloc(
        reconcileAccountBalanceUseCase: ReconcileAccountBalanceUseCase(
          _FakeReconciliationRepo(shouldThrowDatabaseError: true),
        ),
      ),
      act: (bloc) => bloc.add(
        ReconciliationEvent.submitted(
          accountId: 'missing-acc',
          physicalBalance: BigInt.from(100000),
        ),
      ),
      expect: () => [
        const ReconciliationState.submitting(),
        const ReconciliationState.failure('Account not found'),
      ],
    );

    blocTest<ReconciliationBloc, ReconciliationState>(
      'resets back to initial state on ReconciliationReset',
      build: () => ReconciliationBloc(
        reconcileAccountBalanceUseCase: ReconcileAccountBalanceUseCase(
          _FakeReconciliationRepo(),
        ),
      ),
      act: (bloc) async {
        bloc.add(
          ReconciliationEvent.submitted(
            accountId: 'acc-1',
            physicalBalance: BigInt.from(1000000),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const ReconciliationEvent.reset());
      },
      expect: () => [
        const ReconciliationState.submitting(),
        isA<ReconciliationSuccess>(),
        const ReconciliationState.initial(),
      ],
    );
  });
}
