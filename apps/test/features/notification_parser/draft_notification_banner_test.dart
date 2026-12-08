import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/presentation/widgets/draft_notification_banner.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8, 12, 0);

  final accounts = <AccountEntity>[
    AccountEntity(
      id: 'acc-cash',
      name: 'Kas Tunai',
      type: AccountType.cash,
      balance: 100000,
      createdAt: now,
      updatedAt: now,
    ),
    AccountEntity(
      id: 'acc-bca',
      name: 'Rekening BCA',
      type: AccountType.bank,
      balance: 850000,
      createdAt: now,
      updatedAt: now,
    ),
    AccountEntity(
      id: 'acc-gopay',
      name: 'Dompet GoPay',
      type: AccountType.eWallet,
      balance: 200000,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final categories = <CategoryEntity>[
    CategoryEntity(
      id: 'cat-coffee',
      name: 'Ngopi & Kafe',
      icon: 'coffee',
      color: '#FFEA93',
      isWants: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];

  final sampleDrafts = <DraftTransactionEntity>[
    DraftTransactionEntity(
      id: 'draft-1',
      amountMinorUnits: 25000,
      merchant: 'Kopi Kenangan',
      sourceBank: 'BCA',
      sourcePackage: 'com.bca',
      transactionType: ParsedBankTxType.expense,
      rawText: 'Pembayaran QRIS sebesar Rp25.000 di Kopi Kenangan',
      suggestedCategoryId: 'cat-coffee',
      status: DraftStatus.pending,
      occurredAt: now,
      createdAt: now,
      updatedAt: now,
    ),
    DraftTransactionEntity(
      id: 'draft-2',
      amountMinorUnits: 50000,
      merchant: 'Indomaret',
      sourceBank: 'GoPay',
      sourcePackage: 'com.gojek.app',
      transactionType: ParsedBankTxType.expense,
      rawText: 'Bayar GoPay Rp50.000 di Indomaret',
      status: DraftStatus.pending,
      occurredAt: now.subtract(const Duration(minutes: 5)),
      createdAt: now,
      updatedAt: now,
    ),
  ];

  group('DraftNotificationBanner Widget Tests (Task #99)', () {
    testWidgets('renders nothing when drafts list is empty', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DraftNotificationBanner(
              drafts: const <DraftTransactionEntity>[],
              accounts: accounts,
              onApprove: (_, __, ___) {},
              onDismiss: (_) {},
            ),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey<String>('draft_notification_banner_card')),
        findsNothing,
      );
    });

    testWidgets(
        'renders pending draft details, preselects matching account, and triggers approve/dismiss callbacks',
        (tester) async {
      String? approvedDraftId;
      String? approvedAccountId;
      String? approvedCategoryId;
      String? dismissedDraftId;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: DraftNotificationBanner(
                drafts: sampleDrafts,
                accounts: accounts,
                categories: categories,
                onApprove: (draftId, accountId, categoryId) {
                  approvedDraftId = draftId;
                  approvedAccountId = accountId;
                  approvedCategoryId = categoryId;
                },
                onDismiss: (draftId) {
                  dismissedDraftId = draftId;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 Draf QRIS'), findsOneWidget);
      expect(find.text('BCA'), findsOneWidget);
      expect(find.text('Kopi Kenangan'), findsOneWidget);
      expect(find.text('Kategori saran: Ngopi & Kafe'), findsOneWidget);
      expect(find.textContaining('25.000'), findsOneWidget);

      // Default selection matches BCA; switch manually to GoPay chip and tap approve.
      await tester.tap(
        find.byKey(const ValueKey<String>('draft_account_chip_acc-gopay')),
      );
      await tester.pump();

      await tester.tap(
        find.byKey(const ValueKey<String>('draft_approve_button')),
      );
      await tester.pumpAndSettle();

      expect(approvedDraftId, equals('draft-1'));
      expect(approvedAccountId, equals('acc-gopay'));
      expect(approvedCategoryId, equals('cat-coffee'));

      await tester.tap(
        find.byKey(const ValueKey<String>('draft_dismiss_button')),
      );
      await tester.pumpAndSettle();

      expect(dismissedDraftId, equals('draft-1'));
    });

    testWidgets('uses preselected matching bank account directly on approve tap',
        (tester) async {
      String? approvedAccountId;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DraftNotificationBanner(
              drafts: <DraftTransactionEntity>[sampleDrafts.first],
              accounts: accounts,
              onApprove: (_, accountId, __) {
                approvedAccountId = accountId;
              },
              onDismiss: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('draft_approve_button')),
      );
      await tester.pumpAndSettle();

      expect(approvedAccountId, equals('acc-bca'));
    });
  });
}
