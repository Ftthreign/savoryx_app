import 'package:freezed_annotation/freezed_annotation.dart';

part 'debt_entity.freezed.dart';

/// Direction of a peer debt record.
enum DebtType {
  lent,
  borrowed;

  String toDbString() => switch (this) {
        DebtType.lent => 'LENT',
        DebtType.borrowed => 'BORROWED',
      };

  static DebtType fromDbString(String raw) {
    return raw.toUpperCase() == 'BORROWED' ? DebtType.borrowed : DebtType.lent;
  }
}

/// Immutable domain entity representing a peer debt (lent receivable or borrowed payable).
@freezed
class DebtEntity with _$DebtEntity {
  const DebtEntity._();

  const factory DebtEntity({
    required String id,
    String? accountId,
    String? transactionId,
    required String personName,
    required DebtType type,
    required BigInt totalAmount,
    required BigInt remainingAmount,
    DateTime? dueDate,
    @Default('') String note,
    @Default(false) bool isSettled,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(false) bool isSynced,
  }) = _DebtEntity;

  bool get isDeleted => deletedAt != null;

  bool get isLent => type == DebtType.lent;

  /// Computes up to 2 uppercase initials from [personName].
  String get initials {
    final parts = personName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final first = parts.first;
      return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Returns true when the debt is unsettled and its [dueDate] precedes [referenceDate] (calendar day).
  bool isOverdueAt(DateTime referenceDate) {
    final due = dueDate;
    if (isSettled || due == null) return false;
    final dueDay = DateTime.utc(due.year, due.month, due.day);
    final refDay =
        DateTime.utc(referenceDate.year, referenceDate.month, referenceDate.day);
    return dueDay.isBefore(refDay);
  }
}
