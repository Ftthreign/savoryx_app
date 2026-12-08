import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/vault/presentation/widgets/clay_vault_gauge_painter.dart';

/// Claymorphism card displaying a virtual Sinking Fund vault, its curved goal gauge,
/// countdown indicator, and tactile allocate/withdraw controls.
class ClayVaultCard extends StatelessWidget {
  const ClayVaultCard({
    super.key,
    required this.name,
    required this.currentBalance,
    this.targetAmount,
    this.targetDate,
    this.currency = 'IDR',
    this.icon = Icons.savings_outlined,
    this.accentColor,
    this.isLocked = false,
    this.isPrivacyMasked = false,
    this.referenceDate,
    this.onAllocate,
    this.onWithdraw,
    this.onTap,
  });

  final String name;
  final BigInt currentBalance;
  final BigInt? targetAmount;
  final DateTime? targetDate;
  final String currency;
  final IconData icon;
  final Color? accentColor;
  final bool isLocked;
  final bool isPrivacyMasked;
  final DateTime? referenceDate;
  final VoidCallback? onAllocate;
  final VoidCallback? onWithdraw;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color effectiveAccent = accentColor ?? ClayColors.tertiaryAccent;

    final int progressBps = BalanceSegregator.computeProgressBasisPoints(
      currentBalance: currentBalance,
      targetAmount: targetAmount,
    );
    final String percentText =
        BalanceSegregator.formatProgressPercent(progressBps);
    final bool canWithdraw = !isLocked && currentBalance > BigInt.zero;

    return ClayCard(
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(18.0),
      onTap: onTap,
      semanticLabel: 'Vault $name',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _VaultHeaderRow(
            name: name,
            icon: icon,
            accentColor: effectiveAccent,
            isLocked: isLocked,
            targetDate: targetDate,
            referenceDate: referenceDate,
            onSurface: onSurface,
            mutedText: mutedText,
            isDark: isDark,
          ),
          const SizedBox(height: 16.0),
          Row(
            children: [
              _VaultProgressGauge(
                progressBps: progressBps,
                percentText: percentText,
                accentColor: effectiveAccent,
                onSurface: onSurface,
                isDark: isDark,
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: _VaultAmountDetails(
                  currentBalance: currentBalance,
                  targetAmount: targetAmount,
                  currency: currency,
                  isPrivacyMasked: isPrivacyMasked,
                  onSurface: onSurface,
                  mutedText: mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          _VaultActionRow(
            canWithdraw: canWithdraw,
            isDark: isDark,
            onAllocate: onAllocate,
            onWithdraw: canWithdraw ? onWithdraw : null,
          ),
        ],
      ),
    );
  }
}

class _VaultHeaderRow extends StatelessWidget {
  const _VaultHeaderRow({
    required this.name,
    required this.icon,
    required this.accentColor,
    required this.isLocked,
    required this.targetDate,
    required this.referenceDate,
    required this.onSurface,
    required this.mutedText,
    required this.isDark,
  });

  final String name;
  final IconData icon;
  final Color accentColor;
  final bool isLocked;
  final DateTime? targetDate;
  final DateTime? referenceDate;
  final Color onSurface;
  final Color mutedText;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final int? remainingDays = targetDate == null
        ? null
        : BalanceSegregator.computeRemainingDays(
            targetDate: targetDate!,
            referenceDate: referenceDate,
          );

    return Row(
      children: [
        Container(
          width: 42.0,
          height: 42.0,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(isDark ? 0.24 : 0.18),
            borderRadius: BorderRadius.circular(14.0),
          ),
          child: Icon(icon, color: accentColor, size: 22.0),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.headlineSm(color: onSurface),
              ),
              if (remainingDays != null)
                Text(
                  remainingDays == 0
                      ? 'Target jatuh tempo'
                      : '$remainingDays hari lagi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.bodySm(color: mutedText),
                ),
            ],
          ),
        ),
        if (isLocked) ...[
          const SizedBox(width: 8.0),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 5.0,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? ClayColors.surfaceContainerDarkHigh
                  : ClayColors.secondaryContainer,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 13.0,
                  color: isDark
                      ? ClayColors.secondaryContainer
                      : ClayColors.onSecondaryContainer,
                ),
                const SizedBox(width: 4.0),
                Text(
                  'Terkunci',
                  style: ClayTypography.labelSm(
                    color: isDark
                        ? ClayColors.secondaryContainer
                        : ClayColors.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _VaultProgressGauge extends StatelessWidget {
  const _VaultProgressGauge({
    required this.progressBps,
    required this.percentText,
    required this.accentColor,
    required this.onSurface,
    required this.isDark,
  });

  final int progressBps;
  final String percentText;
  final Color accentColor;
  final Color onSurface;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerHigh;

    return SizedBox(
      width: 72.0,
      height: 72.0,
      child: CustomPaint(
        painter: ClayVaultGaugePainter(
          progressBasisPoints: progressBps,
          trackColor: trackColor,
          fillColor: accentColor,
          highlightColor: ClayColors.tertiaryGlint.withOpacity(0.7),
        ),
        child: Center(
          child: Text(
            percentText,
            style: ClayTypography.labelMd(color: onSurface),
          ),
        ),
      ),
    );
  }
}

class _VaultAmountDetails extends StatelessWidget {
  const _VaultAmountDetails({
    required this.currentBalance,
    required this.targetAmount,
    required this.currency,
    required this.isPrivacyMasked,
    required this.onSurface,
    required this.mutedText,
  });

  final BigInt currentBalance;
  final BigInt? targetAmount;
  final String currency;
  final bool isPrivacyMasked;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final String savedText = CurrencyFormatter.formatMasked(
      currentBalance.toInt(),
      isMasked: isPrivacyMasked,
      currency: currency,
    );
    final BigInt? target = targetAmount;
    final String? targetText = target == null
        ? null
        : CurrencyFormatter.formatMasked(
            target.toInt(),
            isMasked: isPrivacyMasked,
            currency: currency,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dana Terkumpul',
          style: ClayTypography.labelSm(color: mutedText),
        ),
        const SizedBox(height: 2.0),
        Text(
          savedText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ClayTypography.headlineMd(color: onSurface),
        ),
        if (targetText != null) ...[
          const SizedBox(height: 2.0),
          Text(
            'Target: $targetText',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ClayTypography.bodySm(color: mutedText),
          ),
        ],
      ],
    );
  }
}

class _VaultActionRow extends StatelessWidget {
  const _VaultActionRow({
    required this.canWithdraw,
    required this.isDark,
    required this.onAllocate,
    required this.onWithdraw,
  });

  final bool canWithdraw;
  final bool isDark;
  final VoidCallback? onAllocate;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final Color secondarySurface = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerLow;
    final Color secondaryText = canWithdraw
        ? Theme.of(context).colorScheme.onSurface
        : (isDark
            ? ClayColors.onSurfaceVariantDark.withOpacity(0.45)
            : ClayColors.onSurfaceVariant.withOpacity(0.45));

    return Row(
      children: [
        Expanded(
          child: ClayButton(
            onTap: onAllocate,
            color: ClayColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(16.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 11.0,
            ),
            semanticLabel: 'Alokasikan Dana',
            child: Center(
              child: Text(
                'Alokasikan Dana',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.labelMd(color: ClayColors.onTertiary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: ClayButton(
            onTap: onWithdraw,
            color: secondarySurface,
            borderRadius: BorderRadius.circular(16.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 11.0,
            ),
            semanticLabel: 'Tarik Saldo',
            child: Center(
              child: Text(
                'Tarik Saldo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.labelMd(color: secondaryText),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
