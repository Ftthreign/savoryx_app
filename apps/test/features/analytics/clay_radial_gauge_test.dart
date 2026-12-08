import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_radial_gauge.dart';

void main() {
  group('ChartAngleCalculator gauge velocity math', () {
    test('maps 0, 5000, and 10000 basis points to exact millidegrees', () {
      expect(ChartAngleCalculator.gaugeNeedleMillidegrees(0), 15000);
      expect(ChartAngleCalculator.gaugeNeedleMillidegrees(5000), 27000);
      expect(ChartAngleCalculator.gaugeNeedleMillidegrees(10000), 39000);

      // Clamps out-of-range inputs cleanly
      expect(ChartAngleCalculator.gaugeNeedleMillidegrees(-500), 15000);
      expect(ChartAngleCalculator.gaugeNeedleMillidegrees(15000), 39000);
    });

    test('velocityBasisPointsFromAmounts calculates ratios without floats', () {
      expect(
        ChartAngleCalculator.velocityBasisPointsFromAmounts(
          spentMinorUnits: 450000,
          limitMinorUnits: 1000000,
        ),
        4500,
      );
      expect(
        ChartAngleCalculator.velocityBasisPointsFromAmounts(
          spentMinorUnits: 1500000,
          limitMinorUnits: 1000000,
        ),
        10000,
      );
      expect(
        ChartAngleCalculator.velocityBasisPointsFromAmounts(
          spentMinorUnits: 0,
          limitMinorUnits: 1000000,
        ),
        0,
      );
      expect(
        ChartAngleCalculator.velocityBasisPointsFromAmounts(
          spentMinorUnits: 100000,
          limitMinorUnits: 0,
        ),
        10000,
      );
    });

    test('resolveVelocityZone classifies Green, Yellow, and Red thresholds', () {
      expect(resolveVelocityZone(0), VelocityPaceZone.onTrack);
      expect(resolveVelocityZone(5000), VelocityPaceZone.onTrack);
      expect(resolveVelocityZone(5001), VelocityPaceZone.caution);
      expect(resolveVelocityZone(8500), VelocityPaceZone.caution);
      expect(resolveVelocityZone(8501), VelocityPaceZone.overspending);
      expect(resolveVelocityZone(10000), VelocityPaceZone.overspending);
    });
  });

  group('ClayRadialGauge widget', () {
    testWidgets('renders On-Track, Caution, and Overspending zones accurately',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ClayRadialGauge.fromAmounts(
                spentMinorUnits: 400000,
                limitMinorUnits: 1000000,
                title: 'Burn Rate',
                subtitle: 'Dari pagu bulanan',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Burn Rate'), findsOneWidget);
      expect(find.text('40.0%'), findsOneWidget);
      expect(find.text('Hemat / Aman'), findsOneWidget);
      expect(find.text('Dari pagu bulanan'), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
      expect(find.byType(CustomPaint), findsWidgets);

      // Update to Caution zone
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ClayRadialGauge(velocityBasisPoints: 7250),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('72.5%'), findsOneWidget);
      expect(find.text('Mendekati Batas'), findsOneWidget);

      // Update to Overspending zone
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ClayRadialGauge(velocityBasisPoints: 9500),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('95.0%'), findsOneWidget);
      expect(find.text('Overspending'), findsOneWidget);
    });

    testWidgets('respects MediaQuery.disableAnimations and compact layout without overflow',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 180.0,
                child: ClayRadialGauge(
                  size: 160.0,
                  strokeWidth: 14.0,
                  velocityBasisPoints: 5000,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('50.0%'), findsOneWidget);
      expect(find.text('Hemat / Aman'), findsOneWidget);
    });

    test('shouldRepaint detects needle angle changes cleanly', () {
      const ClayChartVisualConfig config = ClayChartVisualConfig(
        trackColor: ClayColors.surfaceContainerHigh,
        shadowColor: ClayColors.shadowDark,
        highlightColor: Colors.white,
      );

      const ClayRadialGaugePainter p1 = ClayRadialGaugePainter(
        config: config,
        needleMillidegrees: 15000.0,
        safeZoneColor: ClayColors.tertiaryAccent,
        cautionZoneColor: ClayColors.secondaryFixed,
        dangerZoneColor: ClayColors.primary,
        needleColor: ClayColors.onSurface,
        hubHighlightColor: Colors.white,
      );
      const ClayRadialGaugePainter pSame = ClayRadialGaugePainter(
        config: config,
        needleMillidegrees: 15000.0,
        safeZoneColor: ClayColors.tertiaryAccent,
        cautionZoneColor: ClayColors.secondaryFixed,
        dangerZoneColor: ClayColors.primary,
        needleColor: ClayColors.onSurface,
        hubHighlightColor: Colors.white,
      );
      const ClayRadialGaugePainter pMoved = ClayRadialGaugePainter(
        config: config,
        needleMillidegrees: 27000.0,
        safeZoneColor: ClayColors.tertiaryAccent,
        cautionZoneColor: ClayColors.secondaryFixed,
        dangerZoneColor: ClayColors.primary,
        needleColor: ClayColors.onSurface,
        hubHighlightColor: Colors.white,
      );

      expect(p1.shouldRepaint(pSame), isFalse);
      expect(p1.shouldRepaint(pMoved), isTrue);
    });
  });
}
