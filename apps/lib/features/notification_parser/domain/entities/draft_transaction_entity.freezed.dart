// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'draft_transaction_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DraftTransactionEntity {
  String get id => throw _privateConstructorUsedError;
  int get amountMinorUnits => throw _privateConstructorUsedError;
  String get merchant => throw _privateConstructorUsedError;
  String get sourceBank => throw _privateConstructorUsedError;
  String get sourcePackage => throw _privateConstructorUsedError;
  ParsedBankTxType get transactionType => throw _privateConstructorUsedError;
  String get rawText => throw _privateConstructorUsedError;
  String? get suggestedCategoryId => throw _privateConstructorUsedError;
  DraftStatus get status => throw _privateConstructorUsedError;
  DateTime get occurredAt => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $DraftTransactionEntityCopyWith<DraftTransactionEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DraftTransactionEntityCopyWith<$Res> {
  factory $DraftTransactionEntityCopyWith(DraftTransactionEntity value,
          $Res Function(DraftTransactionEntity) then) =
      _$DraftTransactionEntityCopyWithImpl<$Res, DraftTransactionEntity>;
  @useResult
  $Res call(
      {String id,
      int amountMinorUnits,
      String merchant,
      String sourceBank,
      String sourcePackage,
      ParsedBankTxType transactionType,
      String rawText,
      String? suggestedCategoryId,
      DraftStatus status,
      DateTime occurredAt,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$DraftTransactionEntityCopyWithImpl<$Res,
        $Val extends DraftTransactionEntity>
    implements $DraftTransactionEntityCopyWith<$Res> {
  _$DraftTransactionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? amountMinorUnits = null,
    Object? merchant = null,
    Object? sourceBank = null,
    Object? sourcePackage = null,
    Object? transactionType = null,
    Object? rawText = null,
    Object? suggestedCategoryId = freezed,
    Object? status = null,
    Object? occurredAt = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      merchant: null == merchant
          ? _value.merchant
          : merchant // ignore: cast_nullable_to_non_nullable
              as String,
      sourceBank: null == sourceBank
          ? _value.sourceBank
          : sourceBank // ignore: cast_nullable_to_non_nullable
              as String,
      sourcePackage: null == sourcePackage
          ? _value.sourcePackage
          : sourcePackage // ignore: cast_nullable_to_non_nullable
              as String,
      transactionType: null == transactionType
          ? _value.transactionType
          : transactionType // ignore: cast_nullable_to_non_nullable
              as ParsedBankTxType,
      rawText: null == rawText
          ? _value.rawText
          : rawText // ignore: cast_nullable_to_non_nullable
              as String,
      suggestedCategoryId: freezed == suggestedCategoryId
          ? _value.suggestedCategoryId
          : suggestedCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as DraftStatus,
      occurredAt: null == occurredAt
          ? _value.occurredAt
          : occurredAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DraftTransactionEntityImplCopyWith<$Res>
    implements $DraftTransactionEntityCopyWith<$Res> {
  factory _$$DraftTransactionEntityImplCopyWith(
          _$DraftTransactionEntityImpl value,
          $Res Function(_$DraftTransactionEntityImpl) then) =
      __$$DraftTransactionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      int amountMinorUnits,
      String merchant,
      String sourceBank,
      String sourcePackage,
      ParsedBankTxType transactionType,
      String rawText,
      String? suggestedCategoryId,
      DraftStatus status,
      DateTime occurredAt,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$DraftTransactionEntityImplCopyWithImpl<$Res>
    extends _$DraftTransactionEntityCopyWithImpl<$Res,
        _$DraftTransactionEntityImpl>
    implements _$$DraftTransactionEntityImplCopyWith<$Res> {
  __$$DraftTransactionEntityImplCopyWithImpl(
      _$DraftTransactionEntityImpl _value,
      $Res Function(_$DraftTransactionEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? amountMinorUnits = null,
    Object? merchant = null,
    Object? sourceBank = null,
    Object? sourcePackage = null,
    Object? transactionType = null,
    Object? rawText = null,
    Object? suggestedCategoryId = freezed,
    Object? status = null,
    Object? occurredAt = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$DraftTransactionEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      merchant: null == merchant
          ? _value.merchant
          : merchant // ignore: cast_nullable_to_non_nullable
              as String,
      sourceBank: null == sourceBank
          ? _value.sourceBank
          : sourceBank // ignore: cast_nullable_to_non_nullable
              as String,
      sourcePackage: null == sourcePackage
          ? _value.sourcePackage
          : sourcePackage // ignore: cast_nullable_to_non_nullable
              as String,
      transactionType: null == transactionType
          ? _value.transactionType
          : transactionType // ignore: cast_nullable_to_non_nullable
              as ParsedBankTxType,
      rawText: null == rawText
          ? _value.rawText
          : rawText // ignore: cast_nullable_to_non_nullable
              as String,
      suggestedCategoryId: freezed == suggestedCategoryId
          ? _value.suggestedCategoryId
          : suggestedCategoryId // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as DraftStatus,
      occurredAt: null == occurredAt
          ? _value.occurredAt
          : occurredAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$DraftTransactionEntityImpl extends _DraftTransactionEntity {
  const _$DraftTransactionEntityImpl(
      {required this.id,
      required this.amountMinorUnits,
      required this.merchant,
      required this.sourceBank,
      required this.sourcePackage,
      required this.transactionType,
      required this.rawText,
      this.suggestedCategoryId,
      required this.status,
      required this.occurredAt,
      required this.createdAt,
      required this.updatedAt})
      : super._();

  @override
  final String id;
  @override
  final int amountMinorUnits;
  @override
  final String merchant;
  @override
  final String sourceBank;
  @override
  final String sourcePackage;
  @override
  final ParsedBankTxType transactionType;
  @override
  final String rawText;
  @override
  final String? suggestedCategoryId;
  @override
  final DraftStatus status;
  @override
  final DateTime occurredAt;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'DraftTransactionEntity(id: $id, amountMinorUnits: $amountMinorUnits, merchant: $merchant, sourceBank: $sourceBank, sourcePackage: $sourcePackage, transactionType: $transactionType, rawText: $rawText, suggestedCategoryId: $suggestedCategoryId, status: $status, occurredAt: $occurredAt, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DraftTransactionEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.amountMinorUnits, amountMinorUnits) ||
                other.amountMinorUnits == amountMinorUnits) &&
            (identical(other.merchant, merchant) ||
                other.merchant == merchant) &&
            (identical(other.sourceBank, sourceBank) ||
                other.sourceBank == sourceBank) &&
            (identical(other.sourcePackage, sourcePackage) ||
                other.sourcePackage == sourcePackage) &&
            (identical(other.transactionType, transactionType) ||
                other.transactionType == transactionType) &&
            (identical(other.rawText, rawText) || other.rawText == rawText) &&
            (identical(other.suggestedCategoryId, suggestedCategoryId) ||
                other.suggestedCategoryId == suggestedCategoryId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.occurredAt, occurredAt) ||
                other.occurredAt == occurredAt) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      amountMinorUnits,
      merchant,
      sourceBank,
      sourcePackage,
      transactionType,
      rawText,
      suggestedCategoryId,
      status,
      occurredAt,
      createdAt,
      updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DraftTransactionEntityImplCopyWith<_$DraftTransactionEntityImpl>
      get copyWith => __$$DraftTransactionEntityImplCopyWithImpl<
          _$DraftTransactionEntityImpl>(this, _$identity);
}

abstract class _DraftTransactionEntity extends DraftTransactionEntity {
  const factory _DraftTransactionEntity(
      {required final String id,
      required final int amountMinorUnits,
      required final String merchant,
      required final String sourceBank,
      required final String sourcePackage,
      required final ParsedBankTxType transactionType,
      required final String rawText,
      final String? suggestedCategoryId,
      required final DraftStatus status,
      required final DateTime occurredAt,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$DraftTransactionEntityImpl;
  const _DraftTransactionEntity._() : super._();

  @override
  String get id;
  @override
  int get amountMinorUnits;
  @override
  String get merchant;
  @override
  String get sourceBank;
  @override
  String get sourcePackage;
  @override
  ParsedBankTxType get transactionType;
  @override
  String get rawText;
  @override
  String? get suggestedCategoryId;
  @override
  DraftStatus get status;
  @override
  DateTime get occurredAt;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$DraftTransactionEntityImplCopyWith<_$DraftTransactionEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
