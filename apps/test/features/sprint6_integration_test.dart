import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/utils/split_calculator.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:savoryx/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:savoryx/features/budget/domain/entities/budget_entity.dart';
import 'package:savoryx/features/budget/domain/repositories/budget_repository.dart';
import 'package:savoryx/features/budget/domain/usecases/calculate_rolling_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/get_daily_safe_to_spend_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/upsert_budget_usecase.dart';
import 'package:savoryx/features/budget/domain/usecases/watch_budgets_by_period_usecase.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_bloc.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_event.dart';
import 'package:savoryx/features/budget/presentation/bloc/budget_state.dart';
import 'package:savoryx/features/budget/presentation/widgets/daily_safe_to_spend_card.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/category/domain/repositories/category_repository.dart';
import 'package:savoryx/features/category/domain/usecases/get_categories_usecase.dart';
import 'package:savoryx/features/debt/data/datasources/debt_local_datasource.dart';
import 'package:savoryx/features/debt/data/repositories/debt_repository_impl.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/create_split_bill_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/revert_settlement_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/watch_active_debts_usecase.dart';
import 'package:savoryx/features/navigation/domain/usecases/calculate_safe_to_spend_usecase.dart';
import 'package:savoryx/features/navigation/domain/usecases/stash_impulse_fund_usecase.dart';
import 'package:savoryx/features/navigation/presentation/bloc/overview_bloc.dart';
import 'package:savoryx/features/navigation/presentation/bloc/overview_event.dart';
import 'package:savoryx/features/navigation/presentation/widgets/overview_tab.dart';
import 'package:savoryx/features/transaction/domain/entities/transaction_entity.dart';
import 'package:savoryx/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:savoryx/features/transaction/domain/usecases/watch_recent_transactions_usecase.dart';

class _InMemoryAccountRepo implements AccountRepository {
  final List<AccountEntity> _accounts = [
    AccountEntity(
      id: 'acc-1',
      name: 'BCA Main',
      type: AccountType.bank,
      balance: 2000000,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    ),
  ];

  @override
  Future<void> createAccount(AccountEntity account) async {}
  @override
  Future<void> deleteAccount(String id) async {}
  @override
  Future<AccountEntity?> getAccountById(String id) async => _accounts.firstOrNull;
  @override
  Future<List<AccountEntity>> getActiveAccounts() async => _accounts;
  @override
  Future<void> updateAccount(AccountEntity account) async {}
  @override
  Future<void> updateBalance(String id, BigInt newBalance) async {}
  @override
  Stream<List<AccountEntity>> watchActiveAccounts() => Stream.value(_accounts);
}

class _InMemoryCategoryRepo implements CategoryRepository {
  final List<CategoryEntity> _categories = [
    CategoryEntity(
      id: 'cat-food',
      name: 'Food & Drink',
      icon: 'utensils',
      color: '#8DB355',
      isWants: false,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    ),
  ];

  @override
  Future<void> createCategory(CategoryEntity category) async {}
  @override
  Future<void> deleteCategory(String id) async {}
  @override
  Future<List<CategoryEntity>> getActiveCategories() async => _categories;
  @override
  Future<CategoryEntity?> getCategoryById(String id) async =>
      _categories.firstOrNull;
  @override
  Future<void> updateCategory(CategoryEntity category) async {}
  @override
  Stream<List<CategoryEntity>> watchActiveCategories() =>
      Stream.value(_categories);
  @override
  Stream<List<CategoryEntity>> watchCategoriesByBudget({
    required bool isWants,
  }) =>
      Stream.value(_categories.where((c) => c.isWants == isWants).toList());
}

class _InMemoryTxRepo implements TransactionRepository {
  @override
  Future<void> createTransaction(TransactionEntity transaction) async {}
  @override
  Future<void> deleteTransaction(String id) async {}
  @override
  Future<TransactionEntity?> getTransactionById(String id) async => null;
  @override
  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 50}) =>
      Stream.value(const []);
}

class _InMemoryBudgetRepo implements BudgetRepository {
  final List<BudgetEntity> items = [
    BudgetEntity(
      id: 'b-dec',
      categoryId: 'cat-food',
      period: '2026-12',
      allocatedAmount: BigInt.from(3000000),
      spentAmount: BigInt.from(600000),
      rolloverAmount: BigInt.from(300000),
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    ),
  ];
  final _ctrl = StreamController<List<BudgetEntity>>.broadcast();

  @override
  Future<List<BudgetEntity>> getBudgetsByPeriod(String period) async =>
      items.where((b) => b.period == period && b.isActive).toList();

  @override
  Stream<List<BudgetEntity>> watchBudgetsByPeriod(String period) {
    // ignore: close_sinks
    late StreamController<List<BudgetEntity>> controller;
    StreamSubscription<List<BudgetEntity>>? sub;
    controller = StreamController<List<BudgetEntity>>.broadcast(
      onListen: () {
        controller.add(
          items.where((b) => b.period == period && b.isActive).toList(),
        );
        sub = _ctrl.stream.listen(
          (list) => controller.add(
            list.where((b) => b.period == period && b.isActive).toList(),
          ),
        );
      },
      onCancel: () {
        sub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<BudgetEntity> upsertBudget(BudgetEntity budget) async {
    final idx = items.indexWhere(
      (b) => b.period == budget.period && b.categoryId == budget.categoryId,
    );
    if (idx >= 0) {
      items[idx] = budget.copyWith(id: items[idx].id);
    } else {
      items.add(budget);
    }
    _ctrl.add(List<BudgetEntity>.from(items));
    return budget;
  }

  @override
  Future<BudgetEntity> updateRolloverAmount({
    required String budgetId,
    required BigInt rolloverAmount,
  }) async {
    final idx = items.indexWhere((b) => b.id == budgetId);
    final updated = items[idx].copyWith(rolloverAmount: rolloverAmount);
    items[idx] = updated;
    _ctrl.add(List<BudgetEntity>.from(items));
    return updated;
  }

  void dispose() => _ctrl.close();
}

void main() {
  group('Sprint 6 End-to-End SQLite Pipeline (Drift)', () {
    late AppDatabase db;
    const accId = 'acc-e2e';
    const catId = 'cat-e2e';

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.utc(2026, 12, 1);

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accId,
          name: 'BCA Main',
          type: 'BANK',
          balance: Value(BigInt.from(1000000)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.categoryDao.insertCategory(
        LocalCategoriesCompanion.insert(
          id: catId,
          name: 'Food & Drink',
          icon: 'utensils',
          color: '#8DB355',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Seed November budget (2,000,000 allocated, 1,500,000 spent -> 500k surplus)
      await db.budgetDao.upsertBudget(
        LocalBudgetsCompanion.insert(
          id: 'b-nov',
          categoryId: catId,
          period: '2026-11',
          allocatedAmount: BigInt.from(2000000),
          spentAmount: Value(BigInt.from(1500000)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      // Seed December budget (3,000,000 base)
      await db.budgetDao.upsertBudget(
        LocalBudgetsCompanion.insert(
          id: 'b-dec',
          categoryId: catId,
          period: '2026-12',
          allocatedAmount: BigInt.from(3000000),
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    tearDown(() async => db.close());

    test('Split bill -> Debt list -> Settle -> Undo -> Balance & Budget Spent reconcile', () async {
      final debtRepo = DebtRepositoryImpl(DebtLocalDataSourceImpl(db));
      final createSplit = CreateSplitBillUseCase(debtRepo);
      final watchDebts = WatchActiveDebtsUseCase(debtRepo);
      final settleDebt = SettleDebtUseCase(debtRepo);
      final revertSettlement = RevertSettlementUseCase(debtRepo);

      final split = SplitCalculator.splitEqual(totalAmount: BigInt.from(150000));
      await createSplit(
        SplitBillRequest(
          accountId: accId,
          categoryId: catId,
          personName: 'Andi',
          personalShare: split.personalShare,
          talanganAmount: split.talanganAmount,
          transactionTime: DateTime.utc(2026, 12, 8),
        ),
      );

      // Account drops full 150k -> 850,000; December budget spent gains personal 75k
      var account = await db.accountDao.getAccountById(accId);
      expect(account!.balance, equals(BigInt.from(850000)));
      var decBudget = await db.budgetDao.getBudgetByPeriodAndCategory(
        period: '2026-12',
        categoryId: catId,
      );
      expect(decBudget!.spentAmount, equals(BigInt.from(75000)));

      // Debt appears in stream
      final activeDebts = await watchDebts().first;
      expect(activeDebts.length, equals(1));
      expect(activeDebts.first.personName, equals('Andi'));
      expect(activeDebts.first.remainingAmount, equals(BigInt.from(75000)));

      // Settle debt adds +75k back -> 925,000 (net -75k personal spend)
      final receipt = await settleDebt(
        debtId: activeDebts.first.id,
        accountId: accId,
      );
      expect(receipt.debt.isSettled, isTrue);
      account = await db.accountDao.getAccountById(accId);
      expect(account!.balance, equals(BigInt.from(925000)));

      // Undo settlement reverts balance & debt
      final reverted = await revertSettlement(receipt);
      expect(reverted.isSettled, isFalse);
      account = await db.accountDao.getAccountById(accId);
      expect(account!.balance, equals(BigInt.from(850000)));

      // Rollover from November carries +500,000 into December (3,500,000 effective)
      final budgetRepo = BudgetRepositoryImpl(BudgetLocalDataSourceImpl(db));
      final budgetBloc = BudgetBloc(
        watchBudgetsByPeriodUseCase: WatchBudgetsByPeriodUseCase(budgetRepo),
        upsertBudgetUseCase: UpsertBudgetUseCase(budgetRepo),
        calculateRollingBudgetUseCase: CalculateRollingBudgetUseCase(budgetRepo),
        getDailySafeToSpendUseCase: GetDailySafeToSpendUseCase(budgetRepo),
      );

      budgetBloc.add(
        BudgetEvent.loadPeriod(
          period: '2026-12',
          referenceDate: DateTime.utc(2026, 12, 12),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));

      budgetBloc.add(
        const BudgetEvent.applyRolloverRequested(
          targetPeriod: '2026-12',
          priorPeriod: '2026-11',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(budgetBloc.state, isA<BudgetLoaded>());
      final loaded = budgetBloc.state as BudgetLoaded;
      expect(loaded.runway.totalEffectiveBudget, equals(BigInt.from(3500000)));
      expect(loaded.runway.totalSpent, equals(BigInt.from(75000)));
      expect(loaded.runway.totalRolloverApplied, equals(BigInt.from(500000)));

      await budgetBloc.close();
    });
  });

  group('Sprint 6 OverviewTab + BudgetSetupSheet UI Integration', () {
    late _InMemoryBudgetRepo budgetRepo;
    late _InMemoryCategoryRepo categoryRepo;

    setUp(() async {
      await getIt.reset();
      budgetRepo = _InMemoryBudgetRepo();
      categoryRepo = _InMemoryCategoryRepo();
      getIt.registerSingleton<GetCategoriesUseCase>(
        GetCategoriesUseCase(categoryRepo),
      );
    });

    tearDown(() async {
      budgetRepo.dispose();
      await getIt.reset();
    });

    testWidgets('OverviewTab renders DailySafeToSpendCard, quick buttons, and opens BudgetSetupSheet',
        (tester) async {
      final accountRepo = _InMemoryAccountRepo();
      final txRepo = _InMemoryTxRepo();

      final overviewBloc = OverviewBloc(
        watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
        watchRecentTransactionsUseCase: WatchRecentTransactionsUseCase(txRepo),
        calculateSafeToSpendUseCase: const CalculateSafeToSpendUseCase(),
        stashImpulseFundUseCase: StashImpulseFundUseCase(
          accountRepo,
          txRepo,
          categoryRepo,
        ),
      )..add(const OverviewLoadStarted());

      final budgetBloc = BudgetBloc(
        watchBudgetsByPeriodUseCase: WatchBudgetsByPeriodUseCase(budgetRepo),
        upsertBudgetUseCase: UpsertBudgetUseCase(budgetRepo),
        calculateRollingBudgetUseCase: CalculateRollingBudgetUseCase(budgetRepo),
        getDailySafeToSpendUseCase: GetDailySafeToSpendUseCase(budgetRepo),
      )..add(
          BudgetEvent.loadPeriod(
            period: '2026-12',
            referenceDate: DateTime.utc(2026, 12, 12),
          ),
        );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OverviewTab(
              bloc: overviewBloc,
              budgetBloc: budgetBloc,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('overview_peer_debt_button')), findsOneWidget);
      expect(find.byKey(const Key('overview_budget_setup_button')), findsOneWidget);
      expect(find.byType(DailySafeToSpendCard), findsOneWidget);

      // Open BudgetSetupSheet and update December budget allocation to 4,500,000
      await tester.ensureVisible(
        find.byKey(const Key('overview_budget_setup_button')),
      );
      await tester.tap(find.byKey(const Key('overview_budget_setup_button')));
      await tester.pumpAndSettle();

      expect(find.text('Atur Anggaran Bulanan'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('budget_amount_field')),
        '4500000',
      );
      await tester.ensureVisible(find.byKey(const Key('budget_save_button')));
      await tester.tap(find.byKey(const Key('budget_save_button')));
      await tester.pumpAndSettle();

      expect(
        budgetRepo.items.first.allocatedAmount,
        equals(BigInt.from(4500000)),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      addTearDown(overviewBloc.close);
      addTearDown(budgetBloc.close);
    });
  });
}
