import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/error/exceptions.dart';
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
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_bloc.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_event.dart';
import 'package:savoryx/features/behavioral/presentation/bloc/behavioral_state.dart';
import 'package:savoryx/features/behavioral/presentation/screens/behavioral_longevity_screen.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';
import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';
import 'package:savoryx/features/health_card/domain/usecases/export_health_report_usecase.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_bloc.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_event.dart';
import 'package:savoryx/features/health_card/presentation/bloc/health_card_state.dart';
import 'package:savoryx/features/health_card/presentation/widgets/executive_health_card.dart';
import 'package:savoryx/features/health_card/presentation/widgets/export_action_sheet.dart';

/// Health tab displaying executive financial health score, regret audit,
/// interactive 3D Clay donut breakdown, and financial velocity gauge.
class HealthTab extends StatefulWidget {
  const HealthTab({
    super.key,
    this.analyticsBloc,
    this.healthCardBloc,
    this.behavioralBloc,
  });

  final AnalyticsBloc? analyticsBloc;
  final HealthCardBloc? healthCardBloc;
  final BehavioralBloc? behavioralBloc;

  @override
  State<HealthTab> createState() => _HealthTabState();
}

class _HealthTabState extends State<HealthTab> {
  AnalyticsBloc? _ownedAnalyticsBloc;
  HealthCardBloc? _ownedHealthCardBloc;
  BehavioralBloc? _ownedBehavioralBloc;

  AnalyticsBloc? _resolveAnalyticsBloc(BuildContext context) {
    if (widget.analyticsBloc != null) {
      return widget.analyticsBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<AnalyticsBloc>>();
    if (provider != null) {
      return BlocProvider.of<AnalyticsBloc>(context, listen: false);
    }
    if (_ownedAnalyticsBloc == null && getIt.isRegistered<AnalyticsBloc>()) {
      _ownedAnalyticsBloc = getIt<AnalyticsBloc>()
        ..add(const AnalyticsEvent.started());
    }
    return _ownedAnalyticsBloc;
  }

  HealthCardBloc? _resolveHealthCardBloc(BuildContext context) {
    if (widget.healthCardBloc != null) {
      return widget.healthCardBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<HealthCardBloc>>();
    if (provider != null) {
      return BlocProvider.of<HealthCardBloc>(context, listen: false);
    }
    if (_ownedHealthCardBloc == null && getIt.isRegistered<HealthCardBloc>()) {
      _ownedHealthCardBloc = getIt<HealthCardBloc>()
        ..add(const HealthCardEvent.started());
    }
    return _ownedHealthCardBloc;
  }

  BehavioralBloc? _resolveBehavioralBloc(BuildContext context) {
    if (widget.behavioralBloc != null) {
      return widget.behavioralBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<BehavioralBloc>>();
    if (provider != null) {
      return BlocProvider.of<BehavioralBloc>(context, listen: false);
    }
    if (_ownedBehavioralBloc == null && getIt.isRegistered<BehavioralBloc>()) {
      _ownedBehavioralBloc = getIt<BehavioralBloc>()
        ..add(const BehavioralEvent.started());
    }
    return _ownedBehavioralBloc;
  }

  @override
  void dispose() {
    final analyticsBloc = _ownedAnalyticsBloc;
    if (analyticsBloc != null && !analyticsBloc.isClosed) {
      analyticsBloc.close();
    }
    final healthCardBloc = _ownedHealthCardBloc;
    if (healthCardBloc != null && !healthCardBloc.isClosed) {
      healthCardBloc.close();
    }
    final behavioralBloc = _ownedBehavioralBloc;
    if (behavioralBloc != null && !behavioralBloc.isClosed) {
      behavioralBloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeAnalyticsBloc = _resolveAnalyticsBloc(context);
    final activeHealthCardBloc = _resolveHealthCardBloc(context);
    final activeBehavioralBloc = _resolveBehavioralBloc(context);
    Widget content = _HealthTabBody(
      hasAnalytics: activeAnalyticsBloc != null,
      hasHealthCard: activeHealthCardBloc != null,
      hasBehavioral: activeBehavioralBloc != null,
    );

    if (widget.analyticsBloc != null) {
      content = BlocProvider<AnalyticsBloc>.value(
        value: widget.analyticsBloc!,
        child: content,
      );
    } else if (_ownedAnalyticsBloc != null) {
      content = BlocProvider<AnalyticsBloc>.value(
        value: _ownedAnalyticsBloc!,
        child: content,
      );
    }

    if (widget.healthCardBloc != null) {
      content = BlocProvider<HealthCardBloc>.value(
        value: widget.healthCardBloc!,
        child: content,
      );
    } else if (_ownedHealthCardBloc != null) {
      content = BlocProvider<HealthCardBloc>.value(
        value: _ownedHealthCardBloc!,
        child: content,
      );
    }

    if (widget.behavioralBloc != null) {
      content = BlocProvider<BehavioralBloc>.value(
        value: widget.behavioralBloc!,
        child: content,
      );
    } else if (_ownedBehavioralBloc != null) {
      content = BlocProvider<BehavioralBloc>.value(
        value: _ownedBehavioralBloc!,
        child: content,
      );
    }

    return content;
  }
}

class _HealthTabBody extends StatelessWidget {
  const _HealthTabBody({
    this.hasAnalytics = true,
    this.hasHealthCard = true,
    this.hasBehavioral = false,
  });

  final bool hasAnalytics;
  final bool hasHealthCard;
  final bool hasBehavioral;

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
            if (hasHealthCard)
              const _ExecutiveHealthSection()
            else
              const _EmptyHealthCardPlaceholder(),
            const SizedBox(height: 16.0),
            _RegretAuditCard(hasBehavioral: hasBehavioral),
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

class _ExecutiveHealthSection extends StatefulWidget {
  const _ExecutiveHealthSection();

  @override
  State<_ExecutiveHealthSection> createState() =>
      _ExecutiveHealthSectionState();
}

class _ExecutiveHealthSectionState extends State<_ExecutiveHealthSection> {
  final GlobalKey _exportBoundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _handleExportTap(
    ExecutiveHealthEntity report,
    bool isPrivacyMasked,
  ) async {
    if (_isExporting) {
      return;
    }

    final ExportSheetSelection? selection = await ExportActionSheet.show(
      context,
      periodLabel: report.periodLabel,
      isPrivacyMasked: isPrivacyMasked,
    );
    if (selection == null || !mounted) {
      return;
    }

    if (!getIt.isRegistered<ExportHealthReportUseCase>()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Engine ekspor belum tersedia pada lingkungan ini.'),
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      final RenderObject? renderObject =
          _exportBoundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        throw const DatabaseException(
          'Kartu kesehatan belum siap dirasterisasi.',
        );
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
      final ByteData? pngData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      final ByteData? rgbaData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      final int width = image.width;
      final int height = image.height;
      image.dispose();

      if (pngData == null || rgbaData == null) {
        throw const DatabaseException('Gagal membaca raster gambar kartu.');
      }

      final ReportExportResult result =
          await getIt<ExportHealthReportUseCase>().call(
        ReportExportRequest(
          pngBytes: pngData.buffer.asUint8List(),
          rgbaBytes: rgbaData.buffer.asUint8List(),
          imageWidth: width,
          imageHeight: height,
          periodLabel: report.periodLabel,
          format: selection.format,
          action: selection.action,
        ),
      );

      if (!mounted) {
        return;
      }

      final String feedback = result.action == ReportExportAction.save
          ? 'Tersimpan: ${result.savedLocation ?? result.fileName}'
          : 'Membuka Share Sheet (${result.fileName})';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(feedback),
          duration: const Duration(seconds: 2),
        ),
      );
    } on DatabaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor kartu: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HealthCardBloc, HealthCardState>(
      builder: (BuildContext context, HealthCardState state) {
        return switch (state) {
          HealthCardInitial() || HealthCardLoading() => ClayCard(
              borderRadius:
                  BorderRadius.circular(AppConstants.clayCarouselRadius),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28.0),
                  child: Text(
                    'Menghitung skor kesehatan finansial...',
                    style: ClayTypography.bodyMd(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          HealthCardFailure(:final message) => ClayCard(
              borderRadius:
                  BorderRadius.circular(AppConstants.clayCarouselRadius),
              child: Text(
                message,
                style: ClayTypography.bodyMd(color: ClayColors.error),
              ),
            ),
          HealthCardLoaded(:final report, :final isPrivacyMasked) =>
            ExecutiveHealthCard(
              report: report,
              isPrivacyMasked: isPrivacyMasked,
              exportBoundaryKey: _exportBoundaryKey,
              onTogglePrivacy: () => context
                  .read<HealthCardBloc>()
                  .add(const HealthCardEvent.privacyToggled()),
              onExportTap: _isExporting
                  ? null
                  : () => _handleExportTap(report, isPrivacyMasked),
            ),
        };
      },
    );
  }
}

class _EmptyHealthCardPlaceholder extends StatelessWidget {
  const _EmptyHealthCardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      borderRadius: BorderRadius.circular(AppConstants.clayCarouselRadius),
      child: Column(
        children: <Widget>[
          Text(
            '0 / 100',
            style: ClayTypography.headlineXl(
              color: ClayColors.onSurfaceVariant,
            ),
          ),
          Text(
            'Executive Health Card',
            style: ClayTypography.labelLg(
              color: ClayColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RegretAuditCard extends StatelessWidget {
  const _RegretAuditCard({this.hasBehavioral = false});

  final bool hasBehavioral;

  void _openLongevityScreen(BuildContext context, BehavioralBloc? bloc) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BehavioralLongevityScreen(bloc: bloc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!hasBehavioral) {
      return ClayCard(
        key: const ValueKey<String>('health_behavioral_summary_card'),
        borderRadius: BorderRadius.circular(24.0),
        onTap: () => _openLongevityScreen(context, null),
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
                    '14-Day Regret Audit & Cost-per-Use',
                    style: ClayTypography.headlineSm(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Evaluasi kepuasan belanja Wants dan pantau biaya pemakaian barang.',
                    style: ClayTypography.bodySm(
                      color: ClayColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: ClayColors.onSurfaceVariant,
            ),
          ],
        ),
      );
    }

    return BlocBuilder<BehavioralBloc, BehavioralState>(
      builder: (BuildContext context, BehavioralState state) {
        final String subtitle = switch (state) {
          BehavioralLoaded(
            :final dueRegretAudits,
            :final items,
            :final auditSummary,
          ) =>
            dueRegretAudits.isNotEmpty
                ? '${dueRegretAudits.length} pembelian Wants menunggu evaluasi 14 hari • ${items.length} item Cost-per-Use'
                : auditSummary.totalAudited > 0
                    ? '${ChartAngleCalculator.formatBasisPointsPercentage(auditSummary.satisfactionRateBasisPoints)} pembelian Wants dinilai memuaskan • ${items.length} item Cost-per-Use'
                    : 'Belum ada transaksi Wants berusia 14+ hari • ${items.length} item Cost-per-Use',
          _ => 'Memuat evaluasi 14 hari & pelacak Cost-per-Use...',
        };

        return ClayCard(
          key: const ValueKey<String>('health_behavioral_summary_card'),
          borderRadius: BorderRadius.circular(24.0),
          onTap: () => _openLongevityScreen(
            context,
            context.read<BehavioralBloc>(),
          ),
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
                      '14-Day Regret Audit & Cost-per-Use',
                      style: ClayTypography.headlineSm(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: ClayTypography.bodySm(
                        color: ClayColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: ClayColors.onSurfaceVariant,
              ),
            ],
          ),
        );
      },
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
