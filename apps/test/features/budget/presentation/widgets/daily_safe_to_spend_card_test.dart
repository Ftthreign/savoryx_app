import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';
import 'package:savoryx/features/budget/presentation/widgets/daily_safe_to_spend_card.dart';

void main() {
  group('DailySafeToSpendCard Widget Tests', () {
    testWidgets('renders Hemat status, animated daily amount, and rollover label',
        (tester) async {
      final rollover = BudgetRolloverEngine.computeRollover(
        baseAllocated: BigInt.from(3000000),
        priorAllocated: BigInt.from(3000000),
        priorSpent: BigInt.from(2500000),
      );
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: rollover.effectiveBudget,
        currentSpent: BigInt.from(700000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: DailySafeToSpendCard(
                runway: runway,
                appliedRollover: rollover.appliedRollover,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Remaining 3,500,000 - 700,000 = 2,800,000 ~/ 21 = 133,333
      expect(find.text('Hemat'), findsOneWidget);
      expect(find.text('21 hari tersisa'), findsOneWidget);
      expect(find.text('Rp 133.333'), findsOneWidget);
      expect(find.text('/ hari'), findsOneWidget);
      expect(find.text('Efektif (+Rp 500k)'), findsOneWidget);
      expect(find.byKey(const Key('clay_spending_pace_gauge')), findsOneWidget);
    });

    testWidgets('renders Hati-Hati badge for caution pace between 85% and 100%',
        (tester) async {
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(900000),
        remainingDaysInMonth: 21,
        totalDaysInMonth: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailySafeToSpendCard(runway: runway),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hati-Hati'), findsOneWidget);
      expect(find.text('90% dari target harian'), findsOneWidget);
    });

    testWidgets('renders Boros badge and handles last day of cycle',
        (tester) async {
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(2000000),
        currentSpent: BigInt.from(2200000),
        remainingDaysInMonth: 1,
        totalDaysInMonth: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DailySafeToSpendCard(runway: runway),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Boros'), findsOneWidget);
      expect(find.text('Hari terakhir siklus'), findsOneWidget);
      expect(find.text('Rp 0'), findsOneWidget);
    });

    testWidgets('respects isPrivacyMasked and renders cleanly at 320px Dark Mode',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(500000),
        remainingDaysInMonth: 20,
        totalDaysInMonth: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: DailySafeToSpendCard(
                runway: runway,
                appliedRollover: BigInt.from(-200000),
                isPrivacyMasked: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.privacyMask), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('respects MediaQuery disableAnimations for reduced motion',
        (tester) async {
      final runway = BudgetRolloverEngine.computeDailySafeToSpend(
        effectiveBudget: BigInt.from(3000000),
        currentSpent: BigInt.from(600000),
        remainingDaysInMonth: 20,
        totalDaysInMonth: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: DailySafeToSpendCard(runway: runway),
            ),
          ),
        ),
      );
      // With disableAnimations: true, exact amount renders immediately on first pump
      await tester.pump();
      expect(find.text('Rp 120.000'), findsOneWidget);
    });
  });
}
