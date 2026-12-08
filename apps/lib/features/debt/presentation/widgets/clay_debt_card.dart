import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';

/// Claymorphism card displaying a peer debt record (`LENT` or `BORROWED`) with
/// contact avatar initials, remaining vs total amount, due-date status badge,
/// settled badge, and one-tap Settle Debt action.
class ClayDebtCard extends StatelessWidget {
  const ClayDebtCard({
    super.key,
    required this.debt,
    this.currency = 'IDR',
    this.isPrivacyMasked = false,
    this.referenceDate,
    this.onSettle,
    this.onTap,
  });

  final DebtEntity debt;
  final String currency;
  final bool isPrivacyMasked;
  final DateTime? referenceDate;
  final VoidCallback? onSettle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color accentColor =
        debt.isLent ? ClayColors.tertiaryAccent : ClayColors.primary;
    final DateTime effectiveRefDate = referenceDate ?? DateTime.now().toUtc();
    final bool isOverdue = debt.isOverdueAt(effectiveRefDate);

    return ClayCard(
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(18.0),
      onTap: onTap,
      semanticLabel:
          '${debt.isLent ? 'Piutang' : 'Hutang'} ${debt.personName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _DebtHeaderRow(
            debt: debt,
            accentColor: accentColor,
            isDark: isDark,
            onSurface: onSurface,
            mutedText: mutedText,
          ),
          const SizedBox(height: 14.0),
          _DebtAmountSection(
            debt: debt,
            currency: currency,
            isPrivacyMasked: isPrivacyMasked,
            accentColor: accentColor,
            onSurface: onSurface,
            mutedText: mutedText,
          ),
          if (debt.note.trim().isNotEmpty) ...[
            const SizedBox(height: 8.0),
            Text(
              debt.note.trim(),
              style: ClayTypography.bodySm(color: mutedText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14.0),
          _DebtFooterRow(
            debt: debt,
            isOverdue: isOverdue,
            isDark: isDark,
            mutedText: mutedText,
            accentColor: accentColor,
            onSettle: onSettle,
          ),
        ],
      ),
    );
  }
}

class _DebtHeaderRow extends StatelessWidget {
  const _DebtHeaderRow({
    required this.debt,
    required this.accentColor,
    required this.isDark,
    required this.onSurface,
    required this.mutedText,
  });

  final DebtEntity debt;
  final Color accentColor;
  final bool isDark;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final Color badgeBg = debt.isLent
        ? (isDark
            ? ClayColors.tertiaryContainer.withOpacity(0.35)
            : ClayColors.tertiaryChip.withOpacity(0.7))
        : (isDark
            ? ClayColors.primaryDeep.withOpacity(0.35)
            : ClayColors.primaryContainer);

    final Color badgeFg = debt.isLent
        ? (isDark ? ClayColors.tertiaryGlint : ClayColors.tertiary)
        : (isDark ? ClayColors.primaryFixed : ClayColors.primary);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44.0,
          height: 44.0,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(isDark ? 0.24 : 0.16),
            borderRadius: BorderRadius.circular(14.0),
          ),
          child: Text(
            debt.initials,
            style: ClayTypography.labelLg(color: accentColor),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                debt.personName,
                style: ClayTypography.headlineSm(color: onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                debt.isLent ? 'Piutang Masuk' : 'Hutang Keluar',
                style: ClayTypography.bodySm(color: mutedText),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8.0),
        if (debt.isSettled)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 5.0,
            ),
            decoration: BoxDecoration(
              color: ClayColors.tertiaryChip,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              'Lunas',
              style: ClayTypography.labelSm(
                color: ClayColors.onTertiaryFixed,
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 5.0,
            ),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Text(
              debt.isLent ? 'LENT' : 'BORROWED',
              style: ClayTypography.labelSm(color: badgeFg),
            ),
          ),
      ],
    );
  }
}

class _DebtAmountSection extends StatelessWidget {
  const _DebtAmountSection({
    required this.debt,
    required this.currency,
    required this.isPrivacyMasked,
    required this.accentColor,
    required this.onSurface,
    required this.mutedText,
  });

  final DebtEntity debt;
  final String currency;
  final bool isPrivacyMasked;
  final Color accentColor;
  final Color onSurface;
  final Color mutedText;

  static int _safeMinorInt(BigInt amount) {
    return amount.isValidInt ? amount.toInt() : amount.abs().toInt();
  }

  @override
  Widget build(BuildContext context) {
    final String remainingText = CurrencyFormatter.formatMasked(
      _safeMinorInt(debt.remainingAmount),
      isMasked: isPrivacyMasked,
      currency: currency,
    );
    final String totalText = CurrencyFormatter.formatMasked(
      _safeMinorInt(debt.totalAmount),
      isMasked: isPrivacyMasked,
      currency: currency,
    );

    final bool isPartiallySettled =
        !debt.isSettled && debt.remainingAmount < debt.totalAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          debt.isSettled ? totalText : remainingText,
          style: ClayTypography.headlineMd(
            color: debt.isSettled ? mutedText : onSurface,
          ),
        ),
        if (isPartiallySettled) ...[
          const SizedBox(height: 2.0),
          Text(
            'Sisa dari total $totalText',
            style: ClayTypography.bodySm(color: mutedText),
          ),
        ],
      ],
    );
  }
}

class _DebtFooterRow extends StatelessWidget {
  const _DebtFooterRow({
    required this.debt,
    required this.isOverdue,
    required this.isDark,
    required this.mutedText,
    required this.accentColor,
    required this.onSettle,
  });

  final DebtEntity debt;
  final bool isOverdue;
  final bool isDark;
  final Color mutedText;
  final Color accentColor;
  final VoidCallback? onSettle;

  @override
  Widget build(BuildContext context) {
    final due = debt.dueDate;
    final String? formattedDue =
        due == null ? null : DateFormat('dd MMM yyyy').format(due.toLocal());

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 10.0,
      spacing: 8.0,
      children: [
        if (formattedDue != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 6.0,
            ),
            decoration: BoxDecoration(
              color: isOverdue
                  ? ClayColors.errorContainer
                  : (isDark
                      ? ClayColors.surfaceContainerDarkHigh
                      : ClayColors.surfaceContainerLow),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOverdue ? Icons.warning_amber_rounded : Icons.event_rounded,
                  size: 14.0,
                  color: isOverdue ? ClayColors.error : mutedText,
                ),
                const SizedBox(width: 5.0),
                Text(
                  isOverdue
                      ? 'Overdue • $formattedDue'
                      : 'Due • $formattedDue',
                  style: ClayTypography.labelSm(
                    color: isOverdue ? ClayColors.onErrorContainer : mutedText,
                  ),
                ),
              ],
            ),
          )
        else
          Text(
            'Tanpa tenggat waktu',
            style: ClayTypography.bodySm(color: mutedText),
          ),
        if (!debt.isSettled && onSettle != null)
          ClayButton(
            key: Key('settle_debt_btn_${debt.id}'),
            color: accentColor,
            borderRadius: BorderRadius.circular(20.0),
            minTouchTarget: true,
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 10.0,
            ),
            semanticLabel: 'Settle Debt ${debt.personName}',
            onTap: onSettle,
            child: Text(
              'Settle Debt',
              style: ClayTypography.labelMd(color: ClayColors.onPrimary),
            ),
          ),
      ],
    );
  }
}
