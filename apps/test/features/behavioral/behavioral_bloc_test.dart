import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/behavioral/data/repositories/behavioral_repository_impl.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';
import 'package:savoryx/features/behavioral/domain/usecases/cost_per_use_usecases.dart';
import 'package:savoryx/features/behavioral/domain/usecases/regret_audit_usecases.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_bloc.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_event.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_state.dart';
import 'package:savoryx/features/behavioral/presentation/widgets/cost_per_use_card.dart';
import 'package:savoryx/features/behavioral/presentation/widgets/regret_audit_card.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('BehavioralBloc Integration Tests (Task #111)', () {
    late AppDatabase db;
    late BehavioralRepositoryImpl repository;
    const uuid = Uuid();
    late String accountId;
    late String wantsCatId;
    late String dueTxId;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repository = BehavioralRepositoryImpl(db);

      final accounts = await db.accountDao.getAllActiveAccounts();
      accountId = accounts.first.id;
      final cats = await db.categoryDao.getAllActiveCategories();
      wantsCatId = cats.firstWhere((c) => c.isWants).id;

      dueTxId = uuid.v7();
      final now = DateTime.now().toUtc();
      await db.transactionDao.insertTransaction(
        LocalTransactionsCompanion.insert(
          id: dueTxId,
          accountId: accountId,
          categoryId: Value(wantsCatId),
          amount: BigInt.from(250000),
          baseAmount: BigInt.from(250000),
          type: 'EXPENSE',
          transactionTime: now.subtract(const Duration(days: 16)),
          note: const Value('Keyboard Mekanikal'),
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    BehavioralBloc buildBloc() {
      return BehavioralBloc(
        watchItemsUseCase: WatchCostPerUseItemsUseCase(repository),
        addItemUseCase: AddCostPerUseItemUseCase(repository),
        logUsageUseCase: LogItemUsageUseCase(repository),
        watchDueAuditsUseCase: WatchDueRegretAuditsUseCase(repository),
        watchSummaryUseCase: WatchRegretAuditSummaryUseCase(repository),
        submitVerdictUseCase: SubmitRegretVerdictUseCase(repository),
      );
    }

    blocTest<BehavioralBloc, BehavioralState>(
      'adds Cost-per-Use item, increments usage, and submits 14-day regret verdict',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const BehavioralEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(
          BehavioralEvent.addItemRequested(
            itemName: 'Jaket Gunung',
            purchasePriceMinorUnits: 900000,
            purchasedAt: DateTime.utc(2026, 12, 1),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final loaded = bloc.state as BehavioralLoaded;
        bloc.add(BehavioralEvent.logUsageRequested(loaded.items.first.id));
        bloc.add(
          BehavioralEvent.submitVerdictRequested(
            transactionId: dueTxId,
            verdict: RegretVerdict.satisfied,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
      },
      verify: (bloc) {
        final loaded = bloc.state as BehavioralLoaded;
        expect(loaded.items, hasLength(1));
        expect(loaded.items.first.usageCount, equals(2));
        expect(loaded.items.first.costPerUseMinorUnits, equals(450000));
        expect(loaded.dueRegretAudits, isEmpty);
        expect(loaded.auditSummary.totalAudited, equals(1));
        expect(loaded.auditSummary.satisfactionRateBasisPoints, equals(10000));
      },
    );
  });

  group('Behavioral Widget Tests (Task #111)', () {
    testWidgets('CostPerUseCard and RegretAuditCard trigger callbacks cleanly',
        (WidgetTester tester) async {
      bool loggedUsage = false;
      RegretVerdict? chosenVerdict;
      final now = DateTime.utc(2026, 12, 21);

      final item = CostPerUseItemEntity(
        id: 'item-1',
        itemName: 'Sepatu Lari',
        purchasePriceMinorUnits: 1000000,
        usageCount: 4,
        purchasedAt: now.subtract(const Duration(days: 20)),
        createdAt: now,
        updatedAt: now,
      );

      final due = DueRegretTransactionEntity(
        transactionId: 'tx-wants-1',
        amountMinorUnits: 150000,
        currency: 'IDR',
        categoryName: 'Belanja & Hobi',
        note: 'Mousepad XL',
        transactionTime: now.subtract(const Duration(days: 15)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: <Widget>[
                  CostPerUseCard(
                    item: item,
                    onLogUsage: () => loggedUsage = true,
                  ),
                  const SizedBox(height: 12.0),
                  RegretAuditCard(
                    dueTransaction: due,
                    onSelectVerdict: (verdict) => chosenVerdict = verdict,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('250.000 / pakai'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('cost_per_use_increment_item-1')),
      );
      await tester.pumpAndSettle();
      expect(loggedUsage, isTrue);

      await tester.tap(
        find.byKey(const ValueKey<String>('regret_verdict_tx-wants-1_regret')),
      );
      await tester.pumpAndSettle();
      expect(chosenVerdict, equals(RegretVerdict.regret));
    });
  });
}
