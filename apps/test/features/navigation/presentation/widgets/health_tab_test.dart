import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/typography/font_manager.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:savoryx/features/analytics/domain/usecases/watch_category_breakdown_usecase.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:savoryx/features/analytics/presentation/widgets/category_breakdown_list.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_donut_chart.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_radial_gauge.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/repositories/health_card_repository.dart';
import 'package:savoryx/features/health_card/domain/usecases/compute_executive_health_usecase.dart';
import 'package:savoryx/features/health_card/domain/usecases/watch_executive_health_usecase.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_bloc.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_event.dart';
import 'package:savoryx/features/health_card/presentation/widgets/executive_health_card.dart';
import 'package:savoryx/features/navigation/presentation/widgets/health_tab.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  final Map<AnalyticsPeriod, AnalyticsSummaryEntity> _summaries =
      <AnalyticsPeriod, AnalyticsSummaryEntity>{
    AnalyticsPeriod.currentMonth: const AnalyticsSummaryEntity(
      period: AnalyticsPeriod.currentMonth,
      totalExpenseMinorUnits: 85000,
      slices: <AnalyticsCategorySliceEntity>[
        AnalyticsCategorySliceEntity(
          categoryId: 'cat-food',
          categoryName: 'Makan Pokok',
          colorHex: '#8DB355',
          amountMinorUnits: 85000,
          transactionCount: 1,
        ),
      ],
      velocity: FinancialVelocityEntity(
        totalExpenseMinorUnits: 85000,
        totalIncomeMinorUnits: 200000,
        totalBudgetMinorUnits: 170000,
        velocityBasisPoints: 5000,
        savingsRateBasisPoints: 5750,
        hasBudgetBaseline: true,
      ),
    ),
    AnalyticsPeriod.allTime: const AnalyticsSummaryEntity(
      period: AnalyticsPeriod.allTime,
      totalExpenseMinorUnits: 125000,
      slices: <AnalyticsCategorySliceEntity>[
        AnalyticsCategorySliceEntity(
          categoryId: 'cat-food',
          categoryName: 'Makan Pokok',
          colorHex: '#8DB355',
          amountMinorUnits: 85000,
          transactionCount: 1,
        ),
        AnalyticsCategorySliceEntity(
          categoryId: 'cat-transport',
          categoryName: 'Transportasi',
          colorHex: '#4A90E2',
          amountMinorUnits: 40000,
          transactionCount: 1,
        ),
      ],
      velocity: FinancialVelocityEntity(
        totalExpenseMinorUnits: 125000,
        totalIncomeMinorUnits: 200000,
        totalBudgetMinorUnits: 170000,
        velocityBasisPoints: 7352,
        savingsRateBasisPoints: 3750,
        hasBudgetBaseline: true,
      ),
    ),
  };

  @override
  Stream<AnalyticsSummaryEntity> watchAnalyticsSummary(AnalyticsPeriod period) {
    final summary =
        _summaries[period] ?? _summaries[AnalyticsPeriod.currentMonth]!;
    return Stream<AnalyticsSummaryEntity>.multi(
      (MultiStreamController<AnalyticsSummaryEntity> controller) {
        controller.add(summary);
      },
    );
  }

  Future<void> dispose() async {}

  @override
  Future<FinancialVelocityEntity> getFinancialVelocity(
    AnalyticsPeriod period,
  ) async {
    return (_summaries[period] ?? _summaries[AnalyticsPeriod.currentMonth]!)
        .velocity;
  }
}

class _FakeHealthCardRepository implements HealthCardRepository {
  static const HealthRawInputs _inputs = HealthRawInputs(
    periodLabel: '2026-12',
    totalIncomeMinorUnits: 5000000,
    totalExpenseMinorUnits: 3000000,
    needsExpenseMinorUnits: 2100000,
    wantsExpenseMinorUnits: 900000,
    fixedExpenseMinorUnits: 1000000,
    variableExpenseMinorUnits: 2000000,
    liquidBalanceMinorUnits: 15000000,
    totalVaultBalanceMinorUnits: 3000000,
    netWorthCurrentMinorUnits: 15000000,
    netWorthPriorQuarterMinorUnits: 13000000,
    averageMonthlyEssentialExpenseMinorUnits: 2500000,
    transactionCount: 5,
  );

  @override
  Future<HealthRawInputs> getMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) async =>
      _inputs;

  @override
  Stream<HealthRawInputs> watchMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) {
    return Stream<HealthRawInputs>.multi(
      (MultiStreamController<HealthRawInputs> controller) {
        controller.add(_inputs);
      },
    );
  }
}

void main() {
  setUpAll(() {
    FontManager.useTestFallback = true;
  });

  group('HealthTab Offline Analytics Widget Tests', () {
    testWidgets(
        'renders HealthTab executive cards, ClayDonutChart, CategoryBreakdownList, and ClayRadialGauge and switches periods',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _FakeAnalyticsRepository();
      final analyticsBloc = AnalyticsBloc(
        watchCategoryBreakdownUseCase: WatchCategoryBreakdownUseCase(repo),
      )..add(const AnalyticsEvent.started());
      final healthCardBloc = HealthCardBloc(
        watchExecutiveHealthUseCase: WatchExecutiveHealthUseCase(
          _FakeHealthCardRepository(),
          const ComputeExecutiveHealthUseCase(),
        ),
      )..add(const HealthCardEvent.started());
      addTearDown(() async {
        await analyticsBloc.close();
        await healthCardBloc.close();
        await repo.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HealthTab(
              analyticsBloc: analyticsBloc,
              healthCardBloc: healthCardBloc,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('EXECUTIVE REPORT'), findsOneWidget);
      expect(find.byType(ExecutiveHealthCard), findsOneWidget);
      expect(find.text('Grade A'), findsOneWidget);
      expect(find.byType(ClayDonutChart), findsOneWidget);
      expect(find.byType(CategoryBreakdownList), findsOneWidget);
      expect(find.byType(ClayRadialGauge), findsOneWidget);
      expect(find.textContaining('85.000'), findsWidgets);

      final allTimeBtn =
          find.byKey(const ValueKey<String>('analytics_period_allTime'));
      await tester.ensureVisible(allTimeBtn);
      await tester.pumpAndSettle();
      await tester.tap(allTimeBtn);
      for (int i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();

      expect(analyticsBloc.state, isA<AnalyticsLoaded>());
      expect(
        (analyticsBloc.state as AnalyticsLoaded).period,
        equals(AnalyticsPeriod.allTime),
      );
      expect(find.textContaining('125.000'), findsWidgets);
    });
  });
}
