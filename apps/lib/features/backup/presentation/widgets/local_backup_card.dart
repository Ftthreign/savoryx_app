import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/backup/domain/entities/backup_metadata_entity.dart';

/// Butter Yellow (`#FFEA93`) Claymorphism card for offline-first local `.svrxbk`
/// creation, SAF import, and native Sharesheet export.
class LocalBackupCard extends StatelessWidget {
  const LocalBackupCard({
    super.key,
    required this.latestBackup,
    required this.isBusy,
    required this.onCreateTap,
    required this.onImportTap,
    this.onShareLatestTap,
  });

  final BackupMetadataEntity? latestBackup;
  final bool isBusy;
  final VoidCallback onCreateTap;
  final VoidCallback onImportTap;
  final VoidCallback? onShareLatestTap;

  @override
  Widget build(BuildContext context) {
    final latest = latestBackup;
    final sizeLabel = latest != null ? _formatBytes(latest.fileSizeBytes) : null;
    final shaPreview = latest != null && latest.checksumSha256.length >= 12
        ? '${latest.checksumSha256.substring(0, 12)}...'
        : latest?.checksumSha256;

    return ClayCard(
      key: const ValueKey<String>('local_backup_card'),
      isHero: true,
      borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38.0,
                height: 38.0,
                decoration: const BoxDecoration(
                  color: ClayColors.secondaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.save_alt_rounded,
                  size: 20.0,
                  color: ClayColors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'LOCAL BINARY BACKUP (.SVRXBK)',
                      style: ClayTypography.labelSm(
                        color: ClayColors.onSecondaryContainer,
                      ),
                    ),
                    Text(
                      'Cadangan Lokal Perangkat',
                      style: ClayTypography.headlineSm(
                        color: ClayColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          if (latest != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: ClayColors.surfaceContainerLowest.withOpacity(0.75),
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          latest.fileName,
                          style: ClayTypography.labelMd(
                            color: ClayColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 2.0,
                        ),
                        decoration: BoxDecoration(
                          color: latest.isEncrypted
                              ? ClayColors.tertiaryFixed
                              : ClayColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            AppConstants.clayPillRadius,
                          ),
                        ),
                        child: Text(
                          latest.isEncrypted ? 'AES-256-GCM' : 'Plain GZip',
                          style: ClayTypography.labelSm(
                            color: latest.isEncrypted
                                ? ClayColors.onTertiaryFixed
                                : ClayColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Ukuran: $sizeLabel  |  SHA-256: $shaPreview',
                    style: ClayTypography.bodySm(
                      color: ClayColors.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'Belum ada arsip .svrxbk lokal. Buat cadangan instan untuk menyimpan seluruh ledger secara offline.',
              style: ClayTypography.bodySm(
                color: ClayColors.onSecondaryContainer,
              ),
            ),
          const SizedBox(height: 16.0),
          Row(
            children: <Widget>[
              Expanded(
                child: ClayButton(
                  key: const ValueKey<String>('backup_create_local_button'),
                  color: ClayColors.primary,
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayRadiusSm),
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  onTap: isBusy ? null : onCreateTap,
                  child: Center(
                    child: Text(
                      'Buat Backup',
                      style: ClayTypography.labelLg(
                        color: ClayColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: ClayButton(
                  key: const ValueKey<String>('backup_import_file_button'),
                  color: ClayColors.surfaceContainerLowest,
                  borderRadius:
                      BorderRadius.circular(AppConstants.clayRadiusSm),
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  onTap: isBusy ? null : onImportTap,
                  child: Center(
                    child: Text(
                      'Impor .svrxbk',
                      style: ClayTypography.labelLg(
                        color: ClayColors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              if (latest != null && onShareLatestTap != null) ...<Widget>[
                const SizedBox(width: 10.0),
                ClayButton(
                  key: const ValueKey<String>('backup_share_latest_button'),
                  width: 44.0,
                  height: 44.0,
                  padding: EdgeInsets.zero,
                  color: ClayColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(22.0),
                  semanticLabel: 'Bagikan arsip backup terbaru',
                  onTap: isBusy ? null : onShareLatestTap,
                  child: const Icon(
                    Icons.share_rounded,
                    size: 20.0,
                    color: ClayColors.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes ~/ 1024;
    if (kb < 1024) {
      return '$kb KB';
    }
    final mbTenths = (bytes * 10) ~/ (1024 * 1024);
    return '${mbTenths ~/ 10}.${mbTenths % 10} MB';
  }
}
