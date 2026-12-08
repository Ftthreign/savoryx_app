import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/utils/financial_math.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/analytics/presentation/widgets/clay_donut_chart.dart';

/// Claymorphism category breakdown list synced bidirectionally with [ClayDonutChart].
class CategoryBreakdownList extends StatelessWidget {
  const CategoryBreakdownList({
    super.key,
    required this.segments,
    this.selectedIndex,
    this.onSegmentSelected,
    this.currency = 'IDR',
    this.isMasked = false,
    this.emptyMessage = 'Belum ada pengeluaran pada periode ini.',
  });

  final List<ClayDonutSegment> segments;
  final int? selectedIndex;
  final ValueChanged<int?>? onSegmentSelected;
  final String currency;
  final bool isMasked;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final List<ChartAngleSegment> angleSegments =
        ChartAngleCalculator.computeSegments(
      segments.map((ClayDonutSegment s) => s.amountMinorUnits).toList(),
    );

    if (segments.isEmpty || angleSegments.isEmpty) {
      return ClayCard(
        borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
        child: Center(
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: ClayTypography.bodyMd(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < segments.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == segments.length - 1 ? 0 : 10.0),
            child: _CategoryBreakdownTile(
              key: ValueKey<String>('category_breakdown_${segments[i].id}'),
              segment: segments[i],
              basisPoints: angleSegments[i].basisPoints,
              isSelected: selectedIndex == i,
              currency: currency,
              isMasked: isMasked,
              onTap: onSegmentSelected == null
                  ? null
                  : () => onSegmentSelected?.call(selectedIndex == i ? null : i),
            ),
          ),
      ],
    );
  }
}

class _CategoryBreakdownTile extends StatelessWidget {
  const _CategoryBreakdownTile({
    super.key,
    required this.segment,
    required this.basisPoints,
    required this.isSelected,
    required this.currency,
    required this.isMasked,
    this.onTap,
  });

  final ClayDonutSegment segment;
  final int basisPoints;
  final bool isSelected;
  final String currency;
  final bool isMasked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Color trackColor = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerHigh;
    final Color cardBg = isSelected
        ? segment.color.withAlpha(isDark ? 42 : 24)
        : (isDark
            ? ClayColors.surfaceContainerDark
            : ClayColors.surfaceContainerLowest);

    final String amountText = isMasked
        ? AppConstants.privacyMask
        : CurrencyFormatter.formatMinorUnit(
            segment.amountMinorUnits,
            currency: currency,
          );
    final String pctText =
        ChartAngleCalculator.formatBasisPointsPercentage(basisPoints);
    final double barFactor =
        basisPoints.clamp(0, FinancialMath.basisPointsScale) /
            FinancialMath.basisPointsScale;

    return ClayCard(
      color: cardBg,
      borderRadius: BorderRadius.circular(20.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      onTap: onTap,
      semanticLabel: '${segment.label}, $amountText, $pctText',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12.0,
                height: 12.0,
                decoration: BoxDecoration(
                  color: segment.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  segment.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.labelLg(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                amountText,
                style: ClayTypography.labelLg(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8.0),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                decoration: BoxDecoration(
                  color: segment.color.withAlpha(28),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  pctText,
                  style: ClayTypography.labelSm(color: segment.color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double targetWidth = constraints.maxWidth * barFactor;
              return Container(
                height: 8.0,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(999.0),
                ),
                alignment: Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: targetWidth,
                  height: 8.0,
                  decoration: BoxDecoration(
                    color: segment.color,
                    borderRadius: BorderRadius.circular(999.0),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
