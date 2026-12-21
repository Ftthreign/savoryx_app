import 'package:equatable/equatable.dart';

/// Supported creation targets for a `.svrxbk` backup archive.
enum BackupMode {
  /// Fast local GZip backup (`0x00`), optionally encrypted if a passphrase is supplied.
  instantLocal,

  /// Zero-Knowledge Cloud Vault backup — encryption (`0x01`) is strictly mandatory.
  encryptedCloud,
}

/// Immutable user configuration describing how a `.svrxbk` archive should be created.
final class BackupConfigEntity extends Equatable {
  const BackupConfigEntity({
    required this.mode,
    this.passphrase,
    this.deviceHint = 'Savoryx Android',
  });

  final BackupMode mode;
  final String? passphrase;
  final String deviceHint;

  /// Returns true when the resulting `.svrxbk` file must be AES-256-GCM encrypted (`0x01`).
  bool get shouldEncrypt {
    if (mode == BackupMode.encryptedCloud) {
      return true;
    }
    final secret = passphrase;
    return secret != null && secret.isNotEmpty;
  }

  /// Returns true when [mode] requires a non-empty passphrase that is currently missing.
  bool get isMissingRequiredPassphrase {
    if (mode != BackupMode.encryptedCloud) {
      return false;
    }
    final secret = passphrase;
    return secret == null || secret.isEmpty;
  }

  BackupConfigEntity copyWith({
    BackupMode? mode,
    String? passphrase,
    String? deviceHint,
  }) {
    return BackupConfigEntity(
      mode: mode ?? this.mode,
      passphrase: passphrase ?? this.passphrase,
      deviceHint: deviceHint ?? this.deviceHint,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        mode,
        passphrase,
        deviceHint,
      ];
}
