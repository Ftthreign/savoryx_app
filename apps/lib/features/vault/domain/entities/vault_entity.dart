import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/core/utils/balance_segregator.dart';

part 'vault_entity.freezed.dart';

/// Immutable domain entity representing a virtual Sinking Fund vault.
@freezed
class VaultEntity with _$VaultEntity {
  const VaultEntity._();

  const factory VaultEntity({
    required String id,
    required String accountId,
    required String name,
    BigInt? targetAmount,
    required BigInt currentBalance,
    DateTime? targetDate,
    @Default('vault') String icon,
    @Default('#8DB355') String colorHex,
    @Default(false) bool isLocked,
    @Default(false) bool isSynced,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _VaultEntity;

  bool get isDeleted => deletedAt != null;

  int get progressBasisPoints => BalanceSegregator.computeProgressBasisPoints(
        currentBalance: currentBalance,
        targetAmount: targetAmount,
      );

  int? get remainingDays {
    final date = targetDate;
    return date == null
        ? null
        : BalanceSegregator.computeRemainingDays(targetDate: date);
  }
}
