import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/theme/app_theme.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/reconciliation/presentation/screens/reconciliation_wizard_screen.dart';

void main() {
  group('ReconciliationWizardScreen Widget Tests (Task #65)', () {
    final now = DateTime.utc(2026, 12, 1);
    final accounts = [
      AccountEntity(
        id: 'acc-1',
        name: 'Dompet Tunai',
        type: AccountType.cash,
        balance: 500000,
        createdAt: now,
        updatedAt: now,
      ),
      AccountEntity(
        id: 'acc-2',
        name: 'Rekening BCA',
        type: AccountType.bank,
        balance: 2000000,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    testWidgets('walks through all 4 steps and submits surplus reconciliation', (tester) async {
      ReconciliationWizardSubmission? submitted;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayLight(),
          home: ReconciliationWizardScreen(
            accounts: accounts,
            onConfirm: (result) => submitted = result,
          ),
        ),
      );

      // Step 1: Select Dompet Tunai (balance 500,000)
      expect(find.text('1. Pilih Akun'), findsOneWidget);
      await tester.tap(find.text('Dompet Tunai'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      // Step 2: Add +100k via accelerator -> 600,000
      expect(find.text('2. Input Saldo Fisik'), findsOneWidget);
      await tester.tap(find.text('+100k'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      // Step 3: Verify Surplus badge
      expect(find.text('3. Komparasi Selisih'), findsOneWidget);
      expect(find.text('Surplus (Selisih Lebih)'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      // Step 4: Confirm audit
      expect(find.text('4. Konfirmasi Audit'), findsOneWidget);
      expect(find.text('RECONCILIATION_ADJUSTMENT'), findsOneWidget);
      await tester.tap(find.text('Konfirmasi Audit'));
      await tester.pumpAndSettle();

      expect(submitted, isNotNull);
      expect(submitted!.account.id, equals('acc-1'));
      expect(submitted!.physicalBalance, equals(BigInt.from(600000)));
    });

    testWidgets('flags over-allocated vaults warning on deficit comparison step', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayDark(),
          home: ReconciliationWizardScreen(
            accounts: accounts,
            initialAccountId: 'acc-2',
            allocatedVaultsByAccount: {'acc-2': BigInt.from(1500000)},
            onConfirm: (_) {},
          ),
        ),
      );

      // Step 1 -> Step 2 (preselected acc-2, set physical balance to 1,000,000 via C then +500k x2)
      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+500k'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+500k'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjutkan'));
      await tester.pumpAndSettle();

      expect(find.text('Defisit (Selisih Kurang)'), findsOneWidget);
      expect(find.textContaining('Peringatan: Saldo fisik lebih kecil'), findsOneWidget);
    });
  });
}
