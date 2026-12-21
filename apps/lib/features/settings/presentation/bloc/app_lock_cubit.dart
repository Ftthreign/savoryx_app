import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:savoryx/core/security/biometric_auth_guard.dart';
import 'package:savoryx/features/settings/presentation/bloc/app_lock_state.dart';

/// Manages App Lock lifecycle, biometric prompt orchestration, and 6-digit PIN
/// verification without exposing secure storage details to UI widgets.
class AppLockCubit extends Cubit<AppLockState> {
  AppLockCubit({required BiometricAuthGuard authGuard})
      : _authGuard = authGuard,
        super(const AppLockState());

  final BiometricAuthGuard _authGuard;

  /// Loads persisted App Lock preferences and locks immediately when enabled.
  Future<void> initialize() async {
    final config = await _authGuard.readConfig();
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        isInitialized: true,
        isEnabled: config.isEnabled,
        isLocked: config.isEnabled,
        useBiometric: config.useBiometric,
        isBiometricAvailable: config.isBiometricAvailable,
        clearError: true,
      ),
    );
  }

  /// Enables App Lock with a newly configured 6-digit PIN and optional biometric.
  Future<void> enableWithPin({
    required String pin,
    required bool useBiometric,
  }) async {
    final effectiveBiometric = useBiometric && state.isBiometricAvailable;
    await _authGuard.enableLockWithPin(
      pin: pin,
      useBiometric: effectiveBiometric,
    );
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        isInitialized: true,
        isEnabled: true,
        isLocked: false,
        useBiometric: effectiveBiometric,
        failedAttempts: 0,
        clearError: true,
      ),
    );
  }

  /// Toggles biometric unlock while App Lock is active.
  Future<void> setBiometricEnabled(bool enabled) async {
    if (!state.isEnabled || !state.isBiometricAvailable) {
      return;
    }
    await _authGuard.updateBiometricPreference(enabled);
    if (isClosed) {
      return;
    }
    emit(state.copyWith(useBiometric: enabled));
  }

  /// Disables App Lock and wipes the stored PIN digest from secure storage.
  Future<void> disableLock() async {
    await _authGuard.disableLock();
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        isEnabled: false,
        isLocked: false,
        useBiometric: false,
        isAuthenticating: false,
        failedAttempts: 0,
        clearError: true,
      ),
    );
  }

  /// Called when the Flutter app moves into the background (`paused`/`hidden`).
  void onAppPaused() {
    if (!state.isEnabled || state.isAuthenticating || state.isLocked) {
      return;
    }
    _authGuard.recordBackgrounded();
  }

  /// Called when the Flutter app returns to the foreground (`resumed`).
  void onAppResumed() {
    if (!state.isEnabled || state.isAuthenticating) {
      return;
    }
    final shouldLock = _authGuard.shouldLockOnResume();
    _authGuard.clearBackgroundTimestamp();
    if (shouldLock && !state.isLocked) {
      emit(state.copyWith(isLocked: true, clearError: true));
    }
  }

  /// Manually locks the app immediately when App Lock is enabled.
  void lockNow() {
    if (!state.isEnabled) {
      return;
    }
    _authGuard.clearBackgroundTimestamp();
    emit(state.copyWith(isLocked: true, clearError: true));
  }

  /// Attempts OS biometric authentication; falls back cleanly to PIN on failure.
  Future<bool> authenticateWithBiometric() async {
    if (!state.isLocked ||
        !state.useBiometric ||
        !state.isBiometricAvailable ||
        state.isAuthenticating) {
      return false;
    }

    emit(state.copyWith(isAuthenticating: true, clearError: true));
    final authenticated = await _authGuard.authenticateWithBiometric();
    if (isClosed) {
      return authenticated;
    }

    if (authenticated) {
      _authGuard.clearBackgroundTimestamp();
      emit(
        state.copyWith(
          isLocked: false,
          isAuthenticating: false,
          failedAttempts: 0,
          clearError: true,
        ),
      );
      return true;
    }

    emit(state.copyWith(isAuthenticating: false));
    return false;
  }

  /// Verifies a 6-digit PIN entered via the fallback keypad.
  Future<bool> submitPin(String pin) async {
    if (!state.isLocked) {
      return true;
    }

    final valid = await _authGuard.verifyPin(pin);
    if (isClosed) {
      return valid;
    }

    if (valid) {
      _authGuard.clearBackgroundTimestamp();
      emit(
        state.copyWith(
          isLocked: false,
          failedAttempts: 0,
          clearError: true,
        ),
      );
      return true;
    }

    emit(
      state.copyWith(
        failedAttempts: state.failedAttempts + 1,
        errorMessage: 'PIN tidak cocok. Silakan coba lagi.',
      ),
    );
    return false;
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }
}
