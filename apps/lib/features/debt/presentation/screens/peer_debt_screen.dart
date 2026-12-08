import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/core/widgets/clay_toggle_switch.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/revert_settlement_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/debt/domain/usecases/watch_active_debts_usecase.dart';
import 'package:savoryx/features/debt/presentation/widgets/clay_debt_card.dart';
import 'package:savoryx/features/debt/presentation/widgets/settle_debt_modal.dart';

/// Screen for monitoring peer receivables (`LENT`) and payables (`BORROWED`)
/// with Claymorphism summary header, segmented tabs, settled filter toggle,
/// and nearest-due-date ordering.
class PeerDebtScreen extends StatefulWidget {
  const PeerDebtScreen({
    super.key,
    this.watchActiveDebtsUseCase,
    this.watchAccountsUseCase,
    this.settleDebtUseCase,
    this.revertSettlementUseCase,
    this.isPrivacyMasked = false,
    this.referenceDate,
    this.onSettleDebt,
  });

  final WatchActiveDebtsUseCase? watchActiveDebtsUseCase;
  final WatchAccountsUseCase? watchAccountsUseCase;
  final SettleDebtUseCase? settleDebtUseCase;
  final RevertSettlementUseCase? revertSettlementUseCase;
  final bool isPrivacyMasked;
  final DateTime? referenceDate;
  final void Function(DebtEntity debt)? onSettleDebt;

  /// Deterministic sorting rule:
  /// 1. Unsettled records first (`isSettled == false`).
  /// 2. Nearest `dueDate` first (`dueDate == null` pushed after dated entries).
  /// 3. Most recent `createdAt` first as tiebreaker.
  static List<DebtEntity> sortDebts(List<DebtEntity> items) {
    final sorted = List<DebtEntity>.from(items);
    sorted.sort((a, b) {
      if (a.isSettled != b.isSettled) {
        return a.isSettled ? 1 : -1;
      }
      final dueA = a.dueDate;
      final dueB = b.dueDate;
      if (dueA != null && dueB != null) {
        final cmp = dueA.compareTo(dueB);
        if (cmp != 0) return cmp;
      } else if (dueA != null) {
        return -1;
      } else if (dueB != null) {
        return 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  @override
  State<PeerDebtScreen> createState() => _PeerDebtScreenState();
}

class _PeerDebtScreenState extends State<PeerDebtScreen> {
  DebtType _selectedTab = DebtType.lent;
  bool _showSettled = false;
  Stream<List<DebtEntity>>? _debtsStream;

  @override
  void initState() {
    super.initState();
    final watchDebts = widget.watchActiveDebtsUseCase ??
        (getIt.isRegistered<WatchActiveDebtsUseCase>()
            ? getIt<WatchActiveDebtsUseCase>()
            : null);
    _debtsStream = watchDebts?.call(includeSettled: true);
  }

  Future<void> _handleSettle(DebtEntity debt) async {
    final callback = widget.onSettleDebt;
    if (callback != null) {
      callback(debt);
      return;
    }

    final DebtSettlementReceipt? receipt = await SettleDebtModal.show(
      context,
      debt: debt,
      watchAccountsUseCase: widget.watchAccountsUseCase,
      settleDebtUseCase: widget.settleDebtUseCase,
    );
    if (receipt == null || !mounted) return;

    final revertUseCase = widget.revertSettlementUseCase ??
        (getIt.isRegistered<RevertSettlementUseCase>()
            ? getIt<RevertSettlementUseCase>()
            : null);

    final int settledInt = receipt.settledAmount.isValidInt
        ? receipt.settledAmount.toInt()
        : receipt.settledAmount.abs().toInt();
    final String formatted = CurrencyFormatter.formatMinorUnit(settledInt);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${debt.isLent ? 'Pelunasan' : 'Pembayaran'} $formatted (${debt.personName}) dicatat.',
        ),
        duration: const Duration(seconds: 4),
        action: revertUseCase == null
            ? null
            : SnackBarAction(
                label: 'Undo',
                onPressed: () async {
                  await revertUseCase(receipt);
                },
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color canvasBg =
        isDark ? ClayColors.surfaceDark : ClayColors.surfaceLight;

    return Scaffold(
      backgroundColor: canvasBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Peer Debt & Talangan',
          style: ClayTypography.headlineSm(color: onSurface),
        ),
        iconTheme: IconThemeData(color: onSurface),
      ),
      body: SafeArea(
        child: StreamBuilder<List<DebtEntity>>(
          stream: _debtsStream,
          initialData: const <DebtEntity>[],
          builder: (context, snapshot) {
            final allDebts =
                (snapshot.data ?? const <DebtEntity>[]).where((d) => !d.isDeleted).toList();

            final BigInt totalActiveLent = allDebts
                .where((d) => !d.isSettled && d.type == DebtType.lent)
                .fold<BigInt>(BigInt.zero, (acc, d) => acc + d.remainingAmount);

            final BigInt totalActiveBorrowed = allDebts
                .where((d) => !d.isSettled && d.type == DebtType.borrowed)
                .fold<BigInt>(BigInt.zero, (acc, d) => acc + d.remainingAmount);

            final filtered = allDebts.where((d) {
              if (d.type != _selectedTab) return false;
              if (!_showSettled && d.isSettled) return false;
              return true;
            }).toList();

            final ordered = PeerDebtScreen.sortDebts(filtered);

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DebtSummaryHeader(
                    totalLent: totalActiveLent,
                    totalBorrowed: totalActiveBorrowed,
                    isPrivacyMasked: widget.isPrivacyMasked,
                    isDark: isDark,
                    onSurface: onSurface,
                    mutedText: mutedText,
                  ),
                  const SizedBox(height: 16.0),
                  _DebtSegmentedTabs(
                    selectedTab: _selectedTab,
                    isDark: isDark,
                    onSelect: (tab) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedTab = tab);
                    },
                  ),
                  const SizedBox(height: 12.0),
                  _SettledFilterBar(
                    showSettled: _showSettled,
                    onSurface: onSurface,
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      setState(() => _showSettled = value);
                    },
                  ),
                  const SizedBox(height: 14.0),
                  if (ordered.isEmpty)
                    _EmptyDebtState(
                      selectedTab: _selectedTab,
                      showSettled: _showSettled,
                      onSurface: onSurface,
                      mutedText: mutedText,
                    )
                  else
                    ...ordered.map(
                      (debt) => Padding(
                        padding: const EdgeInsets.only(bottom: 14.0),
                        child: ClayDebtCard(
                          key: Key('clay_debt_card_${debt.id}'),
                          debt: debt,
                          isPrivacyMasked: widget.isPrivacyMasked,
                          referenceDate: widget.referenceDate,
                          onSettle: debt.isSettled ? null : () => _handleSettle(debt),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DebtSummaryHeader extends StatelessWidget {
  const _DebtSummaryHeader({
    required this.totalLent,
    required this.totalBorrowed,
    required this.isPrivacyMasked,
    required this.isDark,
    required this.onSurface,
    required this.mutedText,
  });

  final BigInt totalLent;
  final BigInt totalBorrowed;
  final bool isPrivacyMasked;
  final bool isDark;
  final Color onSurface;
  final Color mutedText;

  static int _safeMinor(BigInt value) =>
      value.isValidInt ? value.toInt() : value.abs().toInt();

  @override
  Widget build(BuildContext context) {
    final String lentText = CurrencyFormatter.formatMasked(
      _safeMinor(totalLent),
      isMasked: isPrivacyMasked,
    );
    final String borrowedText = CurrencyFormatter.formatMasked(
      _safeMinor(totalBorrowed),
      isMasked: isPrivacyMasked,
    );

    return Row(
      children: [
        Expanded(
          child: ClayCard(
            key: const Key('summary_total_lent'),
            borderRadius: BorderRadius.circular(22.0),
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PIUTANG AKTIF',
                  style: ClayTypography.labelSm(
                    color: isDark
                        ? ClayColors.tertiaryGlint
                        : ClayColors.tertiary,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  lentText,
                  style: ClayTypography.headlineSm(color: onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: ClayCard(
            key: const Key('summary_total_borrowed'),
            borderRadius: BorderRadius.circular(22.0),
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HUTANG AKTIF',
                  style: ClayTypography.labelSm(
                    color: isDark ? ClayColors.primaryFixed : ClayColors.primary,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  borrowedText,
                  style: ClayTypography.headlineSm(color: onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DebtSegmentedTabs extends StatelessWidget {
  const _DebtSegmentedTabs({
    required this.selectedTab,
    required this.isDark,
    required this.onSelect,
  });

  final DebtType selectedTab;
  final bool isDark;
  final ValueChanged<DebtType> onSelect;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = isDark
        ? ClayColors.surfaceContainerDarkLowest
        : ClayColors.surfaceContainerHigh.withOpacity(0.55);

    return Container(
      padding: const EdgeInsets.all(5.0),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTabButton(
              tabKey: const Key('debt_tab_lent'),
              label: 'Piutang Saya (Lent)',
              selected: selectedTab == DebtType.lent,
              activeColor: ClayColors.tertiaryAccent,
              isDark: isDark,
              onTap: () => onSelect(DebtType.lent),
            ),
          ),
          const SizedBox(width: 6.0),
          Expanded(
            child: _SegmentTabButton(
              tabKey: const Key('debt_tab_borrowed'),
              label: 'Hutang Saya (Borrowed)',
              selected: selectedTab == DebtType.borrowed,
              activeColor: ClayColors.primary,
              isDark: isDark,
              onTap: () => onSelect(DebtType.borrowed),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTabButton extends StatelessWidget {
  const _SegmentTabButton({
    required this.tabKey,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.isDark,
    required this.onTap,
  });

  final Key tabKey;
  final String label;
  final bool selected;
  final Color activeColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color inactiveText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return GestureDetector(
      key: tabKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 11.0),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: selected ? ClayShadows.elevated(isDark: isDark, scale: 0.45) : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ClayTypography.labelSm(
            color: selected ? ClayColors.onPrimary : inactiveText,
          ),
        ),
      ),
    );
  }
}

class _SettledFilterBar extends StatelessWidget {
  const _SettledFilterBar({
    required this.showSettled,
    required this.onSurface,
    required this.onChanged,
  });

  final bool showSettled;
  final Color onSurface;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tampilkan Lunas',
          style: ClayTypography.bodyMd(color: onSurface)
              .copyWith(fontWeight: FontWeight.w600),
        ),
        ClayToggleSwitch(
          key: const Key('debt_show_settled_toggle'),
          value: showSettled,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _EmptyDebtState extends StatelessWidget {
  const _EmptyDebtState({
    required this.selectedTab,
    required this.showSettled,
    required this.onSurface,
    required this.mutedText,
  });

  final DebtType selectedTab;
  final bool showSettled;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final String title = selectedTab == DebtType.lent
        ? 'Belum ada piutang'
        : 'Tidak ada hutang aktif';
    final String subtitle = showSettled
        ? 'Catatan talangan atau pinjaman akan muncul di sini.'
        : 'Aktifkan "Tampilkan Lunas" untuk melihat riwayat yang sudah selesai.';

    return ClayCard(
      key: const Key('peer_debt_empty_state'),
      borderRadius: BorderRadius.circular(24.0),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Icon(
            Icons.handshake_outlined,
            size: 36.0,
            color: mutedText,
          ),
          const SizedBox(height: 10.0),
          Text(
            title,
            style: ClayTypography.headlineSm(color: onSurface),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6.0),
          Text(
            subtitle,
            style: ClayTypography.bodySm(color: mutedText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
