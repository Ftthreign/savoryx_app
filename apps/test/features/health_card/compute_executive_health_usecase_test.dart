import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/health_card/data/datasources/health_card_local_datasource.dart';
import 'package:savoryx/features/health_card/data/repositories/health_card_repository_impl.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/usecases/compute_executive_health_usecase.dart';
import 'package:savoryx/features/health_card/domain/usecases/watch_executive_health_usecase.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_bloc.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_event.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_state.dart';
import 'package:uuid/uuid.dart';

void main() {
  const useCase = ComputeExecutiveHealthUseCase();

  group('ComputeExecutiveHealthUseCase Scoring Profiles (Task #109)', () {
    test('grades surplus profile with strong runway and velocity as Grade A', () {
      const inputs = HealthRawInputs(
        periodLabel: '2026-12',
        totalIncomeMinorUnits: 10000000,
        totalExpenseMinorUnits: 6000000,
        needsExpenseMinorUnits: 4500000,
        wantsExpenseMinorUnits: 1500000,
        fixedExpenseMinorUnits: 2000000,
        variableExpenseMinorUnits: 4000000,
        liquidBalanceMinorUnits: 30000000,
        totalVaultBalanceMinorUnits: 10000000,
        netWorthCurrentMinorUnits: 33000000,
        netWorthPriorQuarterMinorUnits: 28000000,
        averageMonthlyEssentialExpenseMinorUnits: 4500000,
        transactionCount: 12,
      );

      final report = useCase(inputs);

      expect(report.grade, equals(HealthGrade.a));
      expect(report.overallScore, greaterThanOrEqualTo(90));
      expect(report.savingsRateBasisPoints, equals(4000));
      expect(report.needsBasisPoints, equals(7500));
      expect(report.wantsBasisPoints, equals(2500));
      expect(report.fixedExpenseBasisPoints, equals(3333));
      expect(report.variableExpenseBasisPoints, equals(6667));
      expect(report.emergencyRunwayTenths, equals(66));
      expect(report.formattedRunwayMonths, equals('6.6 bln'));
      expect(report.netCashflowMinorUnits, equals(4000000));
    });

    test('grades balanced moderate savings profile as Grade B', () {
      const inputs = HealthRawInputs(
        periodLabel: '2026-12',
        totalIncomeMinorUnits: 8000000,
        totalExpenseMinorUnits: 6000000,
        needsExpenseMinorUnits: 4500000,
        wantsExpenseMinorUnits: 1500000,
        fixedExpenseMinorUnits: 2000000,
        variableExpenseMinorUnits: 4000000,
        liquidBalanceMinorUnits: 14000000,
        totalVaultBalanceMinorUnits: 2000000,
        netWorthCurrentMinorUnits: 14000000,
        netWorthPriorQuarterMinorUnits: 13500000,
        averageMonthlyEssentialExpenseMinorUnits: 4000000,
        transactionCount: 8,
      );

      final report = useCase(inputs);

      expect(report.grade, equals(HealthGrade.b));
      expect(report.overallScore, inInclusiveRange(70, 84));
      expect(report.savingsRateBasisPoints, equals(2500));
      expect(report.emergencyRunwayTenths, equals(35));
    });

    test('grades borderline wants and runway profile as Grade C', () {
      const inputs = HealthRawInputs(
        periodLabel: '2026-12',
        totalIncomeMinorUnits: 8000000,
        totalExpenseMinorUnits: 6400000,
        needsExpenseMinorUnits: 4000000,
        wantsExpenseMinorUnits: 2400000,
        fixedExpenseMinorUnits: 2000000,
        variableExpenseMinorUnits: 4400000,
        liquidBalanceMinorUnits: 12000000,
        totalVaultBalanceMinorUnits: 2000000,
        netWorthCurrentMinorUnits: 12000000,
        netWorthPriorQuarterMinorUnits: 11500000,
        averageMonthlyEssentialExpenseMinorUnits: 4000000,
        transactionCount: 8,
      );

      final report = useCase(inputs);

      expect(report.grade, equals(HealthGrade.c));
      expect(report.overallScore, inInclusiveRange(50, 69));
      expect(report.savingsRateBasisPoints, equals(2000));
      expect(report.emergencyRunwayTenths, equals(30));
    });

    test('grades deficit spending with low cash buffer as Grade D', () {
      const inputs = HealthRawInputs(
        periodLabel: '2026-12',
        totalIncomeMinorUnits: 4000000,
        totalExpenseMinorUnits: 5000000,
        needsExpenseMinorUnits: 2000000,
        wantsExpenseMinorUnits: 3000000,
        fixedExpenseMinorUnits: 1000000,
        variableExpenseMinorUnits: 4000000,
        liquidBalanceMinorUnits: 1000000,
        totalVaultBalanceMinorUnits: 0,
        netWorthCurrentMinorUnits: 1000000,
        netWorthPriorQuarterMinorUnits: 2000000,
        averageMonthlyEssentialExpenseMinorUnits: 2000000,
        transactionCount: 5,
      );

      final report = useCase(inputs);

      expect(report.grade, equals(HealthGrade.d));
      expect(report.overallScore, lessThan(50));
      expect(report.savingsRateBasisPoints, equals(-2500));
      expect(report.netCashflowMinorUnits, equals(-1000000));
      expect(report.savingsScore, equals(0));
      expect(report.summaryMessage, contains('melebihi pemasukan'));
    });

    test('handles zero-activity empty database cleanly without division by zero',
        () {
      const inputs = HealthRawInputs(
        periodLabel: '2026-12',
        totalIncomeMinorUnits: 0,
        totalExpenseMinorUnits: 0,
        needsExpenseMinorUnits: 0,
        wantsExpenseMinorUnits: 0,
        fixedExpenseMinorUnits: 0,
        variableExpenseMinorUnits: 0,
        liquidBalanceMinorUnits: 0,
        totalVaultBalanceMinorUnits: 0,
        netWorthCurrentMinorUnits: 0,
        netWorthPriorQuarterMinorUnits: 0,
        averageMonthlyEssentialExpenseMinorUnits: 0,
        transactionCount: 0,
      );

      final report = useCase(inputs);

      expect(report.overallScore, equals(0));
      expect(report.grade, equals(HealthGrade.d));
      expect(report.emergencyRunwayTenths, equals(0));
      expect(report.formattedRunwayMonths, equals('0.0 bln'));
      expect(report.savingsRateBasisPoints, equals(0));
    });
  });

  group('HealthCardLocalDataSource & HealthCardBloc Integration (Task #109)',
      () {
    late AppDatabase db;
    late HealthCardLocalDataSourceImpl dataSource;
    late HealthCardRepositoryImpl repository;
    const uuid = Uuid();
    late String bankId;
    late String billsCatId;
    late String coffeeCatId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      dataSource = HealthCardLocalDataSourceImpl(db);
      repository = HealthCardRepositoryImpl(dataSource);

      final now = DateTime.now().toUtc();
      bankId = uuid.v7();

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: bankId,
          name: 'BCA Main',
          type: 'BANK',
          balance: Value(BigInt.from(15000000)),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final cats = await db.categoryDao.getAllActiveCategories();
      billsCatId = cats.firstWhere((c) => c.name == 'Tagihan & Utilitas').id;
      coffeeCatId = cats.firstWhere((c) => c.name == 'Ngopi & Kafe').id;
    });

    tearDown(() async {
      await db.close();
    });

    blocTest<HealthCardBloc, HealthCardState>(
      'watches local SQLite records and emits evaluated ExecutiveHealthEntity + toggles privacy',
      build: () => HealthCardBloc(
        watchExecutiveHealthUseCase: WatchExecutiveHealthUseCase(
          repository,
          useCase,
        ),
      ),
      setUp: () async {
        final now = DateTime.now().toUtc();
        await db.transactionDao.insertTransaction(
          LocalTransactionsCompanion.insert(
            id: uuid.v7(),
            accountId: bankId,
            amount: BigInt.from(6000000),
            baseAmount: BigInt.from(6000000),
            type: 'INCOME',
            transactionTime: now,
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(true),
          ),
        );
        await db.transactionDao.insertTransaction(
          LocalTransactionsCompanion.insert(
            id: uuid.v7(),
            accountId: bankId,
            categoryId: Value(billsCatId),
            amount: BigInt.from(2000000),
            baseAmount: BigInt.from(2000000),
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
            accountId: bankId,
            categoryId: Value(coffeeCatId),
            amount: BigInt.from(500000),
            baseAmount: BigInt.from(500000),
            type: 'EXPENSE',
            transactionTime: now,
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(true),
          ),
        );
      },
      act: (bloc) async {
        bloc.add(const HealthCardEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const HealthCardEvent.privacyToggled());
      },
      verify: (bloc) {
        expect(bloc.state, isA<HealthCardLoaded>());
        final loaded = bloc.state as HealthCardLoaded;
        expect(loaded.isPrivacyMasked, isTrue);
        expect(loaded.report.grade, equals(HealthGrade.a));
        expect(loaded.report.totalIncomeMinorUnits, equals(6000000));
        expect(loaded.report.totalExpenseMinorUnits, equals(2500000));
        expect(loaded.report.fixedExpenseBasisPoints, equals(8000));
        expect(loaded.report.wantsBasisPoints, equals(2000));
      },
    );
  });
}
