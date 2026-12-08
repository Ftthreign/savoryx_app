import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/category/domain/repositories/category_repository.dart';
import 'package:savoryx/features/category/domain/usecases/watch_categories_usecase.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/create_split_bill_usecase.dart';
import 'package:savoryx/features/transaction/presentation/widgets/rapid_input_modal.dart';

class _SplitFakeAccountRepository implements AccountRepository {
  _SplitFakeAccountRepository(this.accounts);

  final List<AccountEntity> accounts;

  @override
  Future<void> createAccount(AccountEntity account) async {}

  @override
  Future<void> deleteAccount(String id) async {}

  @override
  Future<AccountEntity?> getAccountById(String id) async =>
      accounts.where((a) => a.id == id).firstOrNull;

  @override
  Future<List<AccountEntity>> getActiveAccounts() async => accounts;

  @override
  Future<void> updateAccount(AccountEntity account) async {}

  @override
  Future<void> updateBalance(String id, BigInt newBalance) async {}

  @override
  Stream<List<AccountEntity>> watchActiveAccounts() => Stream.value(accounts);
}

class _SplitFakeCategoryRepository implements CategoryRepository {
  _SplitFakeCategoryRepository(this.categories);

  final List<CategoryEntity> categories;

  @override
  Future<void> createCategory(CategoryEntity category) async {}

  @override
  Future<void> deleteCategory(String id) async {}

  @override
  Future<List<CategoryEntity>> getActiveCategories() async => categories;

  @override
  Future<CategoryEntity?> getCategoryById(String id) async =>
      categories.where((c) => c.id == id).firstOrNull;

  @override
  Future<void> updateCategory(CategoryEntity category) async {}

  @override
  Stream<List<CategoryEntity>> watchActiveCategories() =>
      Stream.value(categories);

  @override
  Stream<List<CategoryEntity>> watchCategoriesByBudget({
    required bool isWants,
  }) =>
      Stream.value(categories.where((c) => c.isWants == isWants).toList());
}

class _FakeDebtRepository implements DebtRepository {
  final List<SplitBillRequest> recordedSplits = [];

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) =>
      const Stream.empty();

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {
    recordedSplits.add(request);
  }

  @override
  Future<DebtSettlementReceipt> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<DebtEntity> revertSettlement(DebtSettlementReceipt receipt) {
    throw UnimplementedError();
  }
}

void main() {
  late _FakeDebtRepository fakeDebtRepo;
  const accId = 'acc-bca-split';
  const catId = 'cat-food-split';

  setUp(() async {
    await getIt.reset();
    fakeDebtRepo = _FakeDebtRepository();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildHarness() {
    final now = DateTime.utc(2026, 12, 8);
    final accountRepo = _SplitFakeAccountRepository([
      AccountEntity(
        id: accId,
        name: 'BCA Checking',
        type: AccountType.bank,
        balance: 1000000,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    final categoryRepo = _SplitFakeCategoryRepository([
      CategoryEntity(
        id: catId,
        name: 'Food & Drink',
        icon: 'utensils',
        color: '#8DB355',
        isWants: false,
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: RapidInputModal(
            createSplitBillUseCase: CreateSplitBillUseCase(fakeDebtRepo),
            watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
            watchCategoriesUseCase: WatchCategoriesUseCase(categoryRepo),
          ),
        ),
      ),
    );
  }

  testWidgets('toggling Mark as Talangan reveals split bill controls and 50/50 preview',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('rapid_input_split_panel')), findsNothing);

    final toggleFinder = find.byKey(const Key('rapid_input_talangan_switch'));
    await tester.ensureVisible(toggleFinder);
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('rapid_input_split_panel')), findsOneWidget);
    expect(find.byKey(const Key('talangan_friend_name_field')), findsOneWidget);
    // Default modal amount is 85,000 -> 50/50 split gives 42.500 / 42.500
    expect(find.textContaining('42.500'), findsNWidgets(2));
  });

  testWidgets('validates friend name and custom share bounds before saving',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    final toggleFinder = find.byKey(const Key('rapid_input_talangan_switch'));
    await tester.ensureVisible(toggleFinder);
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    // Missing friend name shows inline error
    final saveButton = find.byKey(const Key('rapid_input_save_button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Please enter friend name.'), findsOneWidget);
    expect(fakeDebtRepo.recordedSplits, isEmpty);

    // Custom share > total bill (85,000) shows bounds error
    await tester.enterText(
      find.byKey(const Key('talangan_friend_name_field')),
      'Budi',
    );
    await tester.ensureVisible(
      find.byKey(const Key('talangan_mode_custom_chip')),
    );
    await tester.tap(find.byKey(const Key('talangan_mode_custom_chip')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('talangan_personal_share_field')),
      '100000',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Personal share cannot exceed total bill.'),
      findsNWidgets(2),
    );
    expect(fakeDebtRepo.recordedSplits, isEmpty);
  });

  testWidgets('submitting custom split bill invokes CreateSplitBillUseCase with deterministic split',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    final toggleFinder = find.byKey(const Key('rapid_input_talangan_switch'));
    await tester.ensureVisible(toggleFinder);
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('talangan_friend_name_field')),
      'Budi',
    );
    await tester.ensureVisible(
      find.byKey(const Key('talangan_mode_custom_chip')),
    );
    await tester.tap(find.byKey(const Key('talangan_mode_custom_chip')));
    await tester.pumpAndSettle();

    // Default bill is 85,000 -> personal 30,000, talangan 55,000
    await tester.enterText(
      find.byKey(const Key('talangan_personal_share_field')),
      '30000',
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Expense: Rp 30.000'), findsOneWidget);
    expect(find.text('Lent to Budi: Rp 55.000'), findsOneWidget);

    final saveButton = find.byKey(const Key('rapid_input_save_button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(fakeDebtRepo.recordedSplits, hasLength(1));
    final split = fakeDebtRepo.recordedSplits.first;
    expect(split.accountId, equals(accId));
    expect(split.categoryId, equals(catId));
    expect(split.personName, equals('Budi'));
    expect(split.personalShare, equals(BigInt.from(30000)));
    expect(split.talanganAmount, equals(BigInt.from(55000)));
  });

  testWidgets('100% lent mode sets personalShare to 0 and full amount as talangan',
      (tester) async {
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();

    final toggleFinder = find.byKey(const Key('rapid_input_talangan_switch'));
    await tester.ensureVisible(toggleFinder);
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('talangan_friend_name_field')),
      'Sari',
    );
    await tester.ensureVisible(
      find.byKey(const Key('talangan_mode_all_lent_chip')),
    );
    await tester.tap(find.byKey(const Key('talangan_mode_all_lent_chip')));
    await tester.pumpAndSettle();

    expect(find.text('Your Expense: Rp 0'), findsOneWidget);
    expect(find.text('Lent to Sari: Rp 85.000'), findsOneWidget);

    final saveButton = find.byKey(const Key('rapid_input_save_button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(fakeDebtRepo.recordedSplits, hasLength(1));
    expect(fakeDebtRepo.recordedSplits.first.personalShare, equals(BigInt.zero));
    expect(
      fakeDebtRepo.recordedSplits.first.talanganAmount,
      equals(BigInt.from(85000)),
    );
  });
}
