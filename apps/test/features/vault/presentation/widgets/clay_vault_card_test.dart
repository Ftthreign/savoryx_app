import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/theme/app_theme.dart';
import 'package:savoryx/features/vault/presentation/widgets/clay_vault_card.dart';

void main() {
  group('ClayVaultCard Widget Tests (Task #63)', () {
    testWidgets('renders vault details, progress percentage, countdown, and action buttons', (tester) async {
      var allocateTapped = false;
      var withdrawTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayLight(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClayVaultCard(
                name: 'Emergency Fund',
                currentBalance: BigInt.from(36000000),
                targetAmount: BigInt.from(50000000),
                targetDate: DateTime.utc(2026, 12, 31),
                referenceDate: DateTime.utc(2026, 12, 1),
                onAllocate: () => allocateTapped = true,
                onWithdraw: () => withdrawTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Emergency Fund'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('30 hari lagi'), findsOneWidget);
      expect(find.text('Alokasikan Dana'), findsOneWidget);
      expect(find.text('Tarik Saldo'), findsOneWidget);

      await tester.tap(find.text('Alokasikan Dana'));
      await tester.pumpAndSettle();
      expect(allocateTapped, isTrue);

      await tester.tap(find.text('Tarik Saldo'));
      await tester.pumpAndSettle();
      expect(withdrawTapped, isTrue);
    });

    testWidgets('renders cleanly on narrow 320px dark mode viewport without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayDark(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: ClayVaultCard(
                name: 'Annual Vehicle Tax & Insurance Reserve',
                currentBalance: BigInt.from(2500000),
                targetAmount: BigInt.from(5000000),
                isLocked: true,
                onAllocate: () {},
                onWithdraw: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Terkunci'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disables withdraw callback when vault is locked', (tester) async {
      var withdrawTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.clayLight(),
          home: Scaffold(
            body: ClayVaultCard(
              name: 'Locked Tax Vault',
              currentBalance: BigInt.from(1000000),
              targetAmount: BigInt.from(2000000),
              isLocked: true,
              onAllocate: () {},
              onWithdraw: () => withdrawTapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tarik Saldo'));
      await tester.pumpAndSettle();
      expect(withdrawTapped, isFalse);
    });
  });
}
