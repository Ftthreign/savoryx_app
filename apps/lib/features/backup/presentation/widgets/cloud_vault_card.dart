import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/backup/domain/entities/backup_snapshot_entity.dart';

/// Sage Green (`#8DB355`) Claymorphism card for Zero-Knowledge Cloud Vault
/// encrypted snapshots (rolling retention: max 3 snapshots).
class CloudVaultCard extends StatelessWidget {
  const CloudVaultCard({
    super.key,
    required this.snapshots,
    required this.isBusy,
    required this.onSyncCloudTap,
    required this.onRefreshTap,
    required this.onDownloadSnapshot,
    required this.onDeleteSnapshot,
  });

  final List<BackupSnapshotEntity> snapshots;
  final bool isBusy;
  final VoidCallback onSyncCloudTap;
  final VoidCallback onRefreshTap;
  final ValueChanged<BackupSnapshotEntity> onDownloadSnapshot;
  final ValueChanged<BackupSnapshotEntity> onDeleteSnapshot;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return ClayCard(
      key: const ValueKey<String>('cloud_vault_card'),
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
                  color: ClayColors.tertiaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_done_outlined,
                  size: 20.0,
                  color: ClayColors.onTertiaryFixed,
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ZERO-KNOWLEDGE CLOUD VAULT',
                      style: ClayTypography.labelSm(color: ClayColors.tertiary),
                    ),
                    Text(
                      'Snapshot Terenkripsi (Maks 3)',
                      style: ClayTypography.headlineSm(color: onSurface),
                    ),
                  ],
                ),
              ),
              ClayButton(
                key: const ValueKey<String>('cloud_vault_refresh_button'),
                width: 40.0,
                height: 40.0,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(20.0),
                semanticLabel: 'Segarkan daftar snapshot cloud',
                onTap: isBusy ? null : onRefreshTap,
                child: Icon(
                  Icons.refresh_rounded,
                  size: 20.0,
                  color: onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Text(
            'Hanya arsip terenkripsi AES-256-GCM (0x01) yang dapat diunggah. Server tidak pernah mengetahui PIN atau isi transaksi Anda.',
            style: ClayTypography.bodySm(color: mutedColor),
          ),
          const SizedBox(height: 14.0),
          ClayButton(
            key: const ValueKey<String>('backup_sync_cloud_button'),
            color: ClayColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            onTap: isBusy ? null : onSyncCloudTap,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.cloud_upload_outlined,
                    size: 18.0,
                    color: ClayColors.onTertiary,
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    'Unggah Snapshot Terenkripsi',
                    style: ClayTypography.labelLg(color: ClayColors.onTertiary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16.0),
          if (snapshots.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: isDark
                    ? ClayColors.surfaceContainerDarkHigh
                    : ClayColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Text(
                'Belum ada snapshot di Cloud Vault.',
                style: ClayTypography.bodySm(color: mutedColor),
                textAlign: TextAlign.center,
              ),
            )
          else
            Column(
              children: snapshots.take(3).map((BackupSnapshotEntity snap) {
                final shaShort = snap.checksumSha256.length >= 10
                    ? '${snap.checksumSha256.substring(0, 10)}...'
                    : snap.checksumSha256;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: Container(
                    key: ValueKey<String>('cloud_snapshot_item_${snap.id}'),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: isDark
                          ? ClayColors.surfaceContainerDarkHigh
                          : ClayColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                snap.fileName,
                                style: ClayTypography.labelMd(color: onSurface),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                '${snap.deviceHint}  |  v${snap.schemaVersion}  |  SHA: $shaShort',
                                style: ClayTypography.bodySm(color: mutedColor),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        ClayButton(
                          key: ValueKey<String>(
                            'cloud_snapshot_restore_${snap.id}',
                          ),
                          width: 38.0,
                          height: 38.0,
                          padding: EdgeInsets.zero,
                          color: ClayColors.tertiaryFixed,
                          borderRadius: BorderRadius.circular(19.0),
                          semanticLabel: 'Unduh dan pulihkan snapshot',
                          onTap: isBusy ? null : () => onDownloadSnapshot(snap),
                          child: const Icon(
                            Icons.download_rounded,
                            size: 18.0,
                            color: ClayColors.onTertiaryFixed,
                          ),
                        ),
                        const SizedBox(width: 6.0),
                        ClayButton(
                          key: ValueKey<String>(
                            'cloud_snapshot_delete_${snap.id}',
                          ),
                          width: 38.0,
                          height: 38.0,
                          padding: EdgeInsets.zero,
                          borderRadius: BorderRadius.circular(19.0),
                          semanticLabel: 'Hapus snapshot cloud',
                          onTap: isBusy ? null : () => onDeleteSnapshot(snap),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18.0,
                            color: ClayColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
