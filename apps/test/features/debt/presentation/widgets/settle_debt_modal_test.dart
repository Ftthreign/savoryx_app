import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/repositories/account_repository.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/debt/presentation/widgets/settle_debt_modal.dart';

class _FakeSettleAccountRepository implements AccountRepository {
  _FakeSettleAccountRepository(this.accounts);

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

class _FakeSettleDebtRepository implements DebtRepository {
  String? settledDebtId;
  String? settledAccountId;
  BigInt? settledAmount;

  @override
  Future<void> createSplitBillTransaction(SplitBillRequest request) async {}

  @override
  Stream<List<DebtEntity>> watchDebts({
    DebtType? type,
    bool includeSettled = false,
  }) =>
      const Stream.empty();

  @override
  Future<DebtSettlementReceipt> settleDebt({
    required String debtId,
    required String accountId,
    BigInt? amount,
  }) async {
    settledDebtId = debtId;
    settledAccountId = accountId;
    settledAmount = amount;
    final now = DateTime.utc(2026, 12, 8);
    return DebtSettlementReceipt(
      debt: DebtEntity(
        id: debtId,
        personName: 'Andi',
        type: DebtType.lent,
        totalAmount: BigInt.from(150000),
        remainingAmount: BigInt.zero,
        isSettled: true,
        createdAt: now,
        updatedAt: now,
      ),
      accountId: accountId,
      settledAmount: amount ?? BigInt.from(150000),
      settlementTransactionId: 'tx-settle-1',
    );
  }

  @override
  Future<DebtEntity> revertSettlement(DebtSettlementReceipt receipt) {
    throw UnimplementedError();
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 8);

  List<AccountEntity> sampleAccounts() => [
        AccountEntity(
          id: 'acc-kas',
          name: 'Kas Tunai',
          type: AccountType.cash,
          balance: 100000,
          createdAt: now,
          updatedAt: now,
        ),
        AccountEntity(
          id: 'acc-bca',
          name: 'BCA Main',
          type: AccountType.bank,
          balance: 1500000,
          createdAt: now,
          updatedAt: now,
        ),
      ];

  group('SettleDebtModal Widget Tests', () {
    testWidgets('one-tap Lunas Penuh settles full remaining amount against selected account',
        (tester) async {
      final debtRepo = _FakeSettleDebtRepository();
      final accountRepo = _FakeSettleAccountRepository(sampleAccounts());

      final debt = DebtEntity(
        id: 'debt-lent-1',
        accountId: 'acc-bca',
        personName: 'Andi',
        type: DebtType.lent,
        totalAmount: BigInt.from(150000),
        remainingAmount: BigInt.from(150000),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettleDebtModal(
              debt: debt,
              watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
              settleDebtUseCase: SettleDebtUseCase(debtRepo),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('settle_confirm_button')));
      await tester.tap(find.byKey(const Key('settle_confirm_button')));
      await tester.pumpAndSettle();

      expect(debtRepo.settledDebtId, equals('debt-lent-1'));
      expect(debtRepo.settledAccountId, equals('acc-bca'));
      expect(debtRepo.settledAmount, equals(BigInt.from(150000)));
    });

    testWidgets('Bayar Sebagian allows partial settlement via ClayKeypad and blocks excess',
        (tester) async {
      final debtRepo = _FakeSettleDebtRepository();
      final accountRepo = _FakeSettleAccountRepository(sampleAccounts());

      final debt = DebtEntity(
        id: 'debt-lent-2',
        accountId: 'acc-bca',
        personName: 'Budi',
        type: DebtType.lent,
        totalAmount: BigInt.from(200000),
        remainingAmount: BigInt.from(200000),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettleDebtModal(
              debt: debt,
              watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
              settleDebtUseCase: SettleDebtUseCase(debtRepo),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('settle_mode_partial_chip')));
      await tester.pumpAndSettle();

      // Clear and type 250000 (> remaining 200000) to assert bounds warning
      await tester.ensureVisible(find.byKey(const Key('clay_key_clear')));
      await tester.tap(find.byKey(const Key('clay_key_clear')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clay_key_2')));
      await tester.tap(find.byKey(const Key('clay_key_5')));
      await tester.tap(find.byKey(const Key('clay_key_0')));
      await tester.tap(find.byKey(const Key('clay_key_000')));
      await tester.pumpAndSettle();

      expect(find.text('Nominal melebihi sisa tagihan.'), findsOneWidget);

      // Clear and type valid partial 75000
      await tester.tap(find.byKey(const Key('clay_key_clear')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('clay_key_7')));
      await tester.tap(find.byKey(const Key('clay_key_5')));
      await tester.tap(find.byKey(const Key('clay_key_000')));
      await tester.pumpAndSettle();

      expect(find.text('Rp 75.000'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('settle_confirm_button')));
      await tester.tap(find.byKey(const Key('settle_confirm_button')));
      await tester.pumpAndSettle();

      expect(debtRepo.settledAmount, equals(BigInt.from(75000)));
    });

    testWidgets('BORROWED debt displays warning when selected account balance is insufficient',
        (tester) async {
      final debtRepo = _FakeSettleDebtRepository();
      final accountRepo = _FakeSettleAccountRepository(sampleAccounts());

      // Defaults to acc-kas (balance 100,000), while debt is 250,000
      final debt = DebtEntity(
        id: 'debt-borrowed-1',
        accountId: 'acc-kas',
        personName: 'Candra',
        type: DebtType.borrowed,
        totalAmount: BigInt.from(250000),
        remainingAmount: BigInt.from(250000),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettleDebtModal(
              debt: debt,
              watchAccountsUseCase: WatchAccountsUseCase(accountRepo),
              settleDebtUseCase: SettleDebtUseCase(debtRepo),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('settle_insufficient_balance_warning')),
        findsOneWidget,
      );

      // Tapping confirm does nothing while insufficient
      await tester.ensureVisible(find.byKey(const Key('settle_confirm_button')));
      await tester.tap(find.byKey(const Key('settle_confirm_button')));
      await tester.pump();
      expect(debtRepo.settledDebtId, isNull);

      // Switching to acc-bca (1,500,000) clears warning and allows settle
      await tester.ensureVisible(
        find.byKey(const Key('settle_account_chip_acc-bca')),
      );
      await tester.tap(find.byKey(const Key('settle_account_chip_acc-bca')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('settle_insufficient_balance_warning')),
        findsNothing,
      );

      await tester.ensureVisible(find.byKey(const Key('settle_confirm_button')));
      await tester.tap(find.byKey(const Key('settle_confirm_button')));
      await tester.pumpAndSettle();
      expect(debtRepo.settledAccountId, equals('acc-bca'));
    });
  });
}
