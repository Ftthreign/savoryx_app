import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/presentation/widgets/clay_debt_card.dart';

void main() {
  group('ClayDebtCard Widget Tests', () {
    final now = DateTime.utc(2026, 12, 8);

    testWidgets('renders LENT card with contact initials, amount, and Settle Debt action',
        (tester) async {
      bool settledTapped = false;
      final debt = DebtEntity(
        id: 'debt-1',
        personName: 'Andi Pratama',
        type: DebtType.lent,
        totalAmount: BigInt.from(150000),
        remainingAmount: BigInt.from(100000),
        dueDate: DateTime.utc(2026, 12, 15),
        note: 'Split dinner',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClayDebtCard(
                debt: debt,
                referenceDate: now,
                onSettle: () => settledTapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('AP'), findsOneWidget);
      expect(find.text('Andi Pratama'), findsOneWidget);
      expect(find.text('LENT'), findsOneWidget);
      expect(find.text('Rp 100.000'), findsOneWidget);
      expect(find.text('Sisa dari total Rp 150.000'), findsOneWidget);
      expect(find.text('Split dinner'), findsOneWidget);
      expect(find.textContaining('Due •'), findsOneWidget);

      await tester.tap(find.byKey(const Key('settle_debt_btn_debt-1')));
      await tester.pump();
      expect(settledTapped, isTrue);
    });

    testWidgets('renders overdue warning badge for past-due BORROWED debt',
        (tester) async {
      final debt = DebtEntity(
        id: 'debt-2',
        personName: 'Budi',
        type: DebtType.borrowed,
        totalAmount: BigInt.from(250000),
        remainingAmount: BigInt.from(250000),
        dueDate: DateTime.utc(2026, 12, 1),
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClayDebtCard(
              debt: debt,
              referenceDate: now,
              onSettle: () {},
            ),
          ),
        ),
      );

      expect(find.text('BU'), findsOneWidget);
      expect(find.text('BORROWED'), findsOneWidget);
      expect(find.textContaining('Overdue •'), findsOneWidget);
    });

    testWidgets('renders Lunas badge and hides Settle Debt when settled + respects privacy mask',
        (tester) async {
      final debt = DebtEntity(
        id: 'debt-3',
        personName: 'Citra Dewi',
        type: DebtType.lent,
        totalAmount: BigInt.from(300000),
        remainingAmount: BigInt.zero,
        isSettled: true,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ClayDebtCard(
              debt: debt,
              isPrivacyMasked: true,
              onSettle: () {},
            ),
          ),
        ),
      );

      expect(find.text('Lunas'), findsOneWidget);
      expect(find.text(AppConstants.privacyMask), findsOneWidget);
      expect(find.byKey(const Key('settle_debt_btn_debt-3')), findsNothing);
    });
  });
}
