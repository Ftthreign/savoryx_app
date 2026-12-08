import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/theme/app_theme.dart';
import 'package:savoryx/features/vault/presentation/widgets/vault_allocation_modal.dart';

void main() {
  group('VaultAllocationModal Widget Tests (Task #64)', () {
    testWidgets('allows allocation within Safe-to-Spend limit via Max chip', (tester) async {
      BigInt? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayLight(),
          home: Scaffold(
            body: VaultAllocationModal(
              vaultName: 'Emergency Fund',
              mode: VaultTransferMode.allocate,
              availableLimit: BigInt.from(400000),
              onConfirm: (amount) => confirmed = amount,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Max'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alokasikan Dana'));
      await tester.pumpAndSettle();

      expect(confirmed, equals(BigInt.from(400000)));
    });

    testWidgets('shows inline validation error and blocks submit when exceeding limit', (tester) async {
      BigInt? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayLight(),
          home: Scaffold(
            body: VaultAllocationModal(
              vaultName: 'Holiday',
              mode: VaultTransferMode.allocate,
              availableLimit: BigInt.from(100000),
              onConfirm: (amount) => confirmed = amount,
            ),
          ),
        ),
      );

      // Tap +500k accelerator chip -> 500,000 > 100,000 limit
      await tester.tap(find.text('+500k'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Nominal melebihi batas tersedia'), findsOneWidget);

      await tester.tap(find.text('Alokasikan Dana'));
      await tester.pumpAndSettle();
      expect(confirmed, isNull);
    });

    testWidgets('withdraw mode submits valid keypad amount', (tester) async {
      BigInt? withdrawn;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayDark(),
          home: Scaffold(
            body: VaultAllocationModal(
              vaultName: 'Tax Reserve',
              mode: VaultTransferMode.withdraw,
              availableLimit: BigInt.from(250000),
              onConfirm: (amount) => withdrawn = amount,
            ),
          ),
        ),
      );

      await tester.tap(find.text('+50k'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tarik Saldo'));
      await tester.pumpAndSettle();

      expect(withdrawn, equals(BigInt.from(50000)));
    });
  });
}
