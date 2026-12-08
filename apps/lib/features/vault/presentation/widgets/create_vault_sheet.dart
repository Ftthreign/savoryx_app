import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_toggle_switch.dart';

class CreateVaultInput {
  const CreateVaultInput({
    required this.name,
    this.targetAmount,
    this.isLocked = false,
  });

  final String name;
  final BigInt? targetAmount;
  final bool isLocked;
}

/// Modal sheet for creating a new Sinking Fund virtual vault.
class CreateVaultSheet extends StatefulWidget {
  const CreateVaultSheet({
    super.key,
    required this.onSubmit,
  });

  final ValueChanged<CreateVaultInput> onSubmit;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<CreateVaultInput> onSubmit,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => CreateVaultSheet(
        onSubmit: (input) {
          Navigator.of(sheetCtx).pop();
          onSubmit(input);
        },
      ),
    );
  }

  @override
  State<CreateVaultSheet> createState() => _CreateVaultSheetState();
}

class _CreateVaultSheetState extends State<CreateVaultSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  bool _isLocked = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _targetController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Nama vault wajib diisi.');
      return;
    }

    BigInt? targetAmount;
    final rawTarget = _targetController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (rawTarget.isNotEmpty) {
      final parsed = BigInt.tryParse(rawTarget);
      if (parsed == null || parsed <= BigInt.zero) {
        setState(() => _errorText = 'Target dana harus lebih dari nol.');
        return;
      }
      targetAmount = parsed;
    }

    HapticFeedback.mediumImpact();
    widget.onSubmit(
      CreateVaultInput(
        name: name,
        targetAmount: targetAmount,
        isLocked: _isLocked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color sheetBg =
        isDark ? ClayColors.surfaceDark : ClayColors.surfaceContainerLow;
    final Color fieldBg = isDark
        ? ClayColors.surfaceContainerDark
        : ClayColors.surfaceContainerLowest;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color mutedText =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28.0)),
          ),
          padding: const EdgeInsets.fromLTRB(20.0, 14.0, 20.0, 22.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat Virtual Vault Baru',
                  style: ClayTypography.headlineSm(color: onSurface),
                ),
                const SizedBox(height: 14.0),
                TextField(
                  controller: _nameController,
                  maxLength: 100,
                  decoration: InputDecoration(
                    labelText: 'Nama Vault (mis. Dana Darurat)',
                    counterText: '',
                    filled: true,
                    fillColor: fieldBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                TextField(
                  controller: _targetController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Target Nominal (opsional, Rp)',
                    filled: true,
                    fillColor: fieldBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kunci Penarikan Vault',
                            style: ClayTypography.labelLg(color: onSurface),
                          ),
                          Text(
                            'Cegah penarikan impulsif sementara',
                            style: ClayTypography.bodySm(color: mutedText),
                          ),
                        ],
                      ),
                    ),
                    ClayToggleSwitch(
                      value: _isLocked,
                      onChanged: (val) => setState(() => _isLocked = val),
                    ),
                  ],
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10.0),
                  Text(
                    _errorText ?? '',
                    style: ClayTypography.bodySm(color: ClayColors.error),
                  ),
                ],
                const SizedBox(height: 16.0),
                ClayButton(
                  onTap: _submit,
                  isPrimaryCta: true,
                  color: ClayColors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(20.0),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  semanticLabel: 'Simpan Vault',
                  child: Center(
                    child: Text(
                      'Simpan Vault',
                      style:
                          ClayTypography.labelLg(color: ClayColors.onTertiary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
