import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/backup/domain/entities/backup_config_entity.dart';

/// Modal bottom sheet allowing the user to pick between Instant Local (`0x00`,
/// optional PIN) and Encrypted Cloud Vault (`0x01`, mandatory passphrase).
class CreateBackupSheet extends StatefulWidget {
  const CreateBackupSheet({
    super.key,
    this.initialMode = BackupMode.instantLocal,
  });

  final BackupMode initialMode;

  @override
  State<CreateBackupSheet> createState() => _CreateBackupSheetState();
}

class _CreateBackupSheetState extends State<CreateBackupSheet> {
  late BackupMode _selectedMode = widget.initialMode;
  final TextEditingController _passphraseController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _passphraseController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final secret = _passphraseController.text.trim();
    final confirm = _confirmController.text.trim();

    if (_selectedMode == BackupMode.encryptedCloud && secret.length < 6) {
      setState(
        () => _errorText =
            'Passphrase/PIN minimal 6 karakter untuk enkripsi Cloud Vault.',
      );
      return;
    }

    if (secret.isNotEmpty && secret != confirm) {
      setState(() => _errorText = 'Konfirmasi passphrase tidak cocok.');
      return;
    }

    Navigator.of(context).pop(
      BackupConfigEntity(
        mode: _selectedMode,
        passphrase: secret.isEmpty ? null : secret,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, bottomInset + 20.0),
      child: ClayCard(
        key: const ValueKey<String>('create_backup_sheet'),
        borderRadius: BorderRadius.circular(24.0),
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Buat Arsip .svrxbk',
                style: ClayTypography.headlineSm(color: onSurface),
              ),
              const SizedBox(height: 6.0),
              Text(
                'Pilih mode cadangan. Mode Cloud Vault mewajibkan enkripsi AES-256-GCM sebelum diunggah.',
                style: ClayTypography.bodySm(color: mutedColor),
              ),
              const SizedBox(height: 16.0),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ClayButton(
                      key: const ValueKey<String>('backup_mode_local_chip'),
                      color: _selectedMode == BackupMode.instantLocal
                          ? ClayColors.secondaryFixed
                          : null,
                      borderRadius:
                          BorderRadius.circular(AppConstants.clayRadiusSm),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      onTap: () => setState(() {
                        _selectedMode = BackupMode.instantLocal;
                        _errorText = null;
                      }),
                      child: Center(
                        child: Text(
                          'Instant Local',
                          style: ClayTypography.labelMd(
                            color: _selectedMode == BackupMode.instantLocal
                                ? ClayColors.onSecondaryContainer
                                : onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: ClayButton(
                      key: const ValueKey<String>('backup_mode_cloud_chip'),
                      color: _selectedMode == BackupMode.encryptedCloud
                          ? ClayColors.tertiaryContainer
                          : null,
                      borderRadius:
                          BorderRadius.circular(AppConstants.clayRadiusSm),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      onTap: () => setState(() {
                        _selectedMode = BackupMode.encryptedCloud;
                        _errorText = null;
                      }),
                      child: Center(
                        child: Text(
                          'Encrypted Cloud',
                          style: ClayTypography.labelMd(
                            color: _selectedMode == BackupMode.encryptedCloud
                                ? ClayColors.onTertiary
                                : onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              TextField(
                key: const ValueKey<String>('create_backup_passphrase_input'),
                controller: _passphraseController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _selectedMode == BackupMode.encryptedCloud
                      ? 'Passphrase / PIN Enkripsi (Wajib)'
                      : 'Passphrase / PIN (Opsional)',
                ),
              ),
              const SizedBox(height: 12.0),
              TextField(
                key: const ValueKey<String>('create_backup_confirm_input'),
                controller: _confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Passphrase / PIN',
                ),
              ),
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: 10.0),
                Text(
                  _errorText ?? '',
                  key: const ValueKey<String>('create_backup_error_text'),
                  style: ClayTypography.labelSm(color: ClayColors.primary),
                ),
              ],
              const SizedBox(height: 18.0),
              ClayButton(
                key: const ValueKey<String>('create_backup_submit_button'),
                isPrimaryCta: true,
                onTap: _submit,
                child: Center(
                  child: Text(
                    _selectedMode == BackupMode.encryptedCloud
                        ? 'Enkripsi & Unggah ke Cloud'
                        : 'Buat Arsip Lokal (.svrxbk)',
                    style: ClayTypography.labelLg(color: ClayColors.onPrimary),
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
