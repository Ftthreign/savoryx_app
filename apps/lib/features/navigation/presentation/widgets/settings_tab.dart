import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_bloc.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_event.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_state.dart';
import 'package:savoryx/features/settings/domain/entities/app_font_family.dart';
import 'package:savoryx/features/settings/domain/entities/app_theme_mode.dart';
import 'package:savoryx/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:savoryx/features/settings/presentation/bloc/theme_state.dart';

/// Settings tab for switching themes, typography engine options,
/// and managing Android Notification Listener permission for offline QRIS detection.
class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    this.notificationParserBloc,
  });

  final NotificationParserBloc? notificationParserBloc;

  NotificationParserBloc? _resolveParserBloc(BuildContext context) {
    if (notificationParserBloc != null) {
      return notificationParserBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<NotificationParserBloc>>();
    if (provider != null) {
      return BlocProvider.of<NotificationParserBloc>(context, listen: false);
    }
    return getIt.isRegistered<NotificationParserBloc>()
        ? getIt<NotificationParserBloc>()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final activeParserBloc = _resolveParserBloc(context);

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (BuildContext context, ThemeState state) {
        final themeCubit = context.read<ThemeCubit>();
        final themeState = state is ThemeLoaded ? state : const ThemeLoaded();

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            key: const PageStorageKey<String>('settings_scroll_view'),
            padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 110.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PERSONALIZATION HUB',
                  style: ClayTypography.labelSm(
                    color: ClayColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Settings & Themes',
                  style: ClayTypography.headlineSm(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20.0),

                // Theme Switcher Section
                Text(
                  'Surface Theme Mode',
                  style: ClayTypography.labelLg(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10.0),
                Row(
                  children: AppThemeMode.values.map((mode) {
                    final isSelected = themeState.mode == mode;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ClayButton(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          color: isSelected ? ClayColors.primary : null,
                          onTap: () => themeCubit.setThemeMode(mode),
                          child: Center(
                            child: Text(
                              mode.displayName,
                              style: ClayTypography.labelSm(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24.0),

                // Font Selector Section
                Text(
                  'Typography Engine (6 Fonts)',
                  style: ClayTypography.labelLg(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 10.0),
                ...AppFontFamily.values.map((font) {
                  final isSelected = themeState.font == font;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: ClayCard(
                      borderRadius: BorderRadius.circular(18.0),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                      onTap: () => themeCubit.setFontFamily(font),
                      color: isSelected
                          ? ClayColors.tertiaryFixed.withOpacity(0.4)
                          : null,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  font.displayName,
                                  style: ClayTypography.bodyLg(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  font.description,
                                  style: ClayTypography.bodySm(
                                    color: ClayColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              size: 22.0,
                              color: ClayColors.tertiaryContainer,
                            ),
                        ],
                      ),
                    ),
                  );
                }),

                if (activeParserBloc != null) ...<Widget>[
                  const SizedBox(height: 24.0),
                  _QrisListenerSettingsSection(parserBloc: activeParserBloc),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QrisListenerSettingsSection extends StatelessWidget {
  const _QrisListenerSettingsSection({required this.parserBloc});

  final NotificationParserBloc parserBloc;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<NotificationParserBloc, NotificationParserState>(
      bloc: parserBloc,
      builder: (BuildContext context, NotificationParserState state) {
        final hasPermission = switch (state) {
          NotificationParserLoaded(:final hasNotificationPermission) =>
            hasNotificationPermission,
          NotificationParserFailure(:final hasNotificationPermission) =>
            hasNotificationPermission,
          _ => false,
        };

        final badgeColor = hasPermission
            ? (isDark ? ClayColors.tertiaryContainer : ClayColors.tertiaryFixed)
            : (isDark
                ? ClayColors.surfaceContainerDarkHigh
                : ClayColors.secondaryFixed);
        final badgeTextColor = hasPermission
            ? (isDark ? ClayColors.onTertiary : ClayColors.onTertiaryFixed)
            : (isDark ? ClayColors.secondaryFixed : ClayColors.secondary);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Smart QRIS Auto-Detect (Offline)',
              style: ClayTypography.labelLg(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10.0),
            ClayCard(
              key: const ValueKey<String>('settings_qris_listener_card'),
              borderRadius:
                  BorderRadius.circular(AppConstants.clayCardBorderRadius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.notifications_active_outlined,
                        color: hasPermission
                            ? ClayColors.tertiary
                            : ClayColors.secondary,
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          'Akses Notifikasi Bank & E-Wallet',
                          style: ClayTypography.labelLg(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        key: const ValueKey<String>(
                          'settings_qris_permission_status_badge',
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(
                            AppConstants.clayPillRadius,
                          ),
                        ),
                        child: Text(
                          hasPermission ? 'Aktif' : 'Belum Aktif',
                          style: ClayTypography.labelSm(color: badgeTextColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Mendeteksi mutasi QRIS BCA, Mandiri, BRImo, BNI, GoPay, OVO, ShopeePay, dan DANA secara 100% lokal di perangkat tanpa mengirim isi notifikasi ke internet.',
                    style: ClayTypography.bodySm(
                      color: isDark
                          ? ClayColors.onSurfaceVariantDark
                          : ClayColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ClayButton(
                          key: const ValueKey<String>(
                            'settings_open_notification_access_button',
                          ),
                          color: ClayColors.tertiaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppConstants.clayRadiusSm,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11.0),
                          onTap: () => parserBloc.add(
                            const NotificationParserEvent
                                .openPermissionSettingsRequested(),
                          ),
                          child: Center(
                            child: Text(
                              hasPermission
                                  ? 'Kelola Izin Notifikasi'
                                  : 'Aktifkan Izin Notifikasi',
                              style: ClayTypography.labelLg(
                                color: ClayColors.onTertiary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      ClayButton(
                        key: const ValueKey<String>(
                          'settings_refresh_qris_status_button',
                        ),
                        width: 44.0,
                        height: 44.0,
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(22.0),
                        semanticLabel: 'Segarkan status izin notifikasi',
                        onTap: () => parserBloc.add(
                          const NotificationParserEvent
                              .refreshPermissionRequested(),
                        ),
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 20.0,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
