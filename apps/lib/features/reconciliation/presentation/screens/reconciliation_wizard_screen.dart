import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/math_evaluator.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/features/account/domain/entities/account_entity.dart';
import 'package:savoryx/features/reconciliation/presentation/widgets/reconciliation_step_views.dart';

class ReconciliationWizardSubmission {
  const ReconciliationWizardSubmission({
    required this.account,
    required this.physicalBalance,
    required this.notes,
  });

  final AccountEntity account;
  final BigInt physicalBalance;
  final String notes;
}

/// 4-step Physical Balance Reconciliation Wizard guiding users through
/// account selection, physical balance entry, variance comparison, and confirmation.
class ReconciliationWizardScreen extends StatefulWidget {
  const ReconciliationWizardScreen({
    super.key,
    required this.accounts,
    this.initialAccountId,
    this.allocatedVaultsByAccount = const {},
    this.isSubmitting = false,
    required this.onConfirm,
  });

  final List<AccountEntity> accounts;
  final String? initialAccountId;
  final Map<String, BigInt> allocatedVaultsByAccount;
  final bool isSubmitting;
  final ValueChanged<ReconciliationWizardSubmission> onConfirm;

  @override
  State<ReconciliationWizardScreen> createState() =>
      _ReconciliationWizardScreenState();
}

class _ReconciliationWizardScreenState
    extends State<ReconciliationWizardScreen> {
  static const List<String> _stepTitles = [
    '1. Pilih Akun',
    '2. Input Saldo Fisik',
    '3. Komparasi Selisih',
    '4. Konfirmasi Audit',
  ];

  int _currentStep = 0;
  AccountEntity? _selectedAccount;
  String _expression = '';
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    if (widget.initialAccountId != null) {
      for (final acc in widget.accounts) {
        if (acc.id == widget.initialAccountId) {
          _selectedAccount = acc;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  BigInt get _evaluatedPhysicalBalance {
    if (_expression.trim().isEmpty) {
      return BigInt.zero;
    }
    return MathEvaluator.evaluate(_expression) ?? BigInt.zero;
  }

  bool get _hasValidInput =>
      _expression.trim().isNotEmpty &&
      MathEvaluator.evaluate(_expression) != null &&
      _evaluatedPhysicalBalance >= BigInt.zero;

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return _selectedAccount != null;
      case 1:
        return _selectedAccount != null && _hasValidInput;
      case 2:
      case 3:
        return _selectedAccount != null && !widget.isSubmitting;
      default:
        return false;
    }
  }

  void _onNext() {
    if (!_canProceed) return;
    if (_currentStep < _stepTitles.length - 1) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentStep++;
      });
      return;
    }

    final AccountEntity? account = _selectedAccount;
    if (account == null) return;

    HapticFeedback.mediumImpact();
    widget.onConfirm(
      ReconciliationWizardSubmission(
        account: account,
        physicalBalance: _evaluatedPhysicalBalance,
        notes: _notesController.text.trim(),
      ),
    );
  }

  void _onBack() {
    if (_currentStep > 0) {
      HapticFeedback.selectionClick();
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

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
    final BigInt next = _evaluatedPhysicalBalance + BigInt.from(denom);
    setState(() {
      _expression = next.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: _onBack,
          icon: Icon(Icons.arrow_back_rounded, color: onSurface),
          tooltip: 'Kembali',
        ),
        title: Text(
          'Audit Saldo Fisik',
          style: ClayTypography.headlineSm(color: onSurface),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepProgressBar(
                currentStep: _currentStep,
                totalSteps: _stepTitles.length,
                title: _stepTitles[_currentStep],
                onSurface: onSurface,
                isDark: isDark,
              ),
              const SizedBox(height: 16.0),
              Expanded(child: _buildCurrentStep()),
              const SizedBox(height: 14.0),
              ClayButton(
                onTap: _canProceed ? _onNext : null,
                isPrimaryCta: true,
                color: _canProceed
                    ? (_currentStep == _stepTitles.length - 1
                        ? ClayColors.tertiaryContainer
                        : ClayColors.primary)
                    : (isDark
                        ? ClayColors.surfaceContainerDarkHigh
                        : ClayColors.surfaceContainerHigh),
                borderRadius: BorderRadius.circular(20.0),
                padding: const EdgeInsets.symmetric(vertical: 15.0),
                semanticLabel: _currentStep == _stepTitles.length - 1
                    ? 'Konfirmasi Audit'
                    : 'Lanjutkan',
                child: Center(
                  child: Text(
                    _currentStep == _stepTitles.length - 1
                        ? (widget.isSubmitting
                            ? 'Menyimpan...'
                            : 'Konfirmasi Audit')
                        : 'Lanjutkan',
                    style: ClayTypography.labelLg(
                      color: _canProceed ? ClayColors.onPrimary : mutedText,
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

  Widget _buildCurrentStep() {
    final AccountEntity? account = _selectedAccount;
    switch (_currentStep) {
      case 0:
        return ReconciliationAccountStepView(
          accounts: widget.accounts,
          selectedAccountId: account?.id,
          onSelectAccount: (selected) {
            setState(() {
              if (_selectedAccount?.id != selected.id) {
                _selectedAccount = selected;
                _expression = selected.balance.toString();
              }
            });
          },
        );
      case 1:
        if (account == null) return const SizedBox.shrink();
        return ReconciliationPhysicalInputStepView(
          account: account,
          expression: _expression,
          evaluatedPhysicalBalance: _evaluatedPhysicalBalance,
          notesController: _notesController,
          onDigitPressed: _onDigitPressed,
          onOperatorPressed: _onOperatorPressed,
          onClear: () => setState(() => _expression = '0'),
          onBackspace: () {
            if (_expression.isEmpty) return;
            setState(() {
              _expression = _expression.substring(0, _expression.length - 1);
            });
          },
          onAcceleratorPressed: _onAcceleratorPressed,
          onMatchBookBalance: () {
            HapticFeedback.selectionClick();
            setState(() {
              _expression = account.balance.toString();
            });
          },
        );
      case 2:
        if (account == null) return const SizedBox.shrink();
        return ReconciliationComparisonStepView(
          account: account,
          physicalBalance: _evaluatedPhysicalBalance,
          allocatedVaultsBalance:
              widget.allocatedVaultsByAccount[account.id] ?? BigInt.zero,
        );
      case 3:
        if (account == null) return const SizedBox.shrink();
        return ReconciliationConfirmationStepView(
          account: account,
          physicalBalance: _evaluatedPhysicalBalance,
          notes: _notesController.text,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    required this.onSurface,
    required this.isDark,
  });

  final int currentStep;
  final int totalSteps;
  final String title;
  final Color onSurface;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color inactiveTrack = isDark
        ? ClayColors.surfaceContainerDarkHigh
        : ClayColors.surfaceContainerHigh;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: ClayTypography.labelLg(color: onSurface)),
        const SizedBox(height: 8.0),
        Row(
          children: List.generate(totalSteps, (index) {
            final bool isActive = index <= currentStep;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < totalSteps - 1 ? 6.0 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 7.0,
                  decoration: BoxDecoration(
                    color: isActive ? ClayColors.tertiaryAccent : inactiveTrack,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
