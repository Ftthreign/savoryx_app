import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/security_gateway.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';

/// Persists and synchronizes the user's screen capture protection (`FLAG_SECURE`)
/// preference with the native Android window flag via [SecurityGateway].
class PrivacyProtectionController extends ChangeNotifier {
  PrivacyProtectionController({
    KeyValueSecureStore? store,
    SecurityGateway? gateway,
    bool initialEnabled = true,
  })  : _store = store ?? FlutterSecureStorageAdapter(),
        _gateway = gateway ?? const MethodChannelSecurityGateway(),
        _isScreenProtectionEnabled = initialEnabled;

  static const String keyFlagSecureEnabled = 'savoryx_flag_secure_enabled';

  final KeyValueSecureStore _store;
  final SecurityGateway _gateway;

  bool _isScreenProtectionEnabled;
  bool _isInitialized = false;

  bool get isScreenProtectionEnabled => _isScreenProtectionEnabled;
  bool get isInitialized => _isInitialized;

  /// Loads persisted `FLAG_SECURE` preference (defaults to `true`) and applies
  /// it to the native host window.
  Future<void> initialize() async {
    final stored = await _store.read(key: keyFlagSecureEnabled);
    final enabled = stored == null ? true : stored == 'true';
    _isScreenProtectionEnabled = enabled;
    _isInitialized = true;
    await _gateway.setFlagSecure(enabled);
    notifyListeners();
  }

  /// Toggles `FLAG_SECURE` screen capture and Recents protection.
  Future<void> setScreenProtectionEnabled(bool enabled) async {
    _isScreenProtectionEnabled = enabled;
    notifyListeners();
    await _store.write(
      key: keyFlagSecureEnabled,
      value: enabled ? 'true' : 'false',
    );
    await _gateway.setFlagSecure(enabled);
  }
}

/// Exposes [PrivacyProtectionController] to descendant widgets (such as
/// `SettingsTab`) without requiring codegen DI changes.
class PrivacyProtectionScope
    extends InheritedNotifier<PrivacyProtectionController> {
  const PrivacyProtectionScope({
    super.key,
    required PrivacyProtectionController controller,
    required super.child,
  }) : super(notifier: controller);

  static PrivacyProtectionController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<PrivacyProtectionScope>()
        ?.notifier;
  }
}

/// Global lifecycle-aware privacy mask that covers all financial UI content
/// immediately when the app loses focus (`inactive`, `hidden`, `paused`) so
/// the Android App Switcher / Recents thumbnail never exposes balances.
class AppPrivacyShieldOverlay extends StatefulWidget {
  const AppPrivacyShieldOverlay({
    super.key,
    required this.child,
    this.enabled = true,
    this.isSuppressed,
  });

  final Widget child;
  final bool enabled;

  /// Optional predicate returning `true` when an OS system prompt (such as
  /// Android `BiometricPrompt`) temporarily triggers `AppLifecycleState.inactive`
  /// so the privacy mask does not compete with the system dialog.
  final bool Function()? isSuppressed;

  @override
  State<AppPrivacyShieldOverlay> createState() =>
      _AppPrivacyShieldOverlayState();
}

class _AppPrivacyShieldOverlayState extends State<AppPrivacyShieldOverlay>
    with WidgetsBindingObserver {
  bool _isObscured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) {
      return;
    }

    if (!widget.enabled) {
      if (_isObscured) {
        setState(() => _isObscured = false);
      }
      return;
    }

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        final suppressed = widget.isSuppressed?.call() ?? false;
        if (!suppressed && !_isObscured) {
          setState(() => _isObscured = true);
        }
      case AppLifecycleState.resumed:
        if (_isObscured) {
          setState(() => _isObscured = false);
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isObscured || !widget.enabled) {
      return widget.child;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg = Theme.of(context).scaffoldBackgroundColor;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final mutedColor =
        isDark ? ClayColors.onSurfaceVariantDark : ClayColors.onSurfaceVariant;

    return Stack(
      children: <Widget>[
        ExcludeSemantics(
          child: AbsorbPointer(child: widget.child),
        ),
        Positioned.fill(
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
              child: ColoredBox(
                key: const ValueKey<String>('app_switcher_privacy_mask'),
                color: surfaceBg.withOpacity(0.94),
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 72.0,
                            height: 72.0,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? ClayColors.surfaceContainerDarkHigh
                                  : ClayColors.tertiaryFixed,
                              shape: BoxShape.circle,
                              boxShadow: ClayShadows.elevated(
                                isDark: isDark,
                                scale: 0.75,
                              ),
                            ),
                            child: Icon(
                              Icons.verified_user_rounded,
                              size: 34.0,
                              color: isDark
                                  ? ClayColors.tertiaryFixed
                                  : ClayColors.onTertiaryFixed,
                            ),
                          ),
                          const SizedBox(height: 18.0),
                          Text(
                            'Savoryx Protected',
                            style: ClayTypography.headlineSm(color: onSurface),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            'Data finansial disamarkan untuk privasi Anda',
                            style: ClayTypography.bodySm(color: mutedColor),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
