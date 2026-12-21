import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.code = 'DATABASE_ERROR'});
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code = 'SERVER_ERROR'});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code = 'VALIDATION_ERROR'});
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(
      [super.message = 'An unexpected failure occurred.', String? code])
      : super(code: code ?? 'UNEXPECTED_ERROR');
}

final class CorruptedBackupFailure extends Failure {
  const CorruptedBackupFailure(
    super.message, {
    super.code = 'CORRUPTED_BACKUP',
  });
}

final class SchemaMismatchFailure extends Failure {
  const SchemaMismatchFailure(
    super.message, {
    super.code = 'SCHEMA_MISMATCH',
  });
}

final class InvalidBackupPinFailure extends Failure {
  const InvalidBackupPinFailure(
    super.message, {
    super.code = 'INVALID_BACKUP_PIN',
  });
}

final class CloudEncryptionRequiredFailure extends Failure {
  const CloudEncryptionRequiredFailure([
    super.message =
        'Cloud Vault backups must be encrypted (flag 0x01) before upload.',
  ]) : super(code: 'CLOUD_ENCRYPTION_REQUIRED');
}
