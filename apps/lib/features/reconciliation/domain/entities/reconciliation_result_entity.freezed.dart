// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reconciliation_result_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ReconciliationResultEntity {
  String get logId => throw _privateConstructorUsedError;
  String get accountId => throw _privateConstructorUsedError;
  BigInt get previousBalance => throw _privateConstructorUsedError;
  BigInt get physicalBalance => throw _privateConstructorUsedError;
  BigInt get difference => throw _privateConstructorUsedError;
  BigInt get totalAllocatedVaults => throw _privateConstructorUsedError;
  bool get isOverAllocated => throw _privateConstructorUsedError;
  String? get adjustmentTransactionId => throw _privateConstructorUsedError;
  DateTime get reconciledAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ReconciliationResultEntityCopyWith<ReconciliationResultEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReconciliationResultEntityCopyWith<$Res> {
  factory $ReconciliationResultEntityCopyWith(ReconciliationResultEntity value,
          $Res Function(ReconciliationResultEntity) then) =
      _$ReconciliationResultEntityCopyWithImpl<$Res,
          ReconciliationResultEntity>;
  @useResult
  $Res call(
      {String logId,
      String accountId,
      BigInt previousBalance,
      BigInt physicalBalance,
      BigInt difference,
      BigInt totalAllocatedVaults,
      bool isOverAllocated,
      String? adjustmentTransactionId,
      DateTime reconciledAt});
}

/// @nodoc
class _$ReconciliationResultEntityCopyWithImpl<$Res,
        $Val extends ReconciliationResultEntity>
    implements $ReconciliationResultEntityCopyWith<$Res> {
  _$ReconciliationResultEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? logId = null,
    Object? accountId = null,
    Object? previousBalance = null,
    Object? physicalBalance = null,
    Object? difference = null,
    Object? totalAllocatedVaults = null,
    Object? isOverAllocated = null,
    Object? adjustmentTransactionId = freezed,
    Object? reconciledAt = null,
  }) {
    return _then(_value.copyWith(
      logId: null == logId
          ? _value.logId
          : logId // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      previousBalance: null == previousBalance
          ? _value.previousBalance
          : previousBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      physicalBalance: null == physicalBalance
          ? _value.physicalBalance
          : physicalBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      difference: null == difference
          ? _value.difference
          : difference // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalAllocatedVaults: null == totalAllocatedVaults
          ? _value.totalAllocatedVaults
          : totalAllocatedVaults // ignore: cast_nullable_to_non_nullable
              as BigInt,
      isOverAllocated: null == isOverAllocated
          ? _value.isOverAllocated
          : isOverAllocated // ignore: cast_nullable_to_non_nullable
              as bool,
      adjustmentTransactionId: freezed == adjustmentTransactionId
          ? _value.adjustmentTransactionId
          : adjustmentTransactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      reconciledAt: null == reconciledAt
          ? _value.reconciledAt
          : reconciledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReconciliationResultEntityImplCopyWith<$Res>
    implements $ReconciliationResultEntityCopyWith<$Res> {
  factory _$$ReconciliationResultEntityImplCopyWith(
          _$ReconciliationResultEntityImpl value,
          $Res Function(_$ReconciliationResultEntityImpl) then) =
      __$$ReconciliationResultEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String logId,
      String accountId,
      BigInt previousBalance,
      BigInt physicalBalance,
      BigInt difference,
      BigInt totalAllocatedVaults,
      bool isOverAllocated,
      String? adjustmentTransactionId,
      DateTime reconciledAt});
}

/// @nodoc
class __$$ReconciliationResultEntityImplCopyWithImpl<$Res>
    extends _$ReconciliationResultEntityCopyWithImpl<$Res,
        _$ReconciliationResultEntityImpl>
    implements _$$ReconciliationResultEntityImplCopyWith<$Res> {
  __$$ReconciliationResultEntityImplCopyWithImpl(
      _$ReconciliationResultEntityImpl _value,
      $Res Function(_$ReconciliationResultEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? logId = null,
    Object? accountId = null,
    Object? previousBalance = null,
    Object? physicalBalance = null,
    Object? difference = null,
    Object? totalAllocatedVaults = null,
    Object? isOverAllocated = null,
    Object? adjustmentTransactionId = freezed,
    Object? reconciledAt = null,
  }) {
    return _then(_$ReconciliationResultEntityImpl(
      logId: null == logId
          ? _value.logId
          : logId // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      previousBalance: null == previousBalance
          ? _value.previousBalance
          : previousBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      physicalBalance: null == physicalBalance
          ? _value.physicalBalance
          : physicalBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      difference: null == difference
          ? _value.difference
          : difference // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalAllocatedVaults: null == totalAllocatedVaults
          ? _value.totalAllocatedVaults
          : totalAllocatedVaults // ignore: cast_nullable_to_non_nullable
              as BigInt,
      isOverAllocated: null == isOverAllocated
          ? _value.isOverAllocated
          : isOverAllocated // ignore: cast_nullable_to_non_nullable
              as bool,
      adjustmentTransactionId: freezed == adjustmentTransactionId
          ? _value.adjustmentTransactionId
          : adjustmentTransactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      reconciledAt: null == reconciledAt
          ? _value.reconciledAt
          : reconciledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$ReconciliationResultEntityImpl extends _ReconciliationResultEntity {
  const _$ReconciliationResultEntityImpl(
      {required this.logId,
      required this.accountId,
      required this.previousBalance,
      required this.physicalBalance,
      required this.difference,
      required this.totalAllocatedVaults,
      required this.isOverAllocated,
      this.adjustmentTransactionId,
      required this.reconciledAt})
      : super._();

  @override
  final String logId;
  @override
  final String accountId;
  @override
  final BigInt previousBalance;
  @override
  final BigInt physicalBalance;
  @override
  final BigInt difference;
  @override
  final BigInt totalAllocatedVaults;
  @override
  final bool isOverAllocated;
  @override
  final String? adjustmentTransactionId;
  @override
  final DateTime reconciledAt;

  @override
  String toString() {
    return 'ReconciliationResultEntity(logId: $logId, accountId: $accountId, previousBalance: $previousBalance, physicalBalance: $physicalBalance, difference: $difference, totalAllocatedVaults: $totalAllocatedVaults, isOverAllocated: $isOverAllocated, adjustmentTransactionId: $adjustmentTransactionId, reconciledAt: $reconciledAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationResultEntityImpl &&
            (identical(other.logId, logId) || other.logId == logId) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.previousBalance, previousBalance) ||
                other.previousBalance == previousBalance) &&
            (identical(other.physicalBalance, physicalBalance) ||
                other.physicalBalance == physicalBalance) &&
            (identical(other.difference, difference) ||
                other.difference == difference) &&
            (identical(other.totalAllocatedVaults, totalAllocatedVaults) ||
                other.totalAllocatedVaults == totalAllocatedVaults) &&
            (identical(other.isOverAllocated, isOverAllocated) ||
                other.isOverAllocated == isOverAllocated) &&
            (identical(
                    other.adjustmentTransactionId, adjustmentTransactionId) ||
                other.adjustmentTransactionId == adjustmentTransactionId) &&
            (identical(other.reconciledAt, reconciledAt) ||
                other.reconciledAt == reconciledAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      logId,
      accountId,
      previousBalance,
      physicalBalance,
      difference,
      totalAllocatedVaults,
      isOverAllocated,
      adjustmentTransactionId,
      reconciledAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReconciliationResultEntityImplCopyWith<_$ReconciliationResultEntityImpl>
      get copyWith => __$$ReconciliationResultEntityImplCopyWithImpl<
          _$ReconciliationResultEntityImpl>(this, _$identity);
}

abstract class _ReconciliationResultEntity extends ReconciliationResultEntity {
  const factory _ReconciliationResultEntity(
      {required final String logId,
      required final String accountId,
      required final BigInt previousBalance,
      required final BigInt physicalBalance,
      required final BigInt difference,
      required final BigInt totalAllocatedVaults,
      required final bool isOverAllocated,
      final String? adjustmentTransactionId,
      required final DateTime reconciledAt}) = _$ReconciliationResultEntityImpl;
  const _ReconciliationResultEntity._() : super._();

  @override
  String get logId;
  @override
  String get accountId;
  @override
  BigInt get previousBalance;
  @override
  BigInt get physicalBalance;
  @override
  BigInt get difference;
  @override
  BigInt get totalAllocatedVaults;
  @override
  bool get isOverAllocated;
  @override
  String? get adjustmentTransactionId;
  @override
  DateTime get reconciledAt;
  @override
  @JsonKey(ignore: true)
  _$$ReconciliationResultEntityImplCopyWith<_$ReconciliationResultEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ReconciliationLogEntity {
  String get id => throw _privateConstructorUsedError;
  String get accountId => throw _privateConstructorUsedError;
  String? get adjustmentTransactionId => throw _privateConstructorUsedError;
  BigInt get previousBalance => throw _privateConstructorUsedError;
  BigInt get physicalBalance => throw _privateConstructorUsedError;
  BigInt get difference => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;
  DateTime get reconciledAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ReconciliationLogEntityCopyWith<ReconciliationLogEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReconciliationLogEntityCopyWith<$Res> {
  factory $ReconciliationLogEntityCopyWith(ReconciliationLogEntity value,
          $Res Function(ReconciliationLogEntity) then) =
      _$ReconciliationLogEntityCopyWithImpl<$Res, ReconciliationLogEntity>;
  @useResult
  $Res call(
      {String id,
      String accountId,
      String? adjustmentTransactionId,
      BigInt previousBalance,
      BigInt physicalBalance,
      BigInt difference,
      String notes,
      DateTime reconciledAt});
}

/// @nodoc
class _$ReconciliationLogEntityCopyWithImpl<$Res,
        $Val extends ReconciliationLogEntity>
    implements $ReconciliationLogEntityCopyWith<$Res> {
  _$ReconciliationLogEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? accountId = null,
    Object? adjustmentTransactionId = freezed,
    Object? previousBalance = null,
    Object? physicalBalance = null,
    Object? difference = null,
    Object? notes = null,
    Object? reconciledAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      adjustmentTransactionId: freezed == adjustmentTransactionId
          ? _value.adjustmentTransactionId
          : adjustmentTransactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      previousBalance: null == previousBalance
          ? _value.previousBalance
          : previousBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      physicalBalance: null == physicalBalance
          ? _value.physicalBalance
          : physicalBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      difference: null == difference
          ? _value.difference
          : difference // ignore: cast_nullable_to_non_nullable
              as BigInt,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String,
      reconciledAt: null == reconciledAt
          ? _value.reconciledAt
          : reconciledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReconciliationLogEntityImplCopyWith<$Res>
    implements $ReconciliationLogEntityCopyWith<$Res> {
  factory _$$ReconciliationLogEntityImplCopyWith(
          _$ReconciliationLogEntityImpl value,
          $Res Function(_$ReconciliationLogEntityImpl) then) =
      __$$ReconciliationLogEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String accountId,
      String? adjustmentTransactionId,
      BigInt previousBalance,
      BigInt physicalBalance,
      BigInt difference,
      String notes,
      DateTime reconciledAt});
}

/// @nodoc
class __$$ReconciliationLogEntityImplCopyWithImpl<$Res>
    extends _$ReconciliationLogEntityCopyWithImpl<$Res,
        _$ReconciliationLogEntityImpl>
    implements _$$ReconciliationLogEntityImplCopyWith<$Res> {
  __$$ReconciliationLogEntityImplCopyWithImpl(
      _$ReconciliationLogEntityImpl _value,
      $Res Function(_$ReconciliationLogEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? accountId = null,
    Object? adjustmentTransactionId = freezed,
    Object? previousBalance = null,
    Object? physicalBalance = null,
    Object? difference = null,
    Object? notes = null,
    Object? reconciledAt = null,
  }) {
    return _then(_$ReconciliationLogEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      adjustmentTransactionId: freezed == adjustmentTransactionId
          ? _value.adjustmentTransactionId
          : adjustmentTransactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      previousBalance: null == previousBalance
          ? _value.previousBalance
          : previousBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      physicalBalance: null == physicalBalance
          ? _value.physicalBalance
          : physicalBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      difference: null == difference
          ? _value.difference
          : difference // ignore: cast_nullable_to_non_nullable
              as BigInt,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String,
      reconciledAt: null == reconciledAt
          ? _value.reconciledAt
          : reconciledAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$ReconciliationLogEntityImpl implements _ReconciliationLogEntity {
  const _$ReconciliationLogEntityImpl(
      {required this.id,
      required this.accountId,
      this.adjustmentTransactionId,
      required this.previousBalance,
      required this.physicalBalance,
      required this.difference,
      required this.notes,
      required this.reconciledAt});

  @override
  final String id;
  @override
  final String accountId;
  @override
  final String? adjustmentTransactionId;
  @override
  final BigInt previousBalance;
  @override
  final BigInt physicalBalance;
  @override
  final BigInt difference;
  @override
  final String notes;
  @override
  final DateTime reconciledAt;

  @override
  String toString() {
    return 'ReconciliationLogEntity(id: $id, accountId: $accountId, adjustmentTransactionId: $adjustmentTransactionId, previousBalance: $previousBalance, physicalBalance: $physicalBalance, difference: $difference, notes: $notes, reconciledAt: $reconciledAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationLogEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(
                    other.adjustmentTransactionId, adjustmentTransactionId) ||
                other.adjustmentTransactionId == adjustmentTransactionId) &&
            (identical(other.previousBalance, previousBalance) ||
                other.previousBalance == previousBalance) &&
            (identical(other.physicalBalance, physicalBalance) ||
                other.physicalBalance == physicalBalance) &&
            (identical(other.difference, difference) ||
                other.difference == difference) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.reconciledAt, reconciledAt) ||
                other.reconciledAt == reconciledAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      accountId,
      adjustmentTransactionId,
      previousBalance,
      physicalBalance,
      difference,
      notes,
      reconciledAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReconciliationLogEntityImplCopyWith<_$ReconciliationLogEntityImpl>
      get copyWith => __$$ReconciliationLogEntityImplCopyWithImpl<
          _$ReconciliationLogEntityImpl>(this, _$identity);
}

abstract class _ReconciliationLogEntity implements ReconciliationLogEntity {
  const factory _ReconciliationLogEntity(
      {required final String id,
      required final String accountId,
      final String? adjustmentTransactionId,
      required final BigInt previousBalance,
      required final BigInt physicalBalance,
      required final BigInt difference,
      required final String notes,
      required final DateTime reconciledAt}) = _$ReconciliationLogEntityImpl;

  @override
  String get id;
  @override
  String get accountId;
  @override
  String? get adjustmentTransactionId;
  @override
  BigInt get previousBalance;
  @override
  BigInt get physicalBalance;
  @override
  BigInt get difference;
  @override
  String get notes;
  @override
  DateTime get reconciledAt;
  @override
  @JsonKey(ignore: true)
  _$$ReconciliationLogEntityImplCopyWith<_$ReconciliationLogEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
