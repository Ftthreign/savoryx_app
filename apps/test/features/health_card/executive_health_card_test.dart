import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/presentation/widgets/executive_health_card.dart';

void main() {
  const sampleReport = ExecutiveHealthEntity(
    periodLabel: '2026-12',
    overallScore: 92,
    grade: HealthGrade.a,
    savingsRateBasisPoints: 4000,
    needsBasisPoints: 7500,
    wantsBasisPoints: 2500,
    fixedExpenseBasisPoints: 4000,
    variableExpenseBasisPoints: 6000,
    emergencyRunwayTenths: 54,
    netWorthVelocityBasisPoints: 1250,
    totalIncomeMinorUnits: 10000000,
    totalExpenseMinorUnits: 6000000,
    netCashflowMinorUnits: 4000000,
    liquidReserveMinorUnits: 24300000,
    currentNetWorthMinorUnits: 24300000,
    savingsScore: 35,
    balanceScore: 25,
    runwayScore: 22,
    velocityScore: 10,
    summaryMessage: 'Arus kas surplus dan terkendali.',
    transactionCount: 14,
  );

  group('ExecutiveHealthCard Widget Tests (Task #109)', () {
    testWidgets(
        'renders grade badge, score, 5 core ratios, and RepaintBoundary cleanly',
        (WidgetTester tester) async {
      final exportKey = GlobalKey();
      bool exportTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: ExecutiveHealthCard(
                report: sampleReport,
                exportBoundaryKey: exportKey,
                onExportTap: () => exportTapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Grade A'), findsOneWidget);
      expect(find.text('92 / 100'), findsOneWidget);
      expect(find.text('40.0%'), findsOneWidget);
      expect(find.text('5.4 bln'), findsOneWidget);
      expect(find.text('75.0% / 25.0%'), findsOneWidget);
      expect(find.text('40.0% / 60.0%'), findsOneWidget);
      expect(find.text('+12.5%'), findsOneWidget);
      expect(find.textContaining('24.300.000'), findsOneWidget);
      expect(exportKey.currentContext, isNotNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('health_card_export_button')),
      );
      await tester.pumpAndSettle();
      expect(exportTapped, isTrue);
    });

    testWidgets('masks liquid reserve nominal when privacy shield is active',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16.0),
              child: ExecutiveHealthCard(
                report: sampleReport,
                isPrivacyMasked: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.privacyMask), findsOneWidget);
      expect(find.textContaining('24.300.000'), findsNothing);
    });
  });
}
