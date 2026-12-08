import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_donut_chart.dart';

void main() {
  group('ClayDonutChart', () {
    testWidgets('renders 3D segments, RepaintBoundary, and center widget cleanly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ClayDonutChart(
                segments: <ClayDonutSegment>[
                  ClayDonutSegment(
                    id: 'needs',
                    label: 'Kebutuhan',
                    amountMinorUnits: 600000,
                    color: ClayColors.tertiaryAccent,
                  ),
                  ClayDonutSegment(
                    id: 'wants',
                    label: 'Keinginan',
                    amountMinorUnits: 300000,
                    color: ClayColors.primary,
                  ),
                  ClayDonutSegment(
                    id: 'savings',
                    label: 'Tabungan',
                    amountMinorUnits: 100000,
                    color: ClayColors.secondaryFixed,
                  ),
                ],
                centerChild: Text('Rp 1.000.000'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(ClayDonutChart), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.text('Rp 1.000.000'), findsOneWidget);
    });

    testWidgets('renders empty track cleanly when amounts sum to zero',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ClayDonutChart(
              segments: <ClayDonutSegment>[],
              centerChild: Text('Belum Ada Data'),
            ),
          ),
        ),
      );

      expect(find.byType(ClayDonutChart), findsOneWidget);
      expect(find.text('Belum Ada Data'), findsOneWidget);
    });

    test('shouldRepaint returns false for identical state and true when selection changes',
        () {
      const ClayChartVisualConfig config = ClayChartVisualConfig(
        trackColor: ClayColors.surfaceContainerHigh,
        shadowColor: ClayColors.shadowDark,
        highlightColor: Colors.white,
      );
      const List<ClayDonutSegment> segments = <ClayDonutSegment>[
        ClayDonutSegment(
          id: 'food',
          label: 'Makan',
          amountMinorUnits: 50000,
          color: ClayColors.primary,
        ),
      ];

      final ClayDonutChartPainter a = ClayDonutChartPainter(
        config: config,
        segments: segments,
        selectedIndex: null,
      );
      final ClayDonutChartPainter same = ClayDonutChartPainter(
        config: config,
        segments: segments,
        selectedIndex: null,
      );
      final ClayDonutChartPainter selected = ClayDonutChartPainter(
        config: config,
        segments: segments,
        selectedIndex: 0,
        popOutOffset: 8.0,
      );

      expect(a.shouldRepaint(same), isFalse);
      expect(a.shouldRepaint(selected), isTrue);
    });
  });
}
