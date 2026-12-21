import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Immutable state for [AppLockCubit] managing biometric + 6-digit PIN locking.
@immutable
final class AppLockState extends Equatable {
  const AppLockState({
    this.isInitialized = false,
    this.isEnabled = false,
    this.isLocked = false,
    this.useBiometric = false,
    this.isBiometricAvailable = false,
    this.isAuthenticating = false,
    this.failedAttempts = 0,
    this.errorMessage,
  });

  final bool isInitialized;
  final bool isEnabled;
  final bool isLocked;
  final bool useBiometric;
  final bool isBiometricAvailable;
  final bool isAuthenticating;
  final int failedAttempts;
  final String? errorMessage;

  AppLockState copyWith({
    bool? isInitialized,
    bool? isEnabled,
    bool? isLocked,
    bool? useBiometric,
    bool? isBiometricAvailable,
    bool? isAuthenticating,
    int? failedAttempts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppLockState(
      isInitialized: isInitialized ?? this.isInitialized,
      isEnabled: isEnabled ?? this.isEnabled,
      isLocked: isLocked ?? this.isLocked,
      useBiometric: useBiometric ?? this.useBiometric,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        isInitialized,
        isEnabled,
        isLocked,
        useBiometric,
        isBiometricAvailable,
        isAuthenticating,
        failedAttempts,
        errorMessage,
      ];
}
