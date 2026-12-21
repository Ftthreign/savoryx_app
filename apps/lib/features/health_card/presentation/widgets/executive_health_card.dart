import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

/// 1-page Tactile Claymorphism Executive Financial Health Card.
/// Wraps the report body in an exportable [RepaintBoundary] when [exportBoundaryKey] is supplied.
class ExecutiveHealthCard extends StatelessWidget {
  const ExecutiveHealthCard({
    super.key,
    required this.report,
    this.isPrivacyMasked = false,
    this.exportBoundaryKey,
    this.onExportTap,
    this.onTogglePrivacy,
  });

  final ExecutiveHealthEntity report;
  final bool isPrivacyMasked;
  final GlobalKey? exportBoundaryKey;
  final VoidCallback? onExportTap;
  final VoidCallback? onTogglePrivacy;

  static String formatSignedBasisPoints(
    int basisPoints, {
    bool showPlus = false,
  }) {
    final bool isNeg = basisPoints < 0;
    final int absBps = basisPoints.abs();
    final int tenths = absBps ~/ 10;
    final int whole = tenths ~/ 10;
    final int frac = tenths % 10;
    final String sign = isNeg ? '-' : (showPlus && absBps > 0 ? '+' : '');
    return '$sign$whole.$frac%';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color gradeColor = switch (report.grade) {
      HealthGrade.a => isDark ? ClayColors.tertiaryAccent : ClayColors.tertiary,
      HealthGrade.b =>
        isDark ? ClayColors.tertiaryAccent : ClayColors.tertiaryContainer,
      HealthGrade.c =>
        isDark ? ClayColors.secondaryFixed : ClayColors.secondaryDeep,
      HealthGrade.d =>
        isDark ? ClayColors.primaryHighlight : ClayColors.primary,
    };

    final Color gradeBg = switch (report.grade) {
      HealthGrade.a =>
        isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.tertiaryFixed,
      HealthGrade.b =>
        isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.tertiaryChip,
      HealthGrade.c =>
        isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.secondaryFixed,
      HealthGrade.d =>
        isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.primaryContainer,
    };

    final Widget reportSurface = ClayCard(
      key: const ValueKey<String>('executive_health_card_surface'),
      borderRadius: BorderRadius.circular(AppConstants.clayCarouselRadius),
      color: isDark
          ? ClayColors.surfaceContainerDark
          : ClayColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _CardTopHeader(
            periodLabel: report.periodLabel,
            grade: report.grade,
            gradeColor: gradeColor,
            gradeBg: gradeBg,
            isDark: isDark,
          ),
          const SizedBox(height: 16.0),
          _ScoreHeadlineBlock(
            score: report.overallScore,
            title: report.grade.title,
            summaryMessage: report.summaryMessage,
            scoreColor: gradeColor,
            isDark: isDark,
          ),
          const SizedBox(height: 18.0),
          _MetricsStrip(
            report: report,
            isPrivacyMasked: isPrivacyMasked,
            isDark: isDark,
          ),
          const SizedBox(height: 14.0),
          _ScoreWeightFooter(report: report, isDark: isDark),
        ],
      ),
    );

    final Widget capturedSurface = exportBoundaryKey != null
        ? RepaintBoundary(
            key: exportBoundaryKey,
            child: reportSurface,
          )
        : reportSurface;

    if (onExportTap == null && onTogglePrivacy == null) {
      return capturedSurface;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        capturedSurface,
        const SizedBox(height: 10.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            if (onTogglePrivacy != null)
              ClayButton(
                key: const ValueKey<String>('health_card_privacy_toggle_button'),
                borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                onTap: onTogglePrivacy,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isPrivacyMasked
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 16.0,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      isPrivacyMasked ? 'Tampilkan Nominal' : 'Samarkan Nominal',
                      style: ClayTypography.labelSm(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            if (onExportTap != null) ...<Widget>[
              const SizedBox(width: 8.0),
              ClayButton(
                key: const ValueKey<String>('health_card_export_button'),
                color: ClayColors.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 8.0,
                ),
                onTap: onExportTap,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.ios_share_rounded,
                      size: 16.0,
                      color: ClayColors.onTertiary,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      'Ekspor Kartu',
                      style: ClayTypography.labelSm(
                        color: ClayColors.onTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CardTopHeader extends StatelessWidget {
  const _CardTopHeader({
    required this.periodLabel,
    required this.grade,
    required this.gradeColor,
    required this.gradeBg,
    required this.isDark,
  });

  final String periodLabel;
  final HealthGrade grade;
  final Color gradeColor;
  final Color gradeBg;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color subtitleColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'SAVORYX HEALTH CARD',
                style: ClayTypography.labelSm(color: subtitleColor),
              ),
              const SizedBox(height: 2.0),
              Text(
                'Periode $periodLabel',
                style: ClayTypography.labelMd(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        Container(
          key: const ValueKey<String>('health_card_grade_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: gradeBg,
            borderRadius: BorderRadius.circular(AppConstants.clayPillRadius),
            boxShadow: ClayShadows.elevated(isDark: isDark, scale: 0.55),
          ),
          child: Text(
            'Grade ${grade.letter}',
            style: ClayTypography.labelMd(color: gradeColor),
          ),
        ),
      ],
    );
  }
}

class _ScoreHeadlineBlock extends StatelessWidget {
  const _ScoreHeadlineBlock({
    required this.score,
    required this.title,
    required this.summaryMessage,
    required this.scoreColor,
    required this.isDark,
  });

  final int score;
  final String title;
  final String summaryMessage;
  final Color scoreColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color subtitleColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Column(
      children: <Widget>[
        Text(
          '$score / 100',
          key: const ValueKey<String>('health_card_score_text'),
          style: ClayTypography.headlineXl(color: scoreColor),
        ),
        Text(
          title,
          style: ClayTypography.labelLg(color: subtitleColor),
        ),
        const SizedBox(height: 10.0),
        Text(
          summaryMessage,
          textAlign: TextAlign.center,
          style: ClayTypography.bodyMd(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _MetricsStrip extends StatelessWidget {
  const _MetricsStrip({
    required this.report,
    required this.isPrivacyMasked,
    required this.isDark,
  });

  final ExecutiveHealthEntity report;
  final bool isPrivacyMasked;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final String savingsPct = ExecutiveHealthCard.formatSignedBasisPoints(
      report.savingsRateBasisPoints,
    );
    final String needsPct = ChartAngleCalculator.formatBasisPointsPercentage(
      report.needsBasisPoints,
    );
    final String wantsPct = ChartAngleCalculator.formatBasisPointsPercentage(
      report.wantsBasisPoints,
    );
    final String fixedPct = ChartAngleCalculator.formatBasisPointsPercentage(
      report.fixedExpenseBasisPoints,
    );
    final String variablePct = ChartAngleCalculator.formatBasisPointsPercentage(
      report.variableExpenseBasisPoints,
    );
    final String velocityPct = ExecutiveHealthCard.formatSignedBasisPoints(
      report.netWorthVelocityBasisPoints,
      showPlus: true,
    );
    final String reserveAmount = CurrencyFormatter.formatMasked(
      report.liquidReserveMinorUnits,
      isMasked: isPrivacyMasked,
      currency: report.currency,
    );

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _MetricTile(
                label: 'Savings Rate',
                value: savingsPct,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: _MetricTile(
                label: 'Emergency Runway',
                value: report.formattedRunwayMonths,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10.0),
        Row(
          children: <Widget>[
            Expanded(
              child: _MetricTile(
                label: 'Needs / Wants',
                value: '$needsPct / $wantsPct',
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: _MetricTile(
                label: 'Fixed / Variable',
                value: '$fixedPct / $variablePct',
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10.0),
        Row(
          children: <Widget>[
            Expanded(
              child: _MetricTile(
                label: 'Net Worth Velocity',
                value: velocityPct,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: _MetricTile(
                label: 'Dana Likuid',
                value: reserveAmount,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color surface = isDark
        ? ClayColors.surfaceContainerDarkLow
        : ClayColors.surfaceContainerLow;
    final Color labelColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color valueColor =
        isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
        boxShadow: ClayShadows.pressed(isDark: isDark, scale: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ClayTypography.labelSm(color: labelColor),
          ),
          const SizedBox(height: 4.0),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: ClayTypography.labelLg(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreWeightFooter extends StatelessWidget {
  const _ScoreWeightFooter({
    required this.report,
    required this.isDark,
  });

  final ExecutiveHealthEntity report;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    return Text(
      'Rincian Skor: Tabungan ${report.savingsScore}/35 • Keseimbangan ${report.balanceScore}/25 • Runway ${report.runwayScore}/25 • Velocity ${report.velocityScore}/15',
      textAlign: TextAlign.center,
      style: ClayTypography.bodySm(color: textColor),
    );
  }
}
