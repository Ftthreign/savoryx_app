import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/category/domain/repositories/category_repository.dart';
import 'package:savoryx/features/navigation/domain/usecases/stash_impulse_fund_usecase.dart';
import 'package:savoryx/features/transaction/domain/entities/transaction_entity.dart';
import 'package:savoryx/features/transaction/domain/repositories/transaction_repository.dart';

class FakeAccountRepo implements AccountRepository {
  final List<AccountEntity> accounts = [];

  @override
  Future<List<AccountEntity>> getActiveAccounts() async =>
      accounts.where((a) => a.deletedAt == null).toList();

  @override
  Stream<List<AccountEntity>> watchActiveAccounts() =>
      Stream.value(accounts.where((a) => a.deletedAt == null).toList());

  @override
  Future<AccountEntity?> getAccountById(String id) async =>
      accounts.cast<AccountEntity?>().firstWhere((a) => a?.id == id, orElse: () => null);

  @override
  Future<void> createAccount(AccountEntity account) async {
    accounts.add(account);
  }

  @override
  Future<void> updateAccount(AccountEntity account) async {
    final idx = accounts.indexWhere((a) => a.id == account.id);
    if (idx != -1) accounts[idx] = account;
  }

  @override
  Future<void> updateBalance(String id, BigInt newBalance) async {
    final idx = accounts.indexWhere((a) => a.id == id);
    if (idx != -1) {
      accounts[idx] = accounts[idx].copyWith(balance: newBalance.toInt());
    }
  }

  @override
  Future<void> deleteAccount(String id) async {
    final idx = accounts.indexWhere((a) => a.id == id);
    if (idx != -1) {
      accounts[idx] = accounts[idx].copyWith(deletedAt: DateTime.now().toUtc());
    }
  }
}

class FakeTransactionRepo implements TransactionRepository {
  final List<TransactionEntity> transactions = [];

  @override
  Future<void> createTransaction(TransactionEntity transaction) async {
    transactions.add(transaction);
  }

  @override
  Stream<List<TransactionEntity>> watchRecentTransactions({int limit = 50}) =>
      Stream.value(transactions);

  @override
  Future<void> deleteTransaction(String id) async {
    transactions.removeWhere((t) => t.id == id);
  }

  @override
  Future<TransactionEntity?> getTransactionById(String id) async =>
      transactions.cast<TransactionEntity?>().firstWhere((t) => t?.id == id, orElse: () => null);
}

class FakeCategoryRepo implements CategoryRepository {
  final List<CategoryEntity> categories = [];

  @override
  Future<List<CategoryEntity>> getActiveCategories() async =>
      categories.where((c) => c.deletedAt == null).toList();

  @override
  Stream<List<CategoryEntity>> watchActiveCategories() =>
      Stream.value(categories.where((c) => c.deletedAt == null).toList());

  @override
  Stream<List<CategoryEntity>> watchCategoriesByBudget({required bool isWants}) =>
      Stream.value(
        categories.where((c) => c.deletedAt == null && c.isWants == isWants).toList(),
      );

  @override
  Future<CategoryEntity?> getCategoryById(String id) async =>
      categories.cast<CategoryEntity?>().firstWhere((c) => c?.id == id, orElse: () => null);

  @override
  Future<void> createCategory(CategoryEntity category) async {
    categories.add(category);
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    final idx = categories.indexWhere((c) => c.id == category.id);
    if (idx != -1) categories[idx] = category;
  }

  @override
  Future<void> deleteCategory(String id) async {
    categories.removeWhere((c) => c.id == id);
  }
}

void main() {
  group('StashImpulseFundUseCase Integration Tests', () {
    late FakeAccountRepo accountRepo;
    late FakeTransactionRepo transactionRepo;
    late FakeCategoryRepo categoryRepo;
    late StashImpulseFundUseCase useCase;

    setUp(() {
      accountRepo = FakeAccountRepo();
      transactionRepo = FakeTransactionRepo();
      categoryRepo = FakeCategoryRepo();
      useCase = StashImpulseFundUseCase(accountRepo, transactionRepo, categoryRepo);
    });

    test('creates Celengan Impuls account on first stash and records ledger transaction with valid categoryId', () async {
      final updatedBalance = await useCase(amountMinorUnits: 45000);

      expect(updatedBalance, equals(BigInt.from(45000)));
      expect(accountRepo.accounts.length, equals(1));
      expect(accountRepo.accounts.first.name, equals('Celengan Impuls'));
      expect(accountRepo.accounts.first.balance, equals(45000));

      expect(categoryRepo.categories.length, equals(1));
      expect(categoryRepo.categories.first.name, equals(StashImpulseFundUseCase.impulseCategoryName));

      expect(transactionRepo.transactions.length, equals(1));
      expect(transactionRepo.transactions.first.amount, equals(45000));
      expect(transactionRepo.transactions.first.categoryId, equals(categoryRepo.categories.first.id));
      expect(transactionRepo.transactions.first.note, contains('Batal Beli'));
    });

    test('increments existing Celengan Impuls balance atomically and reuses system category', () async {
      await useCase(amountMinorUnits: 45000);
      final secondStash = await useCase(amountMinorUnits: 45000);

      expect(secondStash, equals(BigInt.from(90000)));
      expect(accountRepo.accounts.length, equals(1));
      expect(accountRepo.accounts.first.balance, equals(90000));
      expect(categoryRepo.categories.length, equals(1));
      expect(transactionRepo.transactions.length, equals(2));
      expect(transactionRepo.transactions[1].categoryId, equals(categoryRepo.categories.first.id));
    });

    test('throws ArgumentError on zero or negative stash amount', () async {
      expect(() => useCase(amountMinorUnits: 0), throwsA(isA<ArgumentError>()));
      expect(() => useCase(amountMinorUnits: -100), throwsA(isA<ArgumentError>()));
    });
  });
}
