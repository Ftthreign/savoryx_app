import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';

/// Claymorphism 14-Day Regret Audit prompt card for a due Wants purchase.
class RegretAuditCard extends StatelessWidget {
  const RegretAuditCard({
    super.key,
    required this.dueTransaction,
    required this.onSelectVerdict,
  });

  final DueRegretTransactionEntity dueTransaction;
  final ValueChanged<RegretVerdict> onSelectVerdict;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color subtitleColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final String title = (dueTransaction.note ?? '').trim().isNotEmpty
        ? dueTransaction.note!.trim()
        : dueTransaction.categoryName;

    return ClayCard(
      key: ValueKey<String>(
        'regret_audit_card_${dueTransaction.transactionId}',
      ),
      borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.headlineSm(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      '${dueTransaction.categoryName} • 14+ hari lalu',
                      style: ClayTypography.bodySm(color: subtitleColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                CurrencyFormatter.formatMinorUnit(
                  dueTransaction.amountMinorUnits,
                  currency: dueTransaction.currency,
                ),
                style: ClayTypography.labelLg(
                  color: isDark ? ClayColors.primaryHighlight : ClayColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(
            'Apakah pembelian ini terasa sepadan setelah 14 hari?',
            style: ClayTypography.bodySm(color: subtitleColor),
          ),
          const SizedBox(height: 10.0),
          Row(
            children: RegretVerdict.values.map((RegretVerdict verdict) {
              final Color buttonColor = switch (verdict) {
                RegretVerdict.satisfied => ClayColors.tertiaryContainer,
                RegretVerdict.neutral => isDark
                    ? ClayColors.surfaceContainerDarkHigh
                    : ClayColors.secondaryFixed,
                RegretVerdict.regret => ClayColors.primary,
              };
              final Color textColor = switch (verdict) {
                RegretVerdict.satisfied => ClayColors.onTertiary,
                RegretVerdict.neutral =>
                  isDark ? ClayColors.onSurfaceDark : ClayColors.secondary,
                RegretVerdict.regret => ClayColors.onPrimary,
              };

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: verdict == RegretVerdict.regret ? 0.0 : 8.0,
                  ),
                  child: ClayButton(
                    key: ValueKey<String>(
                      'regret_verdict_${dueTransaction.transactionId}_${verdict.name}',
                    ),
                    color: buttonColor,
                    borderRadius:
                        BorderRadius.circular(AppConstants.clayRadiusSm),
                    padding: const EdgeInsets.symmetric(vertical: 9.0),
                    onTap: () => onSelectVerdict(verdict),
                    child: Center(
                      child: Text(
                        verdict.displayLabel,
                        style: ClayTypography.labelSm(color: textColor),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
