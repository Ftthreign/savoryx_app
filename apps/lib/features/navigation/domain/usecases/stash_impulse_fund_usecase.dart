import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/category/domain/repositories/category_repository.dart';
import 'package:savoryx/features/transaction/domain/entities/transaction_entity.dart';
import 'package:savoryx/features/transaction/domain/repositories/transaction_repository.dart';

/// Single-responsibility usecase to deflect impulse spending into a persistent SQLite Sinking Fund.
/// Automatically creates or updates the 'Celengan Impuls' vault account and records the audit transaction.
@lazySingleton
class StashImpulseFundUseCase {
  const StashImpulseFundUseCase(
    this._accountRepository,
    this._transactionRepository,
    this._categoryRepository,
  );

  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;

  static const String impulseVaultName = 'Celengan Impuls';
  static const String impulseCategoryName = 'Impulse Savings';
  static const Uuid _uuid = Uuid();

  Future<BigInt> call({int amountMinorUnits = 45000}) async {
    if (amountMinorUnits <= 0) {
      throw ArgumentError('Stash amount must be strictly greater than zero minor units');
    }

    final activeAccounts = await _accountRepository.getActiveAccounts();
    AccountEntity? vaultAccount = activeAccounts.cast<AccountEntity?>().firstWhere(
          (a) => a?.name == impulseVaultName,
          orElse: () => null,
        );

    final now = DateTime.now().toUtc();
    final categoryId = await _resolveOrCreateImpulseCategoryId(now);
    final BigInt updatedBalance;

    if (vaultAccount == null) {
      final newId = _uuid.v7();
      vaultAccount = AccountEntity(
        id: newId,
        name: impulseVaultName,
        type: AccountType.cash,
        currency: 'IDR',
        balance: amountMinorUnits,
        createdAt: now,
        updatedAt: now,
      );
      await _accountRepository.createAccount(vaultAccount);
      updatedBalance = BigInt.from(amountMinorUnits);
    } else {
      updatedBalance = BigInt.from(vaultAccount.balance + amountMinorUnits);
      await _accountRepository.updateBalance(vaultAccount.id, updatedBalance);
    }

    // Persist audit trail transaction in ledger with a valid category_id for backend sync
    final tx = TransactionEntity(
      id: _uuid.v7(),
      accountId: vaultAccount.id,
      categoryId: categoryId,
      amount: amountMinorUnits,
      type: TransactionType.income,
      note: 'Impulse Deflection Stash (Batal Beli)',
      transactionDate: now,
      createdAt: now,
      updatedAt: now,
    );
    await _transactionRepository.createTransaction(tx);

    return updatedBalance;
  }

  Future<String> _resolveOrCreateImpulseCategoryId(DateTime now) async {
    final categories = await _categoryRepository.getActiveCategories();
    final existing = categories.cast<CategoryEntity?>().firstWhere(
          (c) => c?.name == impulseCategoryName,
          orElse: () => null,
        );
    if (existing != null) {
      return existing.id;
    }

    final created = CategoryEntity(
      id: _uuid.v7(),
      name: impulseCategoryName,
      icon: 'shield',
      color: '#8DB355',
      isWants: false,
      createdAt: now,
      updatedAt: now,
    );
    await _categoryRepository.createCategory(created);
    return created.id;
  }
}
