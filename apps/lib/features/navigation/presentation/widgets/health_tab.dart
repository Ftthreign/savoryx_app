import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:savoryx/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:savoryx/features/analytics/presentation/widgets/category_breakdown_list.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_donut_chart.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_radial_gauge.dart';

/// Health tab displaying executive financial health score, regret audit,
/// interactive 3D Clay donut breakdown, and financial velocity gauge.
class HealthTab extends StatefulWidget {
  const HealthTab({
    super.key,
    this.analyticsBloc,
  });

  final AnalyticsBloc? analyticsBloc;

  @override
  State<HealthTab> createState() => _HealthTabState();
}

class _HealthTabState extends State<HealthTab> {
  AnalyticsBloc? _ownedBloc;

  AnalyticsBloc? _resolveBloc(BuildContext context) {
    if (widget.analyticsBloc != null) {
      return widget.analyticsBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<AnalyticsBloc>>();
    if (provider != null) {
      return BlocProvider.of<AnalyticsBloc>(context, listen: false);
    }
    if (_ownedBloc == null && getIt.isRegistered<AnalyticsBloc>()) {
      _ownedBloc = getIt<AnalyticsBloc>()
        ..add(const AnalyticsEvent.started());
    }
    return _ownedBloc;
  }

  @override
  void dispose() {
    final bloc = _ownedBloc;
    if (bloc != null && !bloc.isClosed) {
      bloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBloc = _resolveBloc(context);
    const body = _HealthTabBody();
    if (widget.analyticsBloc != null) {
      return BlocProvider<AnalyticsBloc>.value(
        value: widget.analyticsBloc!,
        child: body,
      );
    }
    if (_ownedBloc != null) {
      return BlocProvider<AnalyticsBloc>.value(
        value: _ownedBloc!,
        child: body,
      );
    }
    return activeBloc != null ? body : const _HealthTabBody(hasAnalytics: false);
  }
}

class _HealthTabBody extends StatelessWidget {
  const _HealthTabBody({this.hasAnalytics = true});

  final bool hasAnalytics;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('health_scroll_view'),
        padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 110.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'EXECUTIVE REPORT',
              style: ClayTypography.labelSm(
                color: ClayColors.onSurfaceVariant,
              ),
            ),
            Text(
              'Financial Health Score',
              style: ClayTypography.headlineSm(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20.0),
            const _ExecutiveScoreCard(),
            const SizedBox(height: 16.0),
            const _RegretAuditCard(),
            if (hasAnalytics) ...<Widget>[
              const SizedBox(height: 24.0),
              const _LiveAnalyticsSection(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExecutiveScoreCard extends StatelessWidget {
  const _ExecutiveScoreCard();

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      borderRadius: BorderRadius.circular(26.0),
      child: Column(
        children: <Widget>[
          Text(
            '94 / 100',
            style: ClayTypography.headlineXl(
              color: ClayColors.tertiary,
            ),
          ),
          Text(
            'Optimal Financial Runway',
            style: ClayTypography.labelLg(
              color: ClayColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Pengeluaran harian Anda 32% di bawah batas maksimal safe-to-spend. Buffer darurat memadai untuk 42 hari ke depan.',
            textAlign: TextAlign.center,
            style: ClayTypography.bodyMd(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _RegretAuditCard extends StatelessWidget {
  const _RegretAuditCard();

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      borderRadius: BorderRadius.circular(24.0),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.psychology,
            size: 32.0,
            color: ClayColors.secondary,
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '14-Day Regret Audit',
                  style: ClayTypography.headlineSm(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  '91% pembelian Anda dalam 14 hari terakhir dinilai memuaskan dan bernilai tinggi.',
                  style: ClayTypography.bodySm(
                    color: ClayColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveAnalyticsSection extends StatelessWidget {
  const _LiveAnalyticsSection();

  static Color _resolveSliceColor(String hex, int index) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) {
        return Color(0xFF000000 | parsed);
      }
    }
    const palette = <Color>[
      ClayColors.primary,
      ClayColors.tertiaryAccent,
      ClayColors.secondaryRim,
      ClayColors.tertiary,
      ClayColors.primaryHighlight,
      ClayColors.secondary,
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalyticsBloc, AnalyticsState>(
      builder: (BuildContext context, AnalyticsState state) {
        final activePeriod = switch (state) {
          AnalyticsInitial() => AnalyticsPeriod.currentMonth,
          AnalyticsLoading(:final period) => period,
          AnalyticsLoaded(:final period) => period,
          AnalyticsFailure(:final period) => period,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'OFFLINE SPENDING ANALYTICS',
              style: ClayTypography.labelSm(
                color: ClayColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              'Distribusi Pengeluaran & Velocity',
              style: ClayTypography.headlineSm(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12.0),
            _HealthPeriodSelector(
              selectedPeriod: activePeriod,
              onSelected: (period) => context
                  .read<AnalyticsBloc>()
                  .add(AnalyticsEvent.periodChanged(period)),
            ),
            const SizedBox(height: 16.0),
            switch (state) {
              AnalyticsInitial() || AnalyticsLoading() => ClayCard(
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayCardBorderRadius),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28.0),
                      child: Text(
                        'Menyiapkan analitik lokal...',
                        style: ClayTypography.bodyMd(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              AnalyticsFailure(:final message) => ClayCard(
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayCardBorderRadius),
                  child: Text(
                    message,
                    style: ClayTypography.bodyMd(color: ClayColors.error),
                  ),
                ),
              AnalyticsLoaded(
                :final slices,
                :final velocity,
                :final selectedSegmentIndex,
              ) =>
                _LoadedAnalyticsBody(
                  segments: <ClayDonutSegment>[
                    for (int i = 0; i < slices.length; i++)
                      ClayDonutSegment(
                        id: slices[i].categoryId,
                        label: slices[i].categoryName,
                        amountMinorUnits: slices[i].amountMinorUnits,
                        color: _resolveSliceColor(slices[i].colorHex, i),
                      ),
                  ],
                  selectedIndex: selectedSegmentIndex,
                  velocity: velocity,
                ),
            },
          ],
        );
      },
    );
  }
}

class _HealthPeriodSelector extends StatelessWidget {
  const _HealthPeriodSelector({
    required this.selectedPeriod,
    required this.onSelected,
  });

  final AnalyticsPeriod selectedPeriod;
  final ValueChanged<AnalyticsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: AnalyticsPeriod.values.map((AnalyticsPeriod period) {
        final isSelected = period == selectedPeriod;
        final bg = isSelected
            ? ClayColors.primary
            : (isDark
                ? ClayColors.surfaceContainerDark
                : ClayColors.surfaceContainerLowest);
        final fg = isSelected
            ? ClayColors.onPrimary
            : (isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: period == AnalyticsPeriod.allTime ? 0.0 : 8.0,
            ),
            child: GestureDetector(
              key: ValueKey<String>('analytics_period_${period.name}'),
              onTap: () => onSelected(period),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayPillRadius),
                  boxShadow: isSelected
                      ? ClayShadows.pressed(isDark: isDark, scale: 0.7)
                      : ClayShadows.elevated(isDark: isDark, scale: 0.6),
                ),
                child: Text(
                  period.label,
                  style: ClayTypography.labelMd(color: fg),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _LoadedAnalyticsBody extends StatelessWidget {
  const _LoadedAnalyticsBody({
    required this.segments,
    required this.selectedIndex,
    required this.velocity,
  });

  final List<ClayDonutSegment> segments;
  final int? selectedIndex;
  final FinancialVelocityEntity velocity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<AnalyticsBloc>();

    final String baselineLabel = velocity.hasBudgetBaseline
        ? 'Budget: ${CurrencyFormatter.formatMinorUnit(velocity.totalBudgetMinorUnits)}'
        : velocity.totalIncomeMinorUnits > 0
            ? 'Masuk: ${CurrencyFormatter.formatMinorUnit(velocity.totalIncomeMinorUnits)}'
            : 'Belum ada anggaran / pemasukan aktif';

    final String savingsPct =
        ChartAngleCalculator.formatBasisPointsPercentage(
      velocity.savingsRateBasisPoints,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClayCard(
          key: const ValueKey<String>('health_donut_chart_card'),
          borderRadius:
              BorderRadius.circular(AppConstants.clayCardBorderRadius),
          child: Column(
            children: <Widget>[
              ClayDonutChart(
                key: const ValueKey<String>('health_clay_donut_chart'),
                segments: segments,
                selectedIndex: selectedIndex,
                onSegmentSelected: (int? idx) =>
                    bloc.add(AnalyticsEvent.segmentToggled(idx)),
              ),
              const SizedBox(height: 18.0),
              CategoryBreakdownList(
                key: const ValueKey<String>('health_category_breakdown_list'),
                segments: segments,
                selectedIndex: selectedIndex,
                onSegmentSelected: (int? idx) =>
                    bloc.add(AnalyticsEvent.segmentToggled(idx)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16.0),
        ClayCard(
          key: const ValueKey<String>('health_velocity_gauge_card'),
          borderRadius:
              BorderRadius.circular(AppConstants.clayCardBorderRadius),
          child: Column(
            children: <Widget>[
              ClayRadialGauge(
                key: const ValueKey<String>('health_clay_radial_gauge'),
                velocityBasisPoints: velocity.velocityBasisPoints,
                title: 'BURN RATE VELOCITY',
                subtitle:
                    'Keluar: ${CurrencyFormatter.formatMinorUnit(velocity.totalExpenseMinorUnits)} • $baselineLabel',
              ),
              const SizedBox(height: 14.0),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? ClayColors.surfaceContainerDarkHigh
                      : ClayColors.tertiaryFixed,
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayPillRadius),
                ),
                child: Text(
                  'Savings Ratio: $savingsPct',
                  style: ClayTypography.labelMd(
                    color: isDark
                        ? ClayColors.tertiaryAccent
                        : ClayColors.onTertiaryFixed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
