import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/currency_formatter.dart';
import 'package:savoryx/core/utils/math_evaluator.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/transaction/presentation/widgets/clay_keypad.dart';

enum VaultTransferMode { allocate, withdraw }

/// Tactile bottom-sheet modal for allocating Safe-to-Spend funds to a vault
/// or withdrawing funds from a vault back to the free account balance.
class VaultAllocationModal extends StatefulWidget {
  const VaultAllocationModal({
    super.key,
    required this.vaultName,
    required this.mode,
    required this.availableLimit,
    this.currency = 'IDR',
    required this.onConfirm,
  });

  final String vaultName;
  final VaultTransferMode mode;
  final BigInt availableLimit;
  final String currency;
  final ValueChanged<BigInt> onConfirm;

  static Future<void> show(
    BuildContext context, {
    required String vaultName,
    required VaultTransferMode mode,
    required BigInt availableLimit,
    String currency = 'IDR',
    required ValueChanged<BigInt> onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => VaultAllocationModal(
        vaultName: vaultName,
        mode: mode,
        availableLimit: availableLimit,
        currency: currency,
        onConfirm: (amount) {
          Navigator.of(sheetCtx).pop();
          onConfirm(amount);
        },
      ),
    );
  }

  @override
  State<VaultAllocationModal> createState() => _VaultAllocationModalState();
}

class _VaultAllocationModalState extends State<VaultAllocationModal> {
  String _expression = '';

  BigInt get _evaluatedAmount {
    if (_expression.trim().isEmpty) {
      return BigInt.zero;
    }
    return MathEvaluator.evaluate(_expression) ?? BigInt.zero;
  }

  bool get _exceedsLimit => _evaluatedAmount > widget.availableLimit;

  bool get _canSubmit =>
      _evaluatedAmount > BigInt.zero && !_exceedsLimit;

  void _onDigitPressed(String digit) {
    if (_expression.length >= 24) return;
    setState(() {
      if (_expression == '0' && digit != '000') {
        _expression = digit;
      } else if (_expression.isEmpty && digit == '000') {
        _expression = '0';
      } else {
        _expression += digit;
      }
    });
  }

  void _onOperatorPressed(String operatorChar) {
    if (_expression.isEmpty) return;
    setState(() {
      _expression += operatorChar;
    });
  }

  void _onAcceleratorPressed(int denom) {
    final current = _evaluatedAmount;
    final next = current + BigInt.from(denom);
    setState(() {
      _expression = next.toString();
    });
  }

  void _onFillMax() {
    HapticFeedback.selectionClick();
    setState(() {
      _expression = widget.availableLimit > BigInt.zero
          ? widget.availableLimit.toString()
          : '0';
    });
  }

  void _onClear() {
    setState(() {
      _expression = '';
    });
  }

  void _onBackspace() {
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
    });
  }

  void _submit() {
    if (!_canSubmit) return;
    HapticFeedback.mediumImpact();
    widget.onConfirm(_evaluatedAmount);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color sheetBg = isDark
        ? ClayColors.surfaceDark
        : ClayColors.surfaceContainerLow;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    final bool isAllocate = widget.mode == VaultTransferMode.allocate;
    final String titleText =
        isAllocate ? 'Alokasikan ke ${widget.vaultName}' : 'Tarik dari ${widget.vaultName}';
    final String limitLabel = isAllocate
        ? 'Safe-to-Spend tersedia'
        : 'Saldo vault tersedia';
    final String formattedAmount = CurrencyFormatter.formatMinorUnit(
      _evaluatedAmount.toInt(),
      currency: widget.currency,
    );
    final String formattedLimit = CurrencyFormatter.formatMinorUnit(
      widget.availableLimit.toInt(),
      currency: widget.currency,
    );

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28.0)),
        ),
        padding: const EdgeInsets.fromLTRB(18.0, 12.0, 18.0, 18.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44.0,
                  height: 5.0,
                  decoration: BoxDecoration(
                    color: mutedText.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(3.0),
                  ),
                ),
              ),
              const SizedBox(height: 14.0),
              Text(
                titleText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayTypography.headlineSm(color: onSurface),
              ),
              const SizedBox(height: 6.0),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$limitLabel: $formattedLimit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayTypography.bodySm(color: mutedText),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  ClayButton(
                    onTap: _onFillMax,
                    color: ClayColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12.0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 5.0,
                    ),
                    semanticLabel: 'Isi Maksimal',
                    child: Text(
                      'Max',
                      style: ClayTypography.labelSm(
                        color: ClayColors.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              ClayCard(
                borderRadius: BorderRadius.circular(20.0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 14.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (MathEvaluator.hasOperator(_expression))
                      Text(
                        _expression,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ClayTypography.bodySm(color: mutedText),
                      ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 80),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Text(
                        formattedAmount,
                        key: ValueKey<String>(formattedAmount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ClayTypography.headlineLg(
                          color: _exceedsLimit ? ClayColors.error : onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 80),
                child: _exceedsLimit
                    ? Padding(
                        key: const ValueKey<String>('limit-error'),
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Nominal melebihi batas tersedia ($formattedLimit)',
                          style: ClayTypography.bodySm(color: ClayColors.error),
                        ),
                      )
                    : const SizedBox(
                        key: ValueKey<String>('limit-ok'),
                        height: 8.0,
                      ),
              ),
              const SizedBox(height: 8.0),
              ClayKeypad(
                onDigitPressed: _onDigitPressed,
                onOperatorPressed: _onOperatorPressed,
                onClear: _onClear,
                onBackspace: _onBackspace,
                onAcceleratorPressed: _onAcceleratorPressed,
              ),
              const SizedBox(height: 14.0),
              ClayButton(
                onTap: _canSubmit ? _submit : null,
                isPrimaryCta: true,
                color: _canSubmit
                    ? (isAllocate
                        ? ClayColors.tertiaryContainer
                        : ClayColors.primary)
                    : (isDark
                        ? ClayColors.surfaceContainerDarkHigh
                        : ClayColors.surfaceContainerHigh),
                borderRadius: BorderRadius.circular(20.0),
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                semanticLabel:
                    isAllocate ? 'Konfirmasi Alokasi' : 'Konfirmasi Penarikan',
                child: Center(
                  child: Text(
                    isAllocate ? 'Alokasikan Dana' : 'Tarik Saldo',
                    style: ClayTypography.labelLg(
                      color: _canSubmit ? ClayColors.onPrimary : mutedText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
