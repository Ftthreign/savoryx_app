import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:savoryx/core/theme/clay_chart_painter.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/features/analytics/presentation/widgets/category_breakdown_list.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_donut_chart.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('ClayDonutChart & CategoryBreakdownList', () {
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

    testWidgets('tapAt polar coordinates toggles segment selection and center hole summary',
        (WidgetTester tester) async {
      const List<ClayDonutSegment> segments = <ClayDonutSegment>[
        ClayDonutSegment(
          id: 'needs',
          label: 'Kebutuhan',
          amountMinorUnits: 500000,
          color: ClayColors.tertiaryAccent,
        ),
        ClayDonutSegment(
          id: 'wants',
          label: 'Keinginan',
          amountMinorUnits: 500000,
          color: ClayColors.primary,
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ClayDonutChart(
                size: 240.0,
                strokeWidth: 30.0,
                segments: segments,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Total Pengeluaran'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);

      final Offset center = tester.getCenter(find.byType(ClayDonutChart));
      // Segment 0 occupies right half; ring midpoint radius ~ 240/2 - (15 + 8 + 8) = 89 px
      await tester.tapAt(center + const Offset(89.0, 0.0));
      await tester.pumpAndSettle();

      expect(find.text('Kebutuhan'), findsOneWidget);
      expect(find.text('50.0%'), findsOneWidget);

      // Tapping segment 1 on left half switches active slice
      await tester.tapAt(center + const Offset(-89.0, 0.0));
      await tester.pumpAndSettle();

      expect(find.text('Keinginan'), findsOneWidget);
      expect(find.text('50.0%'), findsOneWidget);

      // Tapping active segment again clears selection back to total
      await tester.tapAt(center + const Offset(-89.0, 0.0));
      await tester.pumpAndSettle();

      expect(find.text('Total Pengeluaran'), findsOneWidget);
    });

    testWidgets('CategoryBreakdownList synchronizes selection with ClayDonutChart',
        (WidgetTester tester) async {
      const List<ClayDonutSegment> segments = <ClayDonutSegment>[
        ClayDonutSegment(
          id: 'food',
          label: 'Makanan',
          amountMinorUnits: 600000,
          color: ClayColors.tertiaryAccent,
        ),
        ClayDonutSegment(
          id: 'coffee',
          label: 'Kopi',
          amountMinorUnits: 400000,
          color: ClayColors.primary,
        ),
      ];

      int? currentIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      ClayDonutChart(
                        segments: segments,
                        selectedIndex: currentIndex,
                        onSegmentSelected: (int? next) {
                          setState(() => currentIndex = next);
                        },
                      ),
                      CategoryBreakdownList(
                        segments: segments,
                        selectedIndex: currentIndex,
                        onSegmentSelected: (int? next) {
                          setState(() => currentIndex = next);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Total Pengeluaran'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('category_breakdown_food')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('category_breakdown_coffee')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('category_breakdown_coffee')));
      await tester.pumpAndSettle();

      // Donut Center Hole switches to 'Kopi' + '40.0%'
      expect(find.text('Kopi'), findsNWidgets(2));
      expect(find.text('40.0%'), findsNWidgets(2));
    });
  });
}
