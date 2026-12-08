import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/utils/math_evaluator.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/account/domain/usecases/watch_accounts_usecase.dart';
import 'package:savoryx/features/debt/domain/entities/debt_entity.dart';
import 'package:savoryx/features/debt/domain/repositories/debt_repository.dart';
import 'package:savoryx/features/debt/domain/usecases/settle_debt_usecase.dart';
import 'package:savoryx/features/transaction/presentation/widgets/clay_keypad.dart';

/// Claymorphism bottom sheet for one-tap full or partial settlement of a
/// peer debt (`LENT` or `BORROWED`), returning a [DebtSettlementReceipt] on success
/// so callers can support one-tap Undo.
class SettleDebtModal extends StatefulWidget {
  const SettleDebtModal({
    super.key,
    required this.debt,
    this.watchAccountsUseCase,
    this.settleDebtUseCase,
  });

  final DebtEntity debt;
  final WatchAccountsUseCase? watchAccountsUseCase;
  final SettleDebtUseCase? settleDebtUseCase;

  static Future<DebtSettlementReceipt?> show(
    BuildContext context, {
    required DebtEntity debt,
    WatchAccountsUseCase? watchAccountsUseCase,
    SettleDebtUseCase? settleDebtUseCase,
  }) {
    return showModalBottomSheet<DebtSettlementReceipt>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettleDebtModal(
        debt: debt,
        watchAccountsUseCase: watchAccountsUseCase,
        settleDebtUseCase: settleDebtUseCase,
      ),
    );
  }

  @override
  State<SettleDebtModal> createState() => _SettleDebtModalState();
}

class _SettleDebtModalState extends State<SettleDebtModal> {
  Stream<List<AccountEntity>>? _accountsStream;
  String? _selectedAccountId;
  bool _isPartialMode = false;
  late String _partialRaw;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _partialRaw = widget.debt.remainingAmount.toString();
    _selectedAccountId = widget.debt.accountId;

    final watchAccounts = widget.watchAccountsUseCase ??
        (getIt.isRegistered<WatchAccountsUseCase>()
            ? getIt<WatchAccountsUseCase>()
            : null);
    _accountsStream = watchAccounts?.call();
  }

  BigInt _parsePartialAmount() {
    final trimmed = _partialRaw.trim();
    if (trimmed.isEmpty) return BigInt.zero;
    if (MathEvaluator.hasOperator(trimmed)) {
      return MathEvaluator.evaluate(trimmed) ?? BigInt.zero;
    }
    return BigInt.tryParse(trimmed) ?? BigInt.zero;
  }

  void _onDigitPressed(String digit) {
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      if (_partialRaw == '0') {
        _partialRaw = digit == '000' ? '0' : digit;
      } else if (_partialRaw.length < 20) {
        _partialRaw += digit;
      }
    });
  }

  void _onOperatorPressed(String op) {
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      final trimmed = _partialRaw.trim();
      if (trimmed.isEmpty) return;
      if (trimmed.endsWith('+') ||
          trimmed.endsWith('-') ||
          trimmed.endsWith('×') ||
          trimmed.endsWith('÷')) {
        _partialRaw = '${trimmed.substring(0, trimmed.length - 1)}$op';
      } else {
        _partialRaw += op;
      }
    });
  }

  void _onClear() {
    HapticFeedback.lightImpact();
    setState(() {
      _errorText = null;
      _partialRaw = '0';
    });
  }

  void _onBackspace() {
    HapticFeedback.selectionClick();
    setState(() {
      _errorText = null;
      if (_partialRaw.length <= 1) {
        _partialRaw = '0';
      } else {
        _partialRaw = _partialRaw.substring(0, _partialRaw.length - 1);
      }
    });
  }

  Future<void> _onConfirm(AccountEntity? targetAccount) async {
    if (_isSubmitting) return;
    if (targetAccount == null) {
      setState(() => _errorText = 'Pilih akun tujuan/sumber dana.');
      return;
    }

    final BigInt amount = _isPartialMode
        ? _parsePartialAmount()
        : widget.debt.remainingAmount;

    if (amount <= BigInt.zero) {
      setState(
        () => _errorText = 'Nominal pelunasan harus lebih besar dari 0.',
      );
      return;
    }
    if (amount > widget.debt.remainingAmount) {
      setState(
        () => _errorText = 'Nominal melebihi sisa tagihan.',
      );
      return;
    }
    if (!widget.debt.isLent && BigInt.from(targetAccount.balance) < amount) {
      setState(
        () => _errorText =
            'Saldo akun tidak mencukupi untuk pembayaran hutang ini.',
      );
      return;
    }

    final settleUseCase = widget.settleDebtUseCase ??
        (getIt.isRegistered<SettleDebtUseCase>()
            ? getIt<SettleDebtUseCase>()
            : null);

    if (settleUseCase == null) {
      setState(
        () => _errorText = 'Layanan pelunasan belum tersedia.',
      );
      return;
    }

    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    try {
      final receipt = await settleUseCase(
        debtId: widget.debt.id,
        accountId: targetAccount.id,
        amount: amount,
      );
      if (mounted) {
        Navigator.of(context).pop(receipt);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorText = e.toString();
        });
      }
    }
  }

  static int _safeMinor(BigInt value) =>
      value.isValidInt ? value.toInt() : value.abs().toInt();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final Color accentColor =
        widget.debt.isLent ? ClayColors.tertiaryAccent : ClayColors.primary;

    final BigInt effectiveAmount = _isPartialMode
        ? _parsePartialAmount()
        : widget.debt.remainingAmount;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? ClayColors.surfaceDark : ClayColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32.0)),
        boxShadow: ClayShadows.elevated(isDark: isDark, scale: 1.2),
      ),
      padding: EdgeInsets.only(
        top: 14.0,
        left: 20.0,
        right: 20.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18.0,
      ),
      child: SafeArea(
        top: false,
        child: StreamBuilder<List<AccountEntity>>(
          stream: _accountsStream,
          initialData: const <AccountEntity>[],
          builder: (context, snapshot) {
            final activeAccounts = (snapshot.data ?? const <AccountEntity>[])
                .where((a) => !a.isDeleted)
                .toList();

            AccountEntity? selectedAccount;
            if (activeAccounts.isNotEmpty) {
              selectedAccount = activeAccounts
                      .where((a) => a.id == _selectedAccountId)
                      .firstOrNull ??
                  activeAccounts.first;
            }

            final bool insufficientBorrowedBalance = !widget.debt.isLent &&
                selectedAccount != null &&
                effectiveAmount > BigInt.zero &&
                BigInt.from(selectedAccount.balance) < effectiveAmount;

            final bool exceedsRemaining =
                effectiveAmount > widget.debt.remainingAmount;

            final String? liveWarning = _errorText ??
                (exceedsRemaining
                    ? 'Nominal melebihi sisa tagihan.'
                    : insufficientBorrowedBalance
                        ? 'Saldo akun tidak mencukupi untuk pembayaran hutang ini.'
                        : null);

            final String formattedEffective = CurrencyFormatter.formatMinorUnit(
              _safeMinor(effectiveAmount),
            );

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44.0,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: isDark
                            ? ClayColors.surfaceContainerDarkHigh
                            : ClayColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  _SettleHeader(
                    debt: widget.debt,
                    accentColor: accentColor,
                    onSurface: onSurface,
                    mutedText: mutedText,
                  ),
                  const SizedBox(height: 16.0),
                  _SettleModeToggleRow(
                    isPartialMode: _isPartialMode,
                    accentColor: accentColor,
                    isDark: isDark,
                    onSelectFull: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _isPartialMode = false;
                        _partialRaw = widget.debt.remainingAmount.toString();
                        _errorText = null;
                      });
                    },
                    onSelectPartial: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _isPartialMode = true;
                        _errorText = null;
                      });
                    },
                  ),
                  const SizedBox(height: 14.0),
                  Text(
                    widget.debt.isLent
                        ? 'Terima Dana ke Akun'
                        : 'Bayar Menggunakan Akun',
                    style: ClayTypography.labelMd(color: mutedText),
                  ),
                  const SizedBox(height: 8.0),
                  _SettleAccountSelector(
                    accounts: activeAccounts,
                    selectedAccountId: selectedAccount?.id,
                    accentColor: accentColor,
                    isDark: isDark,
                    onSurface: onSurface,
                    mutedText: mutedText,
                    onSelect: (acc) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedAccountId = acc.id;
                        _errorText = null;
                      });
                    },
                  ),
                  if (_isPartialMode) ...[
                    const SizedBox(height: 14.0),
                    _PartialAmountSection(
                      partialRaw: _partialRaw,
                      parsedAmount: effectiveAmount,
                      isDark: isDark,
                      onSurface: onSurface,
                      mutedText: mutedText,
                      onDigitPressed: _onDigitPressed,
                      onOperatorPressed: _onOperatorPressed,
                      onClear: _onClear,
                      onBackspace: _onBackspace,
                    ),
                  ],
                  if (liveWarning != null) ...[
                    const SizedBox(height: 12.0),
                    Container(
                      key: Key(
                        insufficientBorrowedBalance
                            ? 'settle_insufficient_balance_warning'
                            : 'settle_validation_warning',
                      ),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 10.0,
                      ),
                      decoration: BoxDecoration(
                        color: ClayColors.errorContainer,
                        borderRadius: BorderRadius.circular(14.0),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18.0,
                            color: ClayColors.error,
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              liveWarning,
                              style: ClayTypography.bodySm(
                                color: ClayColors.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18.0),
                  ClayButton(
                    key: const Key('settle_confirm_button'),
                    width: double.infinity,
                    height: 52.0,
                    color: (insufficientBorrowedBalance ||
                            exceedsRemaining ||
                            effectiveAmount <= BigInt.zero ||
                            selectedAccount == null)
                        ? ClayColors.surfaceContainerHigh
                        : accentColor,
                    borderRadius: BorderRadius.circular(26.0),
                    semanticLabel: 'Konfirmasi Pelunasan',
                    onTap: (insufficientBorrowedBalance ||
                            exceedsRemaining ||
                            effectiveAmount <= BigInt.zero ||
                            selectedAccount == null ||
                            _isSubmitting)
                        ? null
                        : () => _onConfirm(selectedAccount),
                    child: Center(
                      child: Text(
                        _isSubmitting
                            ? 'Memproses...'
                            : 'Konfirmasi Pelunasan ($formattedEffective)',
                        style: ClayTypography.headlineSm(
                          color: (insufficientBorrowedBalance ||
                                  exceedsRemaining ||
                                  effectiveAmount <= BigInt.zero ||
                                  selectedAccount == null)
                              ? mutedText
                              : ClayColors.onPrimary,
                        ),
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

class _SettleHeader extends StatelessWidget {
  const _SettleHeader({
    required this.debt,
    required this.accentColor,
    required this.onSurface,
    required this.mutedText,
  });

  final DebtEntity debt;
  final Color accentColor;
  final Color onSurface;
  final Color mutedText;

  @override
  Widget build(BuildContext context) {
    final int remainingInt = debt.remainingAmount.isValidInt
        ? debt.remainingAmount.toInt()
        : debt.remainingAmount.abs().toInt();
    final String remainingFormatted =
        CurrencyFormatter.formatMinorUnit(remainingInt);

    return Row(
      children: [
        Container(
          width: 44.0,
          height: 44.0,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.18),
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
                debt.isLent
                    ? 'Terima Pelunasan • ${debt.personName}'
                    : 'Bayar Hutang • ${debt.personName}',
                style: ClayTypography.headlineSm(color: onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                'Sisa tagihan: $remainingFormatted',
                style: ClayTypography.bodyMd(color: mutedText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettleModeToggleRow extends StatelessWidget {
  const _SettleModeToggleRow({
    required this.isPartialMode,
    required this.accentColor,
    required this.isDark,
    required this.onSelectFull,
    required this.onSelectPartial,
  });

  final bool isPartialMode;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onSelectFull;
  final VoidCallback onSelectPartial;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModeChoiceChip(
            chipKey: const Key('settle_mode_full_chip'),
            label: 'Lunas Penuh',
            selected: !isPartialMode,
            accentColor: accentColor,
            isDark: isDark,
            onTap: onSelectFull,
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: _ModeChoiceChip(
            chipKey: const Key('settle_mode_partial_chip'),
            label: 'Bayar Sebagian',
            selected: isPartialMode,
            accentColor: accentColor,
            isDark: isDark,
            onTap: onSelectPartial,
          ),
        ),
      ],
    );
  }
}

class _ModeChoiceChip extends StatelessWidget {
  const _ModeChoiceChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? accentColor
        : (isDark
            ? ClayColors.surfaceContainerDark
            : ClayColors.surfaceContainerLowest);
    final fg = selected
        ? ClayColors.onPrimary
        : (isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface);

    return GestureDetector(
      key: chipKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11.0, horizontal: 12.0),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18.0),
          boxShadow: ClayShadows.elevated(isDark: isDark, scale: 0.45),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: ClayTypography.labelMd(color: fg),
        ),
      ),
    );
  }
}

class _SettleAccountSelector extends StatelessWidget {
  const _SettleAccountSelector({
    required this.accounts,
    required this.selectedAccountId,
    required this.accentColor,
    required this.isDark,
    required this.onSurface,
    required this.mutedText,
    required this.onSelect,
  });

  final List<AccountEntity> accounts;
  final String? selectedAccountId;
  final Color accentColor;
  final bool isDark;
  final Color onSurface;
  final Color mutedText;
  final ValueChanged<AccountEntity> onSelect;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isDark
              ? ClayColors.surfaceContainerDark
              : ClayColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Text(
          'Tidak ada akun aktif tersedia.',
          style: ClayTypography.bodySm(color: mutedText),
        ),
      );
    }

    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: accounts.map((acc) {
        final bool selected = acc.id == selectedAccountId;
        final String balanceCompact = CurrencyFormatter.formatCompactRupiah(
          acc.balance,
          prefix: 'Rp ',
        );
        return GestureDetector(
          key: Key('settle_account_chip_${acc.id}'),
          onTap: () => onSelect(acc),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 9.0,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? accentColor.withOpacity(isDark ? 0.28 : 0.16)
                  : (isDark
                      ? ClayColors.surfaceContainerDark
                      : ClayColors.surfaceContainerLowest),
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: selected ? accentColor : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: ClayShadows.elevated(isDark: isDark, scale: 0.35),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  acc.name,
                  style: ClayTypography.labelSm(color: onSurface),
                ),
                Text(
                  balanceCompact,
                  style: ClayTypography.bodySm(color: mutedText),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PartialAmountSection extends StatelessWidget {
  const _PartialAmountSection({
    required this.partialRaw,
    required this.parsedAmount,
    required this.isDark,
    required this.onSurface,
    required this.mutedText,
    required this.onDigitPressed,
    required this.onOperatorPressed,
    required this.onClear,
    required this.onBackspace,
  });

  final String partialRaw;
  final BigInt parsedAmount;
  final bool isDark;
  final Color onSurface;
  final Color mutedText;
  final ValueChanged<String> onDigitPressed;
  final ValueChanged<String> onOperatorPressed;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final int safeInt = parsedAmount.isValidInt
        ? parsedAmount.toInt()
        : parsedAmount.abs().toInt();
    final String formatted = CurrencyFormatter.formatMinorUnit(safeInt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          decoration: BoxDecoration(
            color: isDark
                ? ClayColors.surfaceContainerDarkLowest
                : ClayColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: ClayShadows.pressed(isDark: isDark, scale: 0.6),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nominal Sebagian',
                    style: ClayTypography.labelSm(color: mutedText),
                  ),
                  Text(
                    formatted,
                    key: const Key('settle_partial_display'),
                    style: ClayTypography.headlineMd(color: onSurface),
                  ),
                ],
              ),
              if (MathEvaluator.hasOperator(partialRaw))
                Text(
                  partialRaw,
                  style: ClayTypography.bodySm(color: mutedText),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12.0),
        ClayKeypad(
          onDigitPressed: onDigitPressed,
          onOperatorPressed: onOperatorPressed,
          onClear: onClear,
          onBackspace: onBackspace,
          showAccelerators: false,
        ),
      ],
    );
  }
}
