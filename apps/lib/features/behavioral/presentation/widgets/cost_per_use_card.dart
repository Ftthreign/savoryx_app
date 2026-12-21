import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';

/// Claymorphism item card showing purchase price, usage count, real Cost-per-Use,
/// and a tactile `+1 Pakai` button.
class CostPerUseCard extends StatelessWidget {
  const CostPerUseCard({
    super.key,
    required this.item,
    required this.onLogUsage,
  });

  final CostPerUseItemEntity item;
  final VoidCallback onLogUsage;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color subtitleColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return ClayCard(
      key: ValueKey<String>('cost_per_use_card_${item.id}'),
      borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.headlineSm(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'Harga ${CurrencyFormatter.formatMinorUnit(item.purchasePriceMinorUnits)} • ${item.usageCount}x pakai',
                  style: ClayTypography.bodySm(color: subtitleColor),
                ),
                const SizedBox(height: 6.0),
                Text(
                  '${CurrencyFormatter.formatMinorUnit(item.costPerUseMinorUnits)} / pakai',
                  style: ClayTypography.labelLg(
                    color:
                        isDark ? ClayColors.tertiaryAccent : ClayColors.tertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          ClayButton(
            key: ValueKey<String>('cost_per_use_increment_${item.id}'),
            color: ClayColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
            padding:
                const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
            onTap: onLogUsage,
            child: Text(
              '+1 Pakai',
              style: ClayTypography.labelMd(color: ClayColors.onTertiary),
            ),
          ),
        ],
      ),
    );
  }
}
