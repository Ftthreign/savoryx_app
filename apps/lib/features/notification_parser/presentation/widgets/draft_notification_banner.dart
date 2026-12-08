import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/category/domain/entities/category_entity.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';

typedef DraftApproveCallback = void Function(
  String draftId,
  String accountId,
  String? categoryId,
);

/// Claymorphism inbox banner showing pending offline bank/QRIS notification drafts
/// with smart account preselection and one-tap Quick Approve.
class DraftNotificationBanner extends StatefulWidget {
  const DraftNotificationBanner({
    super.key,
    required this.drafts,
    required this.accounts,
    this.categories = const <CategoryEntity>[],
    this.isSubmitting = false,
    required this.onApprove,
    required this.onDismiss,
  });

  final List<DraftTransactionEntity> drafts;
  final List<AccountEntity> accounts;
  final List<CategoryEntity> categories;
  final bool isSubmitting;
  final DraftApproveCallback onApprove;
  final ValueChanged<String> onDismiss;

  @override
  State<DraftNotificationBanner> createState() =>
      _DraftNotificationBannerState();
}

class _DraftNotificationBannerState extends State<DraftNotificationBanner> {
  String? _selectedAccountId;

  List<AccountEntity> get _activeAccounts =>
      widget.accounts.where((a) => !a.isDeleted).toList(growable: false);

  @override
  void initState() {
    super.initState();
    _syncDefaultAccountSelection();
  }

  @override
  void didUpdateWidget(covariant DraftNotificationBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final draftsChanged =
        oldWidget.drafts.firstOrNull?.id != widget.drafts.firstOrNull?.id;
    final accountsChanged = oldWidget.accounts.length != widget.accounts.length;
    if (draftsChanged || accountsChanged) {
      _syncDefaultAccountSelection();
    }
  }

  void _syncDefaultAccountSelection() {
    final active = _activeAccounts;
    if (active.isEmpty) {
      _selectedAccountId = null;
      return;
    }

    final currentStillValid =
        _selectedAccountId != null && active.any((a) => a.id == _selectedAccountId);
    final leadDraft = widget.drafts.firstOrNull;
    if (leadDraft != null) {
      final sourceLower = leadDraft.sourceBank.toLowerCase();
      for (final account in active) {
        if (account.name.toLowerCase().contains(sourceLower)) {
          _selectedAccountId = account.id;
          return;
        }
      }
    }

    if (!currentStillValid) {
      _selectedAccountId = active.first.id;
    }
  }

  String? _resolveCategoryName(String? categoryId) {
    if (categoryId == null) {
      return null;
    }
    for (final category in widget.categories) {
      if (category.id == categoryId && !category.isDeleted) {
        return category.name;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.drafts.isEmpty) {
      return const SizedBox.shrink();
    }

    final leadDraft = widget.drafts.first;
    final activeAccounts = _activeAccounts;
    final selectedId = _selectedAccountId ?? activeAccounts.firstOrNull?.id;
    final categoryName = _resolveCategoryName(leadDraft.suggestedCategoryId);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor =
        isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface;
    final secondaryTextColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final isIncome = leadDraft.transactionType == ParsedBankTxType.income;

    return ClayCard(
      key: const ValueKey<String>('draft_notification_banner_card'),
      borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
      padding: const EdgeInsets.all(16.0),
      color: isDark
          ? ClayColors.surfaceContainerDark
          : ClayColors.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _BannerHeaderRow(
            pendingCount: widget.drafts.length,
            sourceBank: leadDraft.sourceBank,
            isIncome: isIncome,
            isDark: isDark,
          ),
          const SizedBox(height: 12.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      leadDraft.merchant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.headlineSm(color: primaryTextColor),
                    ),
                    if (categoryName != null) ...<Widget>[
                      const SizedBox(height: 4.0),
                      Text(
                        'Kategori saran: $categoryName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            ClayTypography.bodySm(color: secondaryTextColor),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Text(
                CurrencyFormatter.formatMinorUnit(leadDraft.amountMinorUnits),
                style: ClayTypography.headlineSm(
                  color: isIncome
                      ? (isDark
                          ? ClayColors.tertiaryAccent
                          : ClayColors.tertiary)
                      : (isDark
                          ? ClayColors.primaryHighlight
                          : ClayColors.primary),
                ),
              ),
            ],
          ),
          if (activeAccounts.length > 1) ...<Widget>[
            const SizedBox(height: 12.0),
            _AccountSelectorStrip(
              accounts: activeAccounts,
              selectedAccountId: selectedId,
              isDark: isDark,
              onSelect: (accountId) {
                setState(() {
                  _selectedAccountId = accountId;
                });
              },
            ),
          ],
          const SizedBox(height: 14.0),
          _BannerActionRow(
            canApprove: selectedId != null && !widget.isSubmitting,
            isSubmitting: widget.isSubmitting,
            isDark: isDark,
            onApprove: selectedId == null
                ? null
                : () => widget.onApprove(
                      leadDraft.id,
                      selectedId,
                      leadDraft.suggestedCategoryId,
                    ),
            onDismiss: widget.isSubmitting
                ? null
                : () => widget.onDismiss(leadDraft.id),
          ),
        ],
      ),
    );
  }
}

class _BannerHeaderRow extends StatelessWidget {
  const _BannerHeaderRow({
    required this.pendingCount,
    required this.sourceBank,
    required this.isIncome,
    required this.isDark,
  });

  final int pendingCount;
  final String sourceBank;
  final bool isIncome;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final badgeBg = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.secondaryFixed;
    final badgeFg = isDark ? ClayColors.secondaryFixed : ClayColors.secondary;

    final typeBg = isIncome
        ? (isDark ? ClayColors.surfaceContainerDarkHigh : ClayColors.tertiaryFixed)
        : (isDark
            ? ClayColors.surfaceContainerDarkHigh
            : ClayColors.primaryContainer);
    final typeFg = isIncome
        ? (isDark ? ClayColors.tertiaryAccent : ClayColors.tertiary)
        : (isDark ? ClayColors.primaryHighlight : ClayColors.primaryDeep);

    return Row(
      children: <Widget>[
        Container(
          key: const ValueKey<String>('draft_pending_count_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(AppConstants.clayPillRadius),
          ),
          child: Text(
            '$pendingCount Draf QRIS',
            style: ClayTypography.labelSm(color: badgeFg),
          ),
        ),
        const SizedBox(width: 8.0),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: isDark
                ? ClayColors.surfaceContainerDarkHigh
                : ClayColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppConstants.clayPillRadius),
          ),
          child: Text(
            sourceBank,
            style: ClayTypography.labelSm(
              color: isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface,
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: typeBg,
            borderRadius: BorderRadius.circular(AppConstants.clayPillRadius),
          ),
          child: Text(
            isIncome ? 'Masuk' : 'Keluar',
            style: ClayTypography.labelSm(color: typeFg),
          ),
        ),
      ],
    );
  }
}

class _AccountSelectorStrip extends StatelessWidget {
  const _AccountSelectorStrip({
    required this.accounts,
    required this.selectedAccountId,
    required this.isDark,
    required this.onSelect,
  });

  final List<AccountEntity> accounts;
  final String? selectedAccountId;
  final bool isDark;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.0,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: accounts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8.0),
        itemBuilder: (BuildContext context, int index) {
          final account = accounts[index];
          final isSelected = account.id == selectedAccountId;
          final chipColor = isSelected
              ? (isDark
                  ? ClayColors.tertiaryContainer
                  : ClayColors.tertiaryChip)
              : (isDark
                  ? ClayColors.surfaceContainerDarkHigh
                  : ClayColors.surfaceContainerLowest);
          final labelColor = isSelected
              ? (isDark ? ClayColors.onTertiary : ClayColors.onTertiaryFixed)
              : (isDark
                  ? ClayColors.onSurfaceVariantDark
                  : ClayColors.onSurfaceVariant);

          return GestureDetector(
            key: ValueKey<String>('draft_account_chip_${account.id}'),
            onTap: () => onSelect(account.id),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: chipColor,
                borderRadius:
                    BorderRadius.circular(AppConstants.clayPillRadius),
                boxShadow: isSelected
                    ? ClayShadows.pressed(isDark: isDark, scale: 0.7)
                    : ClayShadows.elevated(isDark: isDark, scale: 0.6),
              ),
              child: Text(
                account.name,
                style: ClayTypography.labelMd(color: labelColor),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BannerActionRow extends StatelessWidget {
  const _BannerActionRow({
    required this.canApprove,
    required this.isSubmitting,
    required this.isDark,
    required this.onApprove,
    required this.onDismiss,
  });

  final bool canApprove;
  final bool isSubmitting;
  final bool isDark;
  final VoidCallback? onApprove;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: ClayButton(
            key: const ValueKey<String>('draft_dismiss_button'),
            onTap: onDismiss,
            borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            color: isDark
                ? ClayColors.surfaceContainerDarkHigh
                : ClayColors.surfaceContainerLowest,
            child: Center(
              child: Text(
                'Abaikan',
                style: ClayTypography.labelLg(
                  color: isDark
                      ? ClayColors.onSurfaceVariantDark
                      : ClayColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          flex: 2,
          child: ClayButton(
            key: const ValueKey<String>('draft_approve_button'),
            onTap: canApprove ? onApprove : null,
            isPrimaryCta: true,
            borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            color: canApprove
                ? (isDark
                    ? ClayColors.tertiaryContainer
                    : ClayColors.tertiaryAccent)
                : ClayColors.surfaceContainerHigh,
            child: Center(
              child: Text(
                isSubmitting ? 'Menyimpan...' : 'Simpan Mutasi',
                style: ClayTypography.labelLg(
                  color: canApprove
                      ? ClayColors.onTertiary
                      : ClayColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
