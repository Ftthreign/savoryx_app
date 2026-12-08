import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/utils/rollover_engine.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/budget/presentation/widgets/clay_spending_pace_painter.dart';

/// Claymorphism card visualizing Daily Safe-to-Spend allowance, remaining cycle
/// days, rolling budget breakdown, and the semantic Spending Pace Gauge.
class DailySafeToSpendCard extends StatelessWidget {
  const DailySafeToSpendCard({
    super.key,
    required this.runway,
    this.appliedRollover,
    this.currency = 'IDR',
    this.isPrivacyMasked = false,
    this.title = 'Daily Safe-to-Spend',
    this.onTap,
  });

  final DailyRunwayResult runway;
  final BigInt? appliedRollover;
  final String currency;
  final bool isPrivacyMasked;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    final _PaceTheme paceTheme = _PaceTheme.fromStatus(
      runway.paceStatus,
      isDark: isDark,
    );

    return ClayCard(
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(18.0),
      onTap: onTap,
      semanticLabel: '$title ${paceTheme.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _RunwayHeaderRow(
            title: title,
            remainingDays: runway.remainingDaysInMonth,
            paceTheme: paceTheme,
            onSurface: onSurface,
            mutedText: mutedText,
          ),
          const SizedBox(height: 12.0),
          _AnimatedSafeToSpendAmount(
            dailyAmount: runway.dailySafeToSpend,
            currency: currency,
            isPrivacyMasked: isPrivacyMasked,
            amountColor: runway.paceStatus == SpendingPaceStatus.overspending
                ? ClayColors.primary
                : onSurface,
            mutedText: mutedText,
          ),
          const SizedBox(height: 14.0),
          _SpendingPaceGaugeSection(
            paceBasisPoints: runway.spendingPaceBasisPoints,
            paceTheme: paceTheme,
            isDark: isDark,
            mutedText: mutedText,
          ),
          const SizedBox(height: 14.0),
          _RunwayBreakdownRow(
            remainingBudget: runway.remainingBudget,
            effectiveBudget: runway.effectiveBudget,
            appliedRollover: appliedRollover,
            currency: currency,
            isPrivacyMasked: isPrivacyMasked,
            isDark: isDark,
            onSurface: onSurface,
            mutedText: mutedText,
          ),
        ],
      ),
    );
  }
}

class _PaceTheme {
  const _PaceTheme({
    required this.label,
    required this.gaugeColor,
    required this.highlightColor,
    required this.badgeBackground,
    required this.badgeForeground,
  });

  final String label;
  final Color gaugeColor;
  final Color highlightColor;
  final Color badgeBackground;
  final Color badgeForeground;

  factory _PaceTheme.fromStatus(
    SpendingPaceStatus status, {
    required bool isDark,
  }) {
    switch (status) {
      case SpendingPaceStatus.onTrack:
        return _PaceTheme(
          label: 'Hemat',
          gaugeColor: ClayColors.tertiaryAccent,
          highlightColor: ClayColors.tertiaryGlint,
          badgeBackground: isDark
              ? ClayColors.tertiaryContainer.withOpacity(0.45)
              : ClayColors.tertiaryChip,
          badgeForeground:
              isDark ? ClayColors.tertiaryGlint : ClayColors.onTertiaryFixed,
        );
      case SpendingPaceStatus.caution:
        return const _PaceTheme(
          label: 'Hati-Hati',
          gaugeColor: ClayColors.secondaryRim,
          highlightColor: ClayColors.secondaryFixed,
          badgeBackground: ClayColors.secondaryContainer,
          badgeForeground: ClayColors.onSecondaryContainer,
        );
      case SpendingPaceStatus.overspending:
        return const _PaceTheme(
          label: 'Boros',
          gaugeColor: ClayColors.primary,
          highlightColor: ClayColors.primaryHighlight,
          badgeBackground: ClayColors.errorContainer,
          badgeForeground: ClayColors.onErrorContainer,
        );
    }
  }
}

class _RunwayHeaderRow extends StatelessWidget {
  const _RunwayHeaderRow({
    required this.title,
    required this.remainingDays,
    required this.paceTheme,
    required this.onSurface,
    required this.mutedText,
  });

  final String title;
  final int remainingDays;
  final _PaceTheme paceTheme;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final String cycleText = remainingDays == 1
        ? 'Hari terakhir siklus'
        : '$remainingDays hari tersisa';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ClayTypography.headlineSm(color: onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                cycleText,
                style: ClayTypography.bodySm(color: mutedText),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8.0),
        Container(
          key: const Key('daily_runway_pace_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
          decoration: BoxDecoration(
            color: paceTheme.badgeBackground,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Text(
            paceTheme.label,
            style: ClayTypography.labelSm(color: paceTheme.badgeForeground),
          ),
        ),
      ],
    );
  }
}

class _AnimatedSafeToSpendAmount extends StatelessWidget {
  const _AnimatedSafeToSpendAmount({
    required this.dailyAmount,
    required this.currency,
    required this.isPrivacyMasked,
    required this.amountColor,
    required this.mutedText,
  });

  final BigInt dailyAmount;
  final String currency;
  final bool isPrivacyMasked;
  final Color amountColor;
  final Color mutedText;

  static int _safeMinorInt(BigInt amount) =>
      amount.isValidInt ? amount.toInt() : amount.abs().toInt();

  @override
  Widget build(BuildContext context) {
    final bool disableMotion = MediaQuery.disableAnimationsOf(context);
    final int targetMinor = _safeMinorInt(dailyAmount);

    if (disableMotion || isPrivacyMasked || !dailyAmount.isValidInt) {
      final String staticFormatted = CurrencyFormatter.formatMasked(
        targetMinor,
        isMasked: isPrivacyMasked,
        currency: currency,
      );
      return _AmountRow(
        formattedAmount: staticFormatted,
        amountColor: amountColor,
        mutedText: mutedText,
      );
    }

    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: targetMinor),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, animatedMinor, _) {
        final String formatted = CurrencyFormatter.formatMasked(
          animatedMinor,
          isMasked: false,
          currency: currency,
        );
        return _AmountRow(
          formattedAmount: formatted,
          amountColor: amountColor,
          mutedText: mutedText,
        );
      },
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.formattedAmount,
    required this.amountColor,
    required this.mutedText,
  });

  final String formattedAmount;
  final Color amountColor;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6.0,
      children: [
        Text(
          formattedAmount,
          key: const Key('daily_safe_to_spend_amount'),
          style: ClayTypography.headlineLg(color: amountColor),
        ),
        Text(
          '/ hari',
          style: ClayTypography.bodySm(color: mutedText),
        ),
      ],
    );
  }
}

class _SpendingPaceGaugeSection extends StatelessWidget {
  const _SpendingPaceGaugeSection({
    required this.paceBasisPoints,
    required this.paceTheme,
    required this.isDark,
    required this.mutedText,
  });

  final int paceBasisPoints;
  final _PaceTheme paceTheme;
  final bool isDark;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final int wholePercent = paceBasisPoints ~/ 100;
    final Color trackColor = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerHigh.withOpacity(0.65);
    final Color markerColor =
        isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Laju Belanja',
                style: ClayTypography.labelSm(color: mutedText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8.0),
            Flexible(
              child: Text(
                '$wholePercent% dari target harian',
                key: const Key('daily_runway_pace_percent'),
                style: ClayTypography.labelSm(color: paceTheme.gaugeColor),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8.0),
        SizedBox(
          width: double.infinity,
          height: 18.0,
          child: CustomPaint(
            key: const Key('clay_spending_pace_gauge'),
            painter: ClaySpendingPacePainter(
              paceBasisPoints: paceBasisPoints,
              trackColor: trackColor,
              fillColor: paceTheme.gaugeColor,
              highlightColor: paceTheme.highlightColor,
              markerColor: markerColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _RunwayBreakdownRow extends StatelessWidget {
  const _RunwayBreakdownRow({
    required this.remainingBudget,
    required this.effectiveBudget,
    required this.appliedRollover,
    required this.currency,
    required this.isPrivacyMasked,
    required this.isDark,
    required this.onSurface,
    required this.mutedText,
  });

  final BigInt remainingBudget;
  final BigInt effectiveBudget;
  final BigInt? appliedRollover;
  final String currency;
  final bool isPrivacyMasked;
  final bool isDark;
  final Color onSurface;
  final Color mutedText;

  static int _safeMinorInt(BigInt amount) =>
      amount.isValidInt ? amount.toInt() : amount.abs().toInt();

  @override
  Widget build(BuildContext context) {
    final String remainingText = CurrencyFormatter.formatMasked(
      _safeMinorInt(remainingBudget),
      isMasked: isPrivacyMasked,
      currency: currency,
    );
    final String effectiveText = CurrencyFormatter.formatMasked(
      _safeMinorInt(effectiveBudget),
      isMasked: isPrivacyMasked,
      currency: currency,
    );

    final BigInt? rollover = appliedRollover;
    String? rolloverTag;
    if (rollover != null && rollover != BigInt.zero && !isPrivacyMasked) {
      final int absMinor = _safeMinorInt(rollover.abs());
      final String compact = CurrencyFormatter.formatCompactRupiah(
        absMinor,
        prefix: 'Rp ',
      );
      rolloverTag = rollover > BigInt.zero ? '+$compact' : '-$compact';
    }

    final Color bgTint = isDark
        ? ClayColors.surfaceContainerDarkLow
        : ClayColors.surfaceContainerLow;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sisa Anggaran',
                  style: ClayTypography.bodySm(color: mutedText),
                ),
                const SizedBox(height: 2.0),
                Text(
                  remainingText,
                  style: ClayTypography.labelMd(
                    color: remainingBudget < BigInt.zero
                        ? ClayColors.primary
                        : onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  rolloverTag != null
                      ? 'Efektif ($rolloverTag)'
                      : 'Efektif Bulan Ini',
                  style: ClayTypography.bodySm(color: mutedText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2.0),
                Text(
                  effectiveText,
                  style: ClayTypography.labelMd(color: onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
