import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/di/injection_container.dart';
import 'package:savoryx/core/security/biometric_auth_guard.dart';
import 'package:savoryx/core/security/privacy_protection.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/core/widgets/clay_card.dart';
import 'package:savoryx/core/widgets/clay_toggle_switch.dart';
import 'package:savoryx/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:savoryx/features/backup/presentation/screens/backup_settings_screen.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_bloc.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_event.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_state.dart';
import 'package:savoryx/features/settings/domain/entities/app_font_family.dart';
import 'package:savoryx/features/settings/domain/entities/app_theme_mode.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_cubit.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_state.dart';
import 'package:savoryx/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:savoryx/features/settings/presentation/bloc/theme_state.dart';

/// Settings tab for switching themes, typography engine options,
/// and managing Android Notification Listener permission for offline QRIS detection.
class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    this.notificationParserBloc,
    this.appLockCubit,
    this.privacyController,
    this.backupBloc,
  });

  final NotificationParserBloc? notificationParserBloc;
  final AppLockCubit? appLockCubit;
  final PrivacyProtectionController? privacyController;
  final BackupBloc? backupBloc;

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

  AppLockCubit? _resolveAppLockCubit(BuildContext context) {
    if (appLockCubit != null) {
      return appLockCubit;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<AppLockCubit>>();
    if (provider != null) {
      return BlocProvider.of<AppLockCubit>(context, listen: false);
    }
    return getIt.isRegistered<AppLockCubit>() ? getIt<AppLockCubit>() : null;
  }

  BackupBloc? _resolveBackupBloc(BuildContext context) {
    if (backupBloc != null) {
      return backupBloc;
    }
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<BackupBloc>>();
    if (provider != null) {
      return BlocProvider.of<BackupBloc>(context, listen: false);
    }
    return getIt.isRegistered<BackupBloc>() ? getIt<BackupBloc>() : null;
  }

  @override
  Widget build(BuildContext context) {
    final activeParserBloc = _resolveParserBloc(context);
    final activeAppLockCubit = _resolveAppLockCubit(context);
    final activeBackupBloc = _resolveBackupBloc(context);
    final activePrivacyController =
        privacyController ?? PrivacyProtectionScope.maybeOf(context);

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

                if (activeBackupBloc != null) ...<Widget>[
                  const SizedBox(height: 24.0),
                  _BackupVaultEntryCard(backupBloc: activeBackupBloc),
                ],

                if (activeAppLockCubit != null) ...<Widget>[
                  const SizedBox(height: 24.0),
                  _AppLockSettingsSection(
                    appLockCubit: activeAppLockCubit,
                    privacyController: activePrivacyController,
                  ),
                ],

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

class _BackupVaultEntryCard extends StatelessWidget {
  const _BackupVaultEntryCard({required this.backupBloc});

  final BackupBloc backupBloc;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Kedaulatan Data & Backup (.svrxbk)',
          style: ClayTypography.labelLg(color: onSurface),
        ),
        const SizedBox(height: 10.0),
        ClayCard(
          key: const ValueKey<String>('settings_backup_vault_card'),
          borderRadius: BorderRadius.circular(AppConstants.clayCardBorderRadius),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BlocProvider<BackupBloc>.value(
                  value: backupBloc,
                  child: const BackupSettingsScreen(),
                ),
              ),
            );
          },
          child: Row(
            children: <Widget>[
              Container(
                width: 42.0,
                height: 42.0,
                decoration: const BoxDecoration(
                  color: ClayColors.secondaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_sync_rounded,
                  size: 22.0,
                  color: ClayColors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Backup Lokal & Cloud Vault',
                      style: ClayTypography.labelLg(color: onSurface),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      'Ekspor/pulihkan file .svrxbk atau sinkronisasi snapshot AES-256-GCM.',
                      style: ClayTypography.bodySm(color: mutedColor),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: mutedColor,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppLockSettingsSection extends StatelessWidget {
  const _AppLockSettingsSection({
    required this.appLockCubit,
    this.privacyController,
  });

  final AppLockCubit appLockCubit;
  final PrivacyProtectionController? privacyController;

  Future<void> _openPinSetupSheet(
    BuildContext context,
    AppLockState state,
  ) async {
    final result = await showModalBottomSheet<_PinSetupResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return _PinSetupBottomSheet(
          isBiometricAvailable: state.isBiometricAvailable,
          initialUseBiometric: state.isBiometricAvailable,
        );
      },
    );

    if (result != null) {
      await appLockCubit.enableWithPin(
        pin: result.pin,
        useBiometric: result.useBiometric,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return BlocBuilder<AppLockCubit, AppLockState>(
      bloc: appLockCubit,
      builder: (BuildContext context, AppLockState state) {
        final badgeColor = state.isEnabled
            ? (isDark ? ClayColors.tertiaryContainer : ClayColors.tertiaryFixed)
            : (isDark
                ? ClayColors.surfaceContainerDarkHigh
                : ClayColors.secondaryFixed);
        final badgeTextColor = state.isEnabled
            ? (isDark ? ClayColors.onTertiary : ClayColors.onTertiaryFixed)
            : (isDark ? ClayColors.secondaryFixed : ClayColors.secondary);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Keamanan & Kunci Aplikasi',
              style: ClayTypography.labelLg(color: onSurface),
            ),
            const SizedBox(height: 10.0),
            ClayCard(
              key: const ValueKey<String>('settings_app_lock_card'),
              borderRadius:
                  BorderRadius.circular(AppConstants.clayCardBorderRadius),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.fingerprint_rounded,
                        color: state.isEnabled
                            ? ClayColors.tertiary
                            : ClayColors.secondary,
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Text(
                          'Kunci Biometrik & PIN 6 Digit',
                          style: ClayTypography.labelLg(color: onSurface),
                        ),
                      ),
                      Container(
                        key: const ValueKey<String>(
                          'settings_app_lock_status_badge',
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
                          state.isEnabled ? 'Aktif' : 'Nonaktif',
                          style: ClayTypography.labelSm(color: badgeTextColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Otomatis mengunci aplikasi saat dibuka atau setelah 60 detik berada di latar belakang. PIN disimpan terenkripsi dengan SHA-256 salted.',
                    style: ClayTypography.bodySm(color: mutedColor),
                  ),
                  const SizedBox(height: 14.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Aktifkan Kunci Aplikasi',
                        style: ClayTypography.bodyMd(color: onSurface),
                      ),
                      ClayToggleSwitch(
                        key: const ValueKey<String>('settings_app_lock_toggle'),
                        value: state.isEnabled,
                        onChanged: (bool next) {
                          if (next) {
                            _openPinSetupSheet(context, state);
                          } else {
                            appLockCubit.disableLock();
                          }
                        },
                      ),
                    ],
                  ),
                  if (state.isEnabled) ...<Widget>[
                    const SizedBox(height: 12.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            state.isBiometricAvailable
                                ? 'Buka dengan Biometrik OS'
                                : 'Biometrik tidak tersedia (mode PIN aktif)',
                            style: ClayTypography.bodySm(color: mutedColor),
                          ),
                        ),
                        if (state.isBiometricAvailable)
                          ClayToggleSwitch(
                            key: const ValueKey<String>(
                              'settings_biometric_toggle',
                            ),
                            value: state.useBiometric,
                            onChanged: appLockCubit.setBiometricEnabled,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14.0),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ClayButton(
                            key: const ValueKey<String>(
                              'settings_change_pin_button',
                            ),
                            borderRadius: BorderRadius.circular(
                              AppConstants.clayRadiusSm,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            onTap: () => _openPinSetupSheet(context, state),
                            child: Center(
                              child: Text(
                                'Ubah PIN',
                                style: ClayTypography.labelMd(color: onSurface),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: ClayButton(
                            key: const ValueKey<String>(
                              'settings_lock_now_button',
                            ),
                            color: ClayColors.primary,
                            borderRadius: BorderRadius.circular(
                              AppConstants.clayRadiusSm,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            onTap: appLockCubit.lockNow,
                            child: Center(
                              child: Text(
                                'Kunci Sekarang',
                                style: ClayTypography.labelMd(
                                  color: ClayColors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (privacyController
                      case final PrivacyProtectionController
                          controller) ...<Widget>[
                    const SizedBox(height: 14.0),
                    Divider(
                      height: 1.0,
                      color: mutedColor.withOpacity(0.2),
                    ),
                    const SizedBox(height: 14.0),
                    ListenableBuilder(
                      listenable: controller,
                      builder: (BuildContext context, Widget? _) {
                        final isProtected =
                            controller.isScreenProtectionEnabled;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Proteksi Layar & App Switcher',
                                    style:
                                        ClayTypography.bodyMd(color: onSurface),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    'Blokir tangkapan layar (FLAG_SECURE) dan samarkan layar di Recents.',
                                    style: ClayTypography.bodySm(
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            ClayToggleSwitch(
                              key: const ValueKey<String>(
                                'settings_flag_secure_toggle',
                              ),
                              value: isProtected,
                              onChanged: (bool next) {
                                controller.setScreenProtectionEnabled(next);
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PinSetupResult {
  const _PinSetupResult({
    required this.pin,
    required this.useBiometric,
  });

  final String pin;
  final bool useBiometric;
}

class _PinSetupBottomSheet extends StatefulWidget {
  const _PinSetupBottomSheet({
    required this.isBiometricAvailable,
    required this.initialUseBiometric,
  });

  final bool isBiometricAvailable;
  final bool initialUseBiometric;

  @override
  State<_PinSetupBottomSheet> createState() => _PinSetupBottomSheetState();
}

class _PinSetupBottomSheetState extends State<_PinSetupBottomSheet> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  late bool _useBiometric = widget.initialUseBiometric;
  String? _errorText;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();

    if (!BiometricAuthGuard.isValidPinFormat(pin)) {
      setState(() => _errorText = 'PIN harus terdiri dari tepat 6 digit angka.');
      return;
    }
    if (pin != confirm) {
      setState(() => _errorText = 'Konfirmasi PIN tidak cocok.');
      return;
    }

    Navigator.of(context).pop(
      _PinSetupResult(
        pin: pin,
        useBiometric: _useBiometric && widget.isBiometricAvailable,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.0, 16.0, 16.0, bottomInset + 20.0),
      child: ClayCard(
        borderRadius: BorderRadius.circular(24.0),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Atur PIN 6 Digit Savoryx',
              style: ClayTypography.headlineSm(color: onSurface),
            ),
            const SizedBox(height: 6.0),
            Text(
              'PIN ini menjadi fallback utama apabila biometrik gagal atau tidak tersedia.',
              style: ClayTypography.bodySm(
                color: isDark
                    ? ClayColors.onSurfaceVariantDark
                    : ClayColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              key: const ValueKey<String>('pin_setup_input'),
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: BiometricAuthGuard.pinLength,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'PIN Baru (6 digit)',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12.0),
            TextField(
              key: const ValueKey<String>('pin_setup_confirm_input'),
              controller: _confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: BiometricAuthGuard.pinLength,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Konfirmasi PIN (6 digit)',
                counterText: '',
              ),
            ),
            if (widget.isBiometricAvailable) ...<Widget>[
              const SizedBox(height: 14.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Aktifkan Biometrik OS',
                    style: ClayTypography.bodyMd(color: onSurface),
                  ),
                  ClayToggleSwitch(
                    value: _useBiometric,
                    onChanged: (bool val) => setState(() => _useBiometric = val),
                  ),
                ],
              ),
            ],
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 10.0),
              Text(
                _errorText ?? '',
                style: ClayTypography.labelSm(color: ClayColors.primary),
              ),
            ],
            const SizedBox(height: 18.0),
            ClayButton(
              key: const ValueKey<String>('pin_setup_save_button'),
              isPrimaryCta: true,
              onTap: _submit,
              child: Center(
                child: Text(
                  'Simpan & Aktifkan Kunci',
                  style: ClayTypography.labelLg(color: ClayColors.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
