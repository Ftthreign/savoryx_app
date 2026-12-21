import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';

/// Confirmation modal displayed before atomically overwriting the local SQLite
/// database from a `.svrxbk` file, showing its visual SHA-256 fingerprint and
/// requesting a passphrase when encrypted (`0x01`).
class RestorePromptModal extends StatefulWidget {
  const RestorePromptModal({
    super.key,
    required this.target,
  });

  final BackupMetadataEntity target;

  @override
  State<RestorePromptModal> createState() => _RestorePromptModalState();
}

class _RestorePromptModalState extends State<RestorePromptModal> {
  final TextEditingController _passphraseController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _passphraseController.dispose();
    super.dispose();
  }

  void _confirm() {
    final secret = _passphraseController.text.trim();
    if (widget.target.isEncrypted && secret.isEmpty) {
      setState(
        () => _errorText = 'Masukkan passphrase/PIN untuk mendekripsi arsip ini.',
      );
      return;
    }
    Navigator.of(context).pop<String>(secret);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: ClayCard(
        key: const ValueKey<String>('restore_prompt_modal'),
        borderRadius: BorderRadius.circular(24.0),
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.restore_rounded,
                    color: ClayColors.primary,
                    size: 24.0,
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      'Pulihkan Database Lokal?',
                      style: ClayTypography.headlineSm(color: onSurface),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                'Seluruh data akun, transaksi, anggaran, dan vault lokal saat ini akan diganti secara atomik oleh arsip berikut:',
                style: ClayTypography.bodySm(color: mutedColor),
              ),
              const SizedBox(height: 12.0),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: isDark
                      ? ClayColors.surfaceContainerDarkHigh
                      : ClayColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.target.fileName,
                      style: ClayTypography.labelMd(color: onSurface),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'Mode: ${widget.target.isEncrypted ? "AES-256-GCM (0x01)" : "Plain GZip (0x00)"}  |  ${widget.target.fileSizeBytes} bytes',
                      style: ClayTypography.bodySm(color: mutedColor),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'SHA-256: ${widget.target.checksumSha256}',
                      key: const ValueKey<String>('restore_modal_sha256_text'),
                      style: ClayTypography.labelSm(color: ClayColors.tertiary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (widget.target.isEncrypted) ...<Widget>[
                const SizedBox(height: 14.0),
                TextField(
                  key: const ValueKey<String>('restore_passphrase_input'),
                  controller: _passphraseController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Passphrase / PIN Dekripsi',
                  ),
                ),
              ],
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: 8.0),
                Text(
                  _errorText ?? '',
                  style: ClayTypography.labelSm(color: ClayColors.primary),
                ),
              ],
              const SizedBox(height: 18.0),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ClayButton(
                      key: const ValueKey<String>('restore_cancel_button'),
                      borderRadius:
                          BorderRadius.circular(AppConstants.clayRadiusSm),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      onTap: () => Navigator.of(context).pop<String?>(),
                      child: Center(
                        child: Text(
                          'Batal',
                          style: ClayTypography.labelMd(color: onSurface),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: ClayButton(
                      key: const ValueKey<String>('restore_confirm_button'),
                      color: ClayColors.primary,
                      borderRadius:
                          BorderRadius.circular(AppConstants.clayRadiusSm),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      onTap: _confirm,
                      child: Center(
                        child: Text(
                          'Pulihkan Data',
                          style: ClayTypography.labelLg(
                            color: ClayColors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
