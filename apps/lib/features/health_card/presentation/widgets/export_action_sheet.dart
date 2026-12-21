import 'package:flutter/material.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/features/health_card/domain/entities/report_export_entity.dart';

/// User selection returned from [ExportActionSheet].
typedef ExportSheetSelection = ({
  ReportExportFormat format,
  ReportExportAction action,
});

/// Tactile Claymorphism bottom sheet letting users choose PNG or PDF 1-page export
/// and either save locally or open the Android Share Sheet.
class ExportActionSheet extends StatefulWidget {
  const ExportActionSheet({
    super.key,
    required this.periodLabel,
    required this.isPrivacyMasked,
    required this.onSelected,
  });

  final String periodLabel;
  final bool isPrivacyMasked;
  final ValueChanged<ExportSheetSelection> onSelected;

  static Future<ExportSheetSelection?> show(
    BuildContext context, {
    required String periodLabel,
    required bool isPrivacyMasked,
  }) {
    return showModalBottomSheet<ExportSheetSelection>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return ExportActionSheet(
          periodLabel: periodLabel,
          isPrivacyMasked: isPrivacyMasked,
          onSelected: (selection) => Navigator.of(sheetContext).pop(selection),
        );
      },
    );
  }

  @override
  State<ExportActionSheet> createState() => _ExportActionSheetState();
}

class _ExportActionSheetState extends State<ExportActionSheet> {
  ReportExportFormat _selectedFormat = ReportExportFormat.pdf;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color surface = isDark
        ? ClayColors.surfaceContainerDark
        : ClayColors.surfaceContainerLowest;
    final Color subtitleColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return SafeArea(
      top: false,
      child: Container(
        key: const ValueKey<String>('export_action_sheet_container'),
        margin: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: surface,
          borderRadius:
              BorderRadius.circular(AppConstants.clayHeroCardBorderRadius),
          boxShadow: ClayShadows.elevated(isDark: isDark),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: subtitleColor.withAlpha(80),
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            Text(
              'Ekspor Executive Health Card',
              style: ClayTypography.headlineSm(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              widget.isPrivacyMasked
                  ? 'Periode ${widget.periodLabel} • Nominal saldo tersamar'
                  : 'Periode ${widget.periodLabel} • Format bersih siap cetak',
              style: ClayTypography.bodySm(color: subtitleColor),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: ReportExportFormat.values
                  .map((ReportExportFormat format) {
                final bool isSelected = _selectedFormat == format;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: format == ReportExportFormat.png ? 10.0 : 0.0,
                    ),
                    child: _FormatChoiceChip(
                      key: ValueKey<String>('export_format_${format.name}'),
                      label: format.displayLabel,
                      icon: format == ReportExportFormat.pdf
                          ? Icons.picture_as_pdf_outlined
                          : Icons.image_outlined,
                      isSelected: isSelected,
                      isDark: isDark,
                      onTap: () => setState(() => _selectedFormat = format),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 18.0),
            Row(
              children: <Widget>[
                Expanded(
                  child: ClayButton(
                    key: const ValueKey<String>('export_save_button'),
                    borderRadius:
                        BorderRadius.circular(AppConstants.clayRadiusSm),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    onTap: () => widget.onSelected((
                      format: _selectedFormat,
                      action: ReportExportAction.save,
                    )),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.download_rounded,
                          size: 18.0,
                          color: theme.colorScheme.onSurface,
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'Simpan',
                          style: ClayTypography.labelLg(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: ClayButton(
                    key: const ValueKey<String>('export_share_button'),
                    color: ClayColors.tertiaryContainer,
                    isPrimaryCta: true,
                    borderRadius:
                        BorderRadius.circular(AppConstants.clayRadiusSm),
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    onTap: () => widget.onSelected((
                      format: _selectedFormat,
                      action: ReportExportAction.share,
                    )),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(
                          Icons.ios_share_rounded,
                          size: 18.0,
                          color: ClayColors.onTertiary,
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'Bagikan',
                          style: ClayTypography.labelLg(
                            color: ClayColors.onTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormatChoiceChip extends StatelessWidget {
  const _FormatChoiceChip({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg = isSelected
        ? (isDark ? ClayColors.tertiaryContainer : ClayColors.tertiaryFixed)
        : (isDark
            ? ClayColors.surfaceContainerDarkHigh
            : ClayColors.surfaceContainerLow);
    final Color fg = isSelected
        ? (isDark ? ClayColors.onTertiary : ClayColors.onTertiaryFixed)
        : (isDark ? ClayColors.onSurfaceDark : ClayColors.onSurface);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppConstants.clayRadiusSm),
          boxShadow: isSelected
              ? ClayShadows.pressed(isDark: isDark, scale: 0.7)
              : ClayShadows.elevated(isDark: isDark, scale: 0.6),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 22.0, color: fg),
            const SizedBox(height: 6.0),
            Text(
              label,
              textAlign: TextAlign.center,
              style: ClayTypography.labelSm(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
