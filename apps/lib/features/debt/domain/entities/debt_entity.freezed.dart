// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DebtEntity {
  String get id => throw _privateConstructorUsedError;
  String? get accountId => throw _privateConstructorUsedError;
  String? get transactionId => throw _privateConstructorUsedError;
  String get personName => throw _privateConstructorUsedError;
  DebtType get type => throw _privateConstructorUsedError;
  BigInt get totalAmount => throw _privateConstructorUsedError;
  BigInt get remainingAmount => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  String get note => throw _privateConstructorUsedError;
  bool get isSettled => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get deletedAt => throw _privateConstructorUsedError;
  bool get isSynced => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $DebtEntityCopyWith<DebtEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DebtEntityCopyWith<$Res> {
  factory $DebtEntityCopyWith(
          DebtEntity value, $Res Function(DebtEntity) then) =
      _$DebtEntityCopyWithImpl<$Res, DebtEntity>;
  @useResult
  $Res call(
      {String id,
      String? accountId,
      String? transactionId,
      String personName,
      DebtType type,
      BigInt totalAmount,
      BigInt remainingAmount,
      DateTime? dueDate,
      String note,
      bool isSettled,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? deletedAt,
      bool isSynced});
}

/// @nodoc
class _$DebtEntityCopyWithImpl<$Res, $Val extends DebtEntity>
    implements $DebtEntityCopyWith<$Res> {
  _$DebtEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? accountId = freezed,
    Object? transactionId = freezed,
    Object? personName = null,
    Object? type = null,
    Object? totalAmount = null,
    Object? remainingAmount = null,
    Object? dueDate = freezed,
    Object? note = null,
    Object? isSettled = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
    Object? isSynced = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: freezed == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String?,
      transactionId: freezed == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      personName: null == personName
          ? _value.personName
          : personName // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as DebtType,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      remainingAmount: null == remainingAmount
          ? _value.remainingAmount
          : remainingAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      note: null == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String,
      isSettled: null == isSettled
          ? _value.isSettled
          : isSettled // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      deletedAt: freezed == deletedAt
          ? _value.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isSynced: null == isSynced
          ? _value.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DebtEntityImplCopyWith<$Res>
    implements $DebtEntityCopyWith<$Res> {
  factory _$$DebtEntityImplCopyWith(
          _$DebtEntityImpl value, $Res Function(_$DebtEntityImpl) then) =
      __$$DebtEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String? accountId,
      String? transactionId,
      String personName,
      DebtType type,
      BigInt totalAmount,
      BigInt remainingAmount,
      DateTime? dueDate,
      String note,
      bool isSettled,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? deletedAt,
      bool isSynced});
}

/// @nodoc
class __$$DebtEntityImplCopyWithImpl<$Res>
    extends _$DebtEntityCopyWithImpl<$Res, _$DebtEntityImpl>
    implements _$$DebtEntityImplCopyWith<$Res> {
  __$$DebtEntityImplCopyWithImpl(
      _$DebtEntityImpl _value, $Res Function(_$DebtEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? accountId = freezed,
    Object? transactionId = freezed,
    Object? personName = null,
    Object? type = null,
    Object? totalAmount = null,
    Object? remainingAmount = null,
    Object? dueDate = freezed,
    Object? note = null,
    Object? isSettled = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
    Object? isSynced = null,
  }) {
    return _then(_$DebtEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: freezed == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String?,
      transactionId: freezed == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String?,
      personName: null == personName
          ? _value.personName
          : personName // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as DebtType,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      remainingAmount: null == remainingAmount
          ? _value.remainingAmount
          : remainingAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      dueDate: freezed == dueDate
          ? _value.dueDate
          : dueDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      note: null == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String,
      isSettled: null == isSettled
          ? _value.isSettled
          : isSettled // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      deletedAt: freezed == deletedAt
          ? _value.deletedAt
          : deletedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isSynced: null == isSynced
          ? _value.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$DebtEntityImpl extends _DebtEntity {
  const _$DebtEntityImpl(
      {required this.id,
      this.accountId,
      this.transactionId,
      required this.personName,
      required this.type,
      required this.totalAmount,
      required this.remainingAmount,
      this.dueDate,
      this.note = '',
      this.isSettled = false,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt,
      this.isSynced = false})
      : super._();

  @override
  final String id;
  @override
  final String? accountId;
  @override
  final String? transactionId;
  @override
  final String personName;
  @override
  final DebtType type;
  @override
  final BigInt totalAmount;
  @override
  final BigInt remainingAmount;
  @override
  final DateTime? dueDate;
  @override
  @JsonKey()
  final String note;
  @override
  @JsonKey()
  final bool isSettled;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;
  @override
  @JsonKey()
  final bool isSynced;

  @override
  String toString() {
    return 'DebtEntity(id: $id, accountId: $accountId, transactionId: $transactionId, personName: $personName, type: $type, totalAmount: $totalAmount, remainingAmount: $remainingAmount, dueDate: $dueDate, note: $note, isSettled: $isSettled, createdAt: $createdAt, updatedAt: $updatedAt, deletedAt: $deletedAt, isSynced: $isSynced)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.personName, personName) ||
                other.personName == personName) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.remainingAmount, remainingAmount) ||
                other.remainingAmount == remainingAmount) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.isSettled, isSettled) ||
                other.isSettled == isSettled) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt) &&
            (identical(other.isSynced, isSynced) ||
                other.isSynced == isSynced));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      accountId,
      transactionId,
      personName,
      type,
      totalAmount,
      remainingAmount,
      dueDate,
      note,
      isSettled,
      createdAt,
      updatedAt,
      deletedAt,
      isSynced);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtEntityImplCopyWith<_$DebtEntityImpl> get copyWith =>
      __$$DebtEntityImplCopyWithImpl<_$DebtEntityImpl>(this, _$identity);
}

abstract class _DebtEntity extends DebtEntity {
  const factory _DebtEntity(
      {required final String id,
      final String? accountId,
      final String? transactionId,
      required final String personName,
      required final DebtType type,
      required final BigInt totalAmount,
      required final BigInt remainingAmount,
      final DateTime? dueDate,
      final String note,
      final bool isSettled,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final DateTime? deletedAt,
      final bool isSynced}) = _$DebtEntityImpl;
  const _DebtEntity._() : super._();

  @override
  String get id;
  @override
  String? get accountId;
  @override
  String? get transactionId;
  @override
  String get personName;
  @override
  DebtType get type;
  @override
  BigInt get totalAmount;
  @override
  BigInt get remainingAmount;
  @override
  DateTime? get dueDate;
  @override
  String get note;
  @override
  bool get isSettled;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get deletedAt;
  @override
  bool get isSynced;
  @override
  @JsonKey(ignore: true)
  _$$DebtEntityImplCopyWith<_$DebtEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
