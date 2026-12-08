import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/analytics/data/datasources/analytics_local_datasource.dart';
import 'package:savoryx/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/usecases/get_financial_velocity_usecase.dart';
import 'package:savoryx/features/analytics/domain/usecases/watch_category_breakdown_usecase.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('AnalyticsLocalDataSource & AnalyticsBloc Tests (Task #100)', () {
    late AppDatabase db;
    late AnalyticsLocalDataSourceImpl dataSource;
    late AnalyticsRepositoryImpl repository;
    const uuid = Uuid();
    late String accountId;
    late String foodCatId;
    late String transportCatId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      dataSource = AnalyticsLocalDataSourceImpl(db);
      repository = AnalyticsRepositoryImpl(dataSource);

      final now = DateTime.now().toUtc();
      accountId = uuid.v7();

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accountId,
          name: 'BCA Main',
          type: 'BANK',
          balance: Value(BigInt.from(2000000)),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final categories = await db.categoryDao.getAllActiveCategories();
      foodCatId = categories.firstWhere((c) => c.name == 'Makan Pokok').id;
      transportCatId =
          categories.firstWhere((c) => c.name == 'Transportasi').id;
    });

    tearDown(() async {
      await db.close();
    });

    test('aggregates expenses by category deterministically with budget velocity & savings rate',
        () async {
      final now = DateTime.now().toUtc();
      final periodKey =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';

      await db.budgetDao.upsertBudget(
        LocalBudgetsCompanion.insert(
          id: uuid.v7(),
          categoryId: foodCatId,
          period: periodKey,
          allocatedAmount: BigInt.from(1000000),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: uuid.v7(),
          accountId: accountId,
          categoryId: Value(foodCatId),
          amount: BigInt.from(300000),
          baseAmount: BigInt.from(300000),
          type: 'EXPENSE',
          transactionTime: now,
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: uuid.v7(),
          accountId: accountId,
          categoryId: Value(transportCatId),
          amount: BigInt.from(100000),
          baseAmount: BigInt.from(100000),
          type: 'EXPENSE',
          transactionTime: now,
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: uuid.v7(),
          accountId: accountId,
          amount: BigInt.from(2000000),
          baseAmount: BigInt.from(2000000),
          type: 'INCOME',
          transactionTime: now,
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final summary =
          await dataSource.computeSummary(AnalyticsPeriod.currentMonth);

      expect(summary.totalExpenseMinorUnits, equals(400000));
      expect(summary.slices, hasLength(2));
      expect(summary.slices.first.categoryName, equals('Makan Pokok'));
      expect(summary.slices.first.amountMinorUnits, equals(300000));
      expect(summary.slices.last.categoryName, equals('Transportasi'));
      expect(summary.slices.last.amountMinorUnits, equals(100000));

      // Velocity: 400k / 1000k = 4000 bps (40.0%)
      expect(summary.velocity.hasBudgetBaseline, isTrue);
      expect(summary.velocity.velocityBasisPoints, equals(4000));
      // Savings: (2000k - 400k) / 2000k = 8000 bps (80.0%)
      expect(summary.velocity.savingsRateBasisPoints, equals(8000));

      final velocityOnly =
          await GetFinancialVelocityUseCase(repository)(
        AnalyticsPeriod.currentMonth,
      );
      expect(velocityOnly.velocityBasisPoints, equals(4000));
    });

    blocTest<AnalyticsBloc, AnalyticsState>(
      'watches breakdown, supports period switch, and toggles segment selection',
      build: () => AnalyticsBloc(
        watchCategoryBreakdownUseCase:
            WatchCategoryBreakdownUseCase(repository),
      ),
      setUp: () async {
        final now = DateTime.now().toUtc();
        await db.transactionDao.insertTransaction(
          LocalTransactionsCompanion.insert(
            id: uuid.v7(),
            accountId: accountId,
            categoryId: Value(foodCatId),
            amount: BigInt.from(75000),
            baseAmount: BigInt.from(75000),
            type: 'EXPENSE',
            transactionTime: now,
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(true),
          ),
        );
        await db.transactionDao.insertTransaction(
          LocalTransactionsCompanion.insert(
            id: uuid.v7(),
            accountId: accountId,
            categoryId: Value(transportCatId),
            amount: BigInt.from(25000),
            baseAmount: BigInt.from(25000),
            type: 'EXPENSE',
            transactionTime: now.subtract(const Duration(days: 45)),
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(true),
          ),
        );
      },
      act: (bloc) async {
        bloc.add(const AnalyticsEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const AnalyticsEvent.segmentToggled(0));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const AnalyticsEvent.periodChanged(AnalyticsPeriod.allTime));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      },
      verify: (bloc) {
        expect(bloc.state, isA<AnalyticsLoaded>());
        final loaded = bloc.state as AnalyticsLoaded;
        expect(loaded.period, equals(AnalyticsPeriod.allTime));
        expect(loaded.totalExpenseMinorUnits, equals(100000));
        expect(loaded.slices, hasLength(2));
        expect(loaded.selectedSegmentIndex, isNull);
      },
    );
  });
}
