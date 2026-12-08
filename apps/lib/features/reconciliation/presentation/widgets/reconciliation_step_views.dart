import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/utils/math_evaluator.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/transaction/presentation/widgets/clay_keypad.dart';

/// Step 1: Account selector list for physical balance audit.
class ReconciliationAccountStepView extends StatelessWidget {
  const ReconciliationAccountStepView({
    super.key,
    required this.accounts,
    required this.selectedAccountId,
    required this.onSelectAccount,
  });

  final List<AccountEntity> accounts;
  final String? selectedAccountId;
  final ValueChanged<AccountEntity> onSelectAccount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    if (accounts.isEmpty) {
      return Center(
        child: ClayCard(
          borderRadius: BorderRadius.circular(24.0),
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'Belum ada akun aktif untuk direkonsiliasi.',
            textAlign: TextAlign.center,
            style: ClayTypography.bodyMd(color: mutedText),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      itemCount: accounts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12.0),
      itemBuilder: (context, index) {
        final AccountEntity acc = accounts[index];
        final bool isSelected = acc.id == selectedAccountId;
        final Color cardColor = isSelected
            ? (isDark
                ? ClayColors.surfaceContainerDarkHigh
                : ClayColors.secondaryContainer)
            : (isDark
                ? ClayColors.surfaceContainerDark
                : ClayColors.surfaceContainerLowest);

        return ClayCard(
          color: cardColor,
          borderRadius: BorderRadius.circular(22.0),
          padding: const EdgeInsets.all(16.0),
          onTap: () => onSelectAccount(acc),
          semanticLabel: 'Pilih akun ${acc.name}',
          child: Row(
            children: [
              Container(
                width: 42.0,
                height: 42.0,
                decoration: BoxDecoration(
                  color: (isSelected
                          ? ClayColors.secondary
                          : ClayColors.tertiaryAccent)
                      .withOpacity(isDark ? 0.25 : 0.16),
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Icon(
                  _iconForAccountType(acc.type),
                  color: isSelected
                      ? (isDark
                          ? ClayColors.secondaryContainer
                          : ClayColors.secondary)
                      : ClayColors.tertiaryAccent,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      acc.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.headlineSm(color: onSurface),
                    ),
                    Text(
                      acc.type.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.bodySm(color: mutedText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.formatMinorUnit(
                      acc.balance,
                      currency: acc.currency,
                    ),
                    style: ClayTypography.labelLg(color: onSurface),
                  ),
                  if (isSelected)
                    Text(
                      'Dipilih',
                      style: ClayTypography.labelSm(
                        color: isDark
                            ? ClayColors.secondaryContainer
                            : ClayColors.onSecondaryContainer,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _iconForAccountType(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return Icons.payments_outlined;
      case AccountType.bank:
        return Icons.account_balance_outlined;
      case AccountType.eWallet:
        return Icons.account_balance_wallet_outlined;
      case AccountType.creditCard:
        return Icons.credit_card_outlined;
      case AccountType.investment:
        return Icons.trending_up_rounded;
      case AccountType.asset:
        return Icons.savings_outlined;
    }
  }
}

/// Step 2: Physical balance keypad input and optional audit notes.
class ReconciliationPhysicalInputStepView extends StatelessWidget {
  const ReconciliationPhysicalInputStepView({
    super.key,
    required this.account,
    required this.expression,
    required this.evaluatedPhysicalBalance,
    required this.notesController,
    required this.onDigitPressed,
    required this.onOperatorPressed,
    required this.onClear,
    required this.onBackspace,
    required this.onAcceleratorPressed,
    required this.onMatchBookBalance,
  });

  final AccountEntity account;
  final String expression;
  final BigInt evaluatedPhysicalBalance;
  final TextEditingController notesController;
  final ValueChanged<String> onDigitPressed;
  final ValueChanged<String> onOperatorPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final ValueChanged<int> onAcceleratorPressed;
  final VoidCallback onMatchBookBalance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    final String bookFormatted = CurrencyFormatter.formatMinorUnit(
      account.balance,
      currency: account.currency,
    );
    final String physicalFormatted = CurrencyFormatter.formatMinorUnit(
      evaluatedPhysicalBalance.toInt(),
      currency: account.currency,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saldo aplikasi (${account.name}): $bookFormatted',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.bodySm(color: mutedText),
                ),
              ),
              const SizedBox(width: 8.0),
              ClayButton(
                onTap: onMatchBookBalance,
                color: ClayColors.secondaryContainer,
                borderRadius: BorderRadius.circular(12.0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                semanticLabel: 'Samakan Saldo Catatan',
                child: Text(
                  'Sama',
                  style: ClayTypography.labelSm(
                    color: ClayColors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          ClayCard(
            borderRadius: BorderRadius.circular(20.0),
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 14.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (MathEvaluator.hasOperator(expression))
                  Text(
                    expression,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ClayTypography.bodySm(color: mutedText),
                  ),
                Text(
                  physicalFormatted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayTypography.headlineLg(color: onSurface),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10.0),
          TextField(
            controller: notesController,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'Catatan audit fisik (opsional)',
              counterText: '',
              filled: true,
              fillColor: isDark
                  ? ClayColors.surfaceContainerDark
                  : ClayColors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.0),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          ClayKeypad(
            onDigitPressed: onDigitPressed,
            onOperatorPressed: onOperatorPressed,
            onClear: onClear,
            onBackspace: onBackspace,
            onAcceleratorPressed: onAcceleratorPressed,
          ),
        ],
      ),
    );
  }
}

/// Step 3: Side-by-side comparison showing Surplus, Deficit, or Exact Match.
class ReconciliationComparisonStepView extends StatelessWidget {
  const ReconciliationComparisonStepView({
    super.key,
    required this.account,
    required this.physicalBalance,
    required this.allocatedVaultsBalance,
  });

  final AccountEntity account;
  final BigInt physicalBalance;
  final BigInt allocatedVaultsBalance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    final BigInt bookBalance = BigInt.from(account.balance);
    final BigInt difference = physicalBalance - bookBalance;
    final bool isSurplus = difference > BigInt.zero;
    final bool isDeficit = difference < BigInt.zero;

    final BalanceSegregationResult vaultCheck = BalanceSegregator.segregate(
      physicalBalance: physicalBalance,
      vaultBalances: [allocatedVaultsBalance],
    );

    final String statusTitle = isSurplus
        ? 'Surplus (Selisih Lebih)'
        : (isDeficit ? 'Defisit (Selisih Kurang)' : 'Cocok (Seimbang)');
    final Color badgeBg = isSurplus
        ? ClayColors.tertiaryFixed
        : (isDeficit
            ? ClayColors.errorContainer
            : ClayColors.secondaryContainer);
    final Color badgeText = isSurplus
        ? ClayColors.onTertiaryFixed
        : (isDeficit
            ? ClayColors.onErrorContainer
            : ClayColors.onSecondaryContainer);

    final String diffSign = isSurplus ? '+' : (isDeficit ? '-' : '');
    final String diffFormatted = CurrencyFormatter.formatMinorUnit(
      difference.abs().toInt(),
      currency: account.currency,
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClayCard(
            borderRadius: BorderRadius.circular(24.0),
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Text(
                    statusTitle,
                    style: ClayTypography.labelMd(color: badgeText),
                  ),
                ),
                const SizedBox(height: 14.0),
                _ComparisonRow(
                  label: 'Saldo Catatan Aplikasi',
                  value: CurrencyFormatter.formatMinorUnit(
                    bookBalance.toInt(),
                    currency: account.currency,
                  ),
                  onSurface: onSurface,
                  mutedText: mutedText,
                ),
                const SizedBox(height: 10.0),
                _ComparisonRow(
                  label: 'Saldo Fisik Nyata',
                  value: CurrencyFormatter.formatMinorUnit(
                    physicalBalance.toInt(),
                    currency: account.currency,
                  ),
                  onSurface: onSurface,
                  mutedText: mutedText,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(),
                ),
                _ComparisonRow(
                  label: 'Selisih Audit',
                  value: '$diffSign$diffFormatted',
                  onSurface: isDeficit
                      ? ClayColors.error
                      : (isSurplus ? ClayColors.tertiary : onSurface),
                  mutedText: mutedText,
                  isBold: true,
                ),
              ],
            ),
          ),
          if (vaultCheck.isOverAllocated) ...[
            const SizedBox(height: 12.0),
            ClayCard(
              color: ClayColors.errorContainer,
              borderRadius: BorderRadius.circular(20.0),
              padding: const EdgeInsets.all(14.0),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: ClayColors.onErrorContainer,
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: Text(
                      'Peringatan: Saldo fisik lebih kecil dari total alokasi Sinking Vaults (${CurrencyFormatter.formatMinorUnit(allocatedVaultsBalance.toInt(), currency: account.currency)}).',
                      style: ClayTypography.bodySm(
                        color: ClayColors.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Step 4: Final immutable ledger audit confirmation view.
class ReconciliationConfirmationStepView extends StatelessWidget {
  const ReconciliationConfirmationStepView({
    super.key,
    required this.account,
    required this.physicalBalance,
    required this.notes,
  });

  final AccountEntity account;
  final BigInt physicalBalance;
  final String notes;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    final BigInt difference = physicalBalance - BigInt.from(account.balance);
    final bool hasAdjustment = difference != BigInt.zero;

    return SingleChildScrollView(
      child: ClayCard(
        borderRadius: BorderRadius.circular(24.0),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Konfirmasi Audit',
              style: ClayTypography.headlineSm(color: onSurface),
            ),
            const SizedBox(height: 12.0),
            _ComparisonRow(
              label: 'Akun Diaudit',
              value: account.name,
              onSurface: onSurface,
              mutedText: mutedText,
            ),
            const SizedBox(height: 8.0),
            _ComparisonRow(
              label: 'Saldo Akhir Baru',
              value: CurrencyFormatter.formatMinorUnit(
                physicalBalance.toInt(),
                currency: account.currency,
              ),
              onSurface: onSurface,
              mutedText: mutedText,
              isBold: true,
            ),
            const SizedBox(height: 8.0),
            _ComparisonRow(
              label: 'Mutasi Penyesuaian',
              value: hasAdjustment
                  ? 'RECONCILIATION_ADJUSTMENT'
                  : 'Tidak ada (Saldo Cocok)',
              onSurface: onSurface,
              mutedText: mutedText,
            ),
            if (notes.trim().isNotEmpty) ...[
              const SizedBox(height: 8.0),
              Text(
                'Catatan: ${notes.trim()}',
                style: ClayTypography.bodySm(color: mutedText),
              ),
            ],
            const SizedBox(height: 14.0),
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: isDark
                    ? ClayColors.surfaceContainerDarkHigh
                    : ClayColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: Text(
                'Prinsip Audit Ledger: Riwayat transaksi lampau tidak akan diubah atau dihapus. Penyesuaian dicatat sebagai entri audit terpisah.',
                style: ClayTypography.bodySm(color: mutedText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.value,
    required this.onSurface,
    required this.mutedText,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color onSurface;
  final Color mutedText;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: ClayTypography.bodyMd(color: mutedText),
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          value,
          style: isBold
              ? ClayTypography.headlineSm(color: onSurface)
              : ClayTypography.labelLg(color: onSurface),
        ),
      ],
    );
  }
}
