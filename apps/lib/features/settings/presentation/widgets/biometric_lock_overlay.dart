import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/security/biometric_auth_guard.dart';
import 'package:savoryx/core/theme/clay_colors.dart';
import 'package:savoryx/core/theme/clay_shadows.dart';
import 'package:savoryx/core/theme/clay_typography.dart';
import 'package:savoryx/core/utils/constants.dart';
import 'package:savoryx/core/widgets/clay_button.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_cubit.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_state.dart';

/// Global lifecycle-aware App Lock overlay that observes background/foreground
/// transitions and displays a Claymorphism Biometric + 6-digit PIN lock screen
/// whenever [AppLockState.isLocked] is true.
class BiometricLockOverlay extends StatefulWidget {
  const BiometricLockOverlay({
    super.key,
    required this.child,
    this.autoPromptBiometric = true,
  });

  final Widget child;
  final bool autoPromptBiometric;

  @override
  State<BiometricLockOverlay> createState() => _BiometricLockOverlayState();
}

class _BiometricLockOverlayState extends State<BiometricLockOverlay>
    with WidgetsBindingObserver {
  String _enteredPin = '';
  bool _promptedForCurrentLock = false;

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
    final cubit = _resolveCubit(context);
    if (cubit == null) {
      return;
    }
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        cubit.onAppPaused();
      case AppLifecycleState.resumed:
        cubit.onAppResumed();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  AppLockCubit? _resolveCubit(BuildContext context) {
    final provider =
        context.findAncestorWidgetOfExactType<BlocProvider<AppLockCubit>>();
    if (provider == null) {
      return null;
    }
    return BlocProvider.of<AppLockCubit>(context, listen: false);
  }

  void _maybeTriggerBiometric(AppLockCubit cubit, AppLockState state) {
    if (!widget.autoPromptBiometric ||
        _promptedForCurrentLock ||
        !state.isLocked ||
        !state.useBiometric ||
        !state.isBiometricAvailable ||
        state.isAuthenticating) {
      return;
    }
    _promptedForCurrentLock = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        cubit.authenticateWithBiometric();
      }
    });
  }

  Future<void> _onDigitPressed(AppLockCubit cubit, String digit) async {
    if (_enteredPin.length >= BiometricAuthGuard.pinLength) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    cubit.clearError();

    final nextPin = '$_enteredPin$digit';
    setState(() => _enteredPin = nextPin);

    if (nextPin.length == BiometricAuthGuard.pinLength) {
      final unlocked = await cubit.submitPin(nextPin);
      if (!mounted) {
        return;
      }
      if (!unlocked) {
        unawaited(HapticFeedback.heavyImpact());
      }
      setState(() => _enteredPin = '');
    }
  }

  void _onBackspacePressed(AppLockCubit cubit) {
    if (_enteredPin.isEmpty) {
      return;
    }
    HapticFeedback.selectionClick();
    cubit.clearError();
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _resolveCubit(context);
    if (cubit == null) {
      return widget.child;
    }

    return BlocConsumer<AppLockCubit, AppLockState>(
      bloc: cubit,
      listener: (BuildContext context, AppLockState state) {
        if (!state.isLocked) {
          _promptedForCurrentLock = false;
          if (_enteredPin.isNotEmpty) {
            setState(() => _enteredPin = '');
          }
        } else {
          _maybeTriggerBiometric(cubit, state);
        }
      },
      builder: (BuildContext context, AppLockState state) {
        if (!state.isLocked) {
          return widget.child;
        }
        _maybeTriggerBiometric(cubit, state);

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final surfaceBg = Theme.of(context).scaffoldBackgroundColor;
        final onSurface = Theme.of(context).colorScheme.onSurface;
        final mutedColor = isDark
            ? ClayColors.onSurfaceVariantDark
            : ClayColors.onSurfaceVariant;

        return Stack(
          children: <Widget>[
            ExcludeSemantics(
              child: AbsorbPointer(child: widget.child),
            ),
            Positioned.fill(
              child: Material(
                key: const ValueKey<String>('biometric_lock_overlay'),
                color: surfaceBg,
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 20.0,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 64.0,
                              height: 64.0,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? ClayColors.surfaceContainerDarkHigh
                                    : ClayColors.secondaryFixed,
                                shape: BoxShape.circle,
                                boxShadow: ClayShadows.elevated(
                                  isDark: isDark,
                                  scale: 0.7,
                                ),
                              ),
                              child: Icon(
                                Icons.lock_outline_rounded,
                                size: 30.0,
                                color: isDark
                                    ? ClayColors.secondaryFixed
                                    : ClayColors.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            Text(
                              'Savoryx Terkunci',
                              style: ClayTypography.headlineSm(
                                color: onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6.0),
                            Text(
                              'Masukkan PIN 6 digit untuk membuka data finansial Anda',
                              style: ClayTypography.bodySm(color: mutedColor),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 22.0),

                            // 6-digit PIN indicators
                            Row(
                              key: const ValueKey<String>(
                                'app_lock_pin_indicators',
                              ),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List<Widget>.generate(
                                BiometricAuthGuard.pinLength,
                                (int index) {
                                  final filled = index < _enteredPin.length;
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 7.0,
                                    ),
                                    width: 16.0,
                                    height: 16.0,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: filled
                                          ? ClayColors.primary
                                          : (isDark
                                              ? ClayColors
                                                  .surfaceContainerDarkHigh
                                              : ClayColors.surfaceContainer),
                                      boxShadow: filled
                                          ? null
                                          : ClayShadows.pressed(
                                              isDark: isDark,
                                              scale: 0.5,
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 12.0),
                            SizedBox(
                              height: 20.0,
                              child: state.errorMessage != null
                                  ? Text(
                                      state.errorMessage ?? '',
                                      key: const ValueKey<String>(
                                        'app_lock_error_text',
                                      ),
                                      style: ClayTypography.labelSm(
                                        color: ClayColors.primary,
                                      ),
                                      textAlign: TextAlign.center,
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            const SizedBox(height: 14.0),

                            // Tactile 3x4 PIN Keypad
                            _PinKeypadGrid(
                              isDark: isDark,
                              showBiometricKey: state.useBiometric &&
                                  state.isBiometricAvailable,
                              onDigitTap: (String d) =>
                                  _onDigitPressed(cubit, d),
                              onBackspaceTap: () => _onBackspacePressed(cubit),
                              onBiometricTap: () =>
                                  cubit.authenticateWithBiometric(),
                            ),

                            if (state.useBiometric &&
                                state.isBiometricAvailable) ...<Widget>[
                              const SizedBox(height: 16.0),
                              ClayButton(
                                key: const ValueKey<String>(
                                  'app_lock_biometric_button',
                                ),
                                color: ClayColors.tertiaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.clayPillRadius,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20.0,
                                  vertical: 12.0,
                                ),
                                onTap: () => cubit.authenticateWithBiometric(),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.fingerprint_rounded,
                                      size: 20.0,
                                      color: ClayColors.onTertiary,
                                    ),
                                    const SizedBox(width: 8.0),
                                    Text(
                                      'Gunakan Biometrik',
                                      style: ClayTypography.labelLg(
                                        color: ClayColors.onTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PinKeypadGrid extends StatelessWidget {
  const _PinKeypadGrid({
    required this.isDark,
    required this.showBiometricKey,
    required this.onDigitTap,
    required this.onBackspaceTap,
    required this.onBiometricTap,
  });

  final bool isDark;
  final bool showBiometricKey;
  final ValueChanged<String> onDigitTap;
  final VoidCallback onBackspaceTap;
  final VoidCallback onBiometricTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    const rows = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', '9'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final row in rows) ...<Widget>[
          Row(
            children: row
                .map(
                  (String digit) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: ClayButton(
                        key: ValueKey<String>('app_lock_key_$digit'),
                        height: 54.0,
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18.0),
                        onTap: () => onDigitTap(digit),
                        child: Center(
                          child: Text(
                            digit,
                            style: ClayTypography.headlineSm(color: onSurface),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: showBiometricKey
                    ? ClayButton(
                        key: const ValueKey<String>('app_lock_key_biometric'),
                        height: 54.0,
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18.0),
                        semanticLabel: 'Autentikasi Biometrik',
                        onTap: onBiometricTap,
                        child: const Center(
                          child: Icon(
                            Icons.fingerprint_rounded,
                            size: 24.0,
                            color: ClayColors.tertiaryContainer,
                          ),
                        ),
                      )
                    : const SizedBox(height: 54.0),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ClayButton(
                  key: const ValueKey<String>('app_lock_key_0'),
                  height: 54.0,
                  padding: EdgeInsets.zero,
                  borderRadius: BorderRadius.circular(18.0),
                  onTap: () => onDigitTap('0'),
                  child: Center(
                    child: Text(
                      '0',
                      style: ClayTypography.headlineSm(color: onSurface),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: ClayButton(
                  key: const ValueKey<String>('app_lock_key_backspace'),
                  height: 54.0,
                  padding: EdgeInsets.zero,
                  borderRadius: BorderRadius.circular(18.0),
                  semanticLabel: 'Hapus digit PIN',
                  onTap: onBackspaceTap,
                  child: Center(
                    child: Icon(
                      Icons.backspace_outlined,
                      size: 22.0,
                      color: onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
