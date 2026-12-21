// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'regret_audit_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DueRegretTransactionEntity {
  String get transactionId => throw _privateConstructorUsedError;
  int get amountMinorUnits => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  DateTime get transactionTime => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $DueRegretTransactionEntityCopyWith<DueRegretTransactionEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DueRegretTransactionEntityCopyWith<$Res> {
  factory $DueRegretTransactionEntityCopyWith(DueRegretTransactionEntity value,
          $Res Function(DueRegretTransactionEntity) then) =
      _$DueRegretTransactionEntityCopyWithImpl<$Res,
          DueRegretTransactionEntity>;
  @useResult
  $Res call(
      {String transactionId,
      int amountMinorUnits,
      String currency,
      String categoryName,
      String? note,
      DateTime transactionTime});
}

/// @nodoc
class _$DueRegretTransactionEntityCopyWithImpl<$Res,
        $Val extends DueRegretTransactionEntity>
    implements $DueRegretTransactionEntityCopyWith<$Res> {
  _$DueRegretTransactionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transactionId = null,
    Object? amountMinorUnits = null,
    Object? currency = null,
    Object? categoryName = null,
    Object? note = freezed,
    Object? transactionTime = null,
  }) {
    return _then(_value.copyWith(
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      transactionTime: null == transactionTime
          ? _value.transactionTime
          : transactionTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DueRegretTransactionEntityImplCopyWith<$Res>
    implements $DueRegretTransactionEntityCopyWith<$Res> {
  factory _$$DueRegretTransactionEntityImplCopyWith(
          _$DueRegretTransactionEntityImpl value,
          $Res Function(_$DueRegretTransactionEntityImpl) then) =
      __$$DueRegretTransactionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String transactionId,
      int amountMinorUnits,
      String currency,
      String categoryName,
      String? note,
      DateTime transactionTime});
}

/// @nodoc
class __$$DueRegretTransactionEntityImplCopyWithImpl<$Res>
    extends _$DueRegretTransactionEntityCopyWithImpl<$Res,
        _$DueRegretTransactionEntityImpl>
    implements _$$DueRegretTransactionEntityImplCopyWith<$Res> {
  __$$DueRegretTransactionEntityImplCopyWithImpl(
      _$DueRegretTransactionEntityImpl _value,
      $Res Function(_$DueRegretTransactionEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transactionId = null,
    Object? amountMinorUnits = null,
    Object? currency = null,
    Object? categoryName = null,
    Object? note = freezed,
    Object? transactionTime = null,
  }) {
    return _then(_$DueRegretTransactionEntityImpl(
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      currency: null == currency
          ? _value.currency
          : currency // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      transactionTime: null == transactionTime
          ? _value.transactionTime
          : transactionTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$DueRegretTransactionEntityImpl implements _DueRegretTransactionEntity {
  const _$DueRegretTransactionEntityImpl(
      {required this.transactionId,
      required this.amountMinorUnits,
      required this.currency,
      required this.categoryName,
      this.note,
      required this.transactionTime});

  @override
  final String transactionId;
  @override
  final int amountMinorUnits;
  @override
  final String currency;
  @override
  final String categoryName;
  @override
  final String? note;
  @override
  final DateTime transactionTime;

  @override
  String toString() {
    return 'DueRegretTransactionEntity(transactionId: $transactionId, amountMinorUnits: $amountMinorUnits, currency: $currency, categoryName: $categoryName, note: $note, transactionTime: $transactionTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DueRegretTransactionEntityImpl &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.amountMinorUnits, amountMinorUnits) ||
                other.amountMinorUnits == amountMinorUnits) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.transactionTime, transactionTime) ||
                other.transactionTime == transactionTime));
  }

  @override
  int get hashCode => Object.hash(runtimeType, transactionId, amountMinorUnits,
      currency, categoryName, note, transactionTime);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DueRegretTransactionEntityImplCopyWith<_$DueRegretTransactionEntityImpl>
      get copyWith => __$$DueRegretTransactionEntityImplCopyWithImpl<
          _$DueRegretTransactionEntityImpl>(this, _$identity);
}

abstract class _DueRegretTransactionEntity
    implements DueRegretTransactionEntity {
  const factory _DueRegretTransactionEntity(
          {required final String transactionId,
          required final int amountMinorUnits,
          required final String currency,
          required final String categoryName,
          final String? note,
          required final DateTime transactionTime}) =
      _$DueRegretTransactionEntityImpl;

  @override
  String get transactionId;
  @override
  int get amountMinorUnits;
  @override
  String get currency;
  @override
  String get categoryName;
  @override
  String? get note;
  @override
  DateTime get transactionTime;
  @override
  @JsonKey(ignore: true)
  _$$DueRegretTransactionEntityImplCopyWith<_$DueRegretTransactionEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RegretAuditRecordEntity {
  String get id => throw _privateConstructorUsedError;
  String get transactionId => throw _privateConstructorUsedError;
  RegretVerdict get verdict => throw _privateConstructorUsedError;
  String? get reflectionNote => throw _privateConstructorUsedError;
  DateTime get auditedAt => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $RegretAuditRecordEntityCopyWith<RegretAuditRecordEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegretAuditRecordEntityCopyWith<$Res> {
  factory $RegretAuditRecordEntityCopyWith(RegretAuditRecordEntity value,
          $Res Function(RegretAuditRecordEntity) then) =
      _$RegretAuditRecordEntityCopyWithImpl<$Res, RegretAuditRecordEntity>;
  @useResult
  $Res call(
      {String id,
      String transactionId,
      RegretVerdict verdict,
      String? reflectionNote,
      DateTime auditedAt});
}

/// @nodoc
class _$RegretAuditRecordEntityCopyWithImpl<$Res,
        $Val extends RegretAuditRecordEntity>
    implements $RegretAuditRecordEntityCopyWith<$Res> {
  _$RegretAuditRecordEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? transactionId = null,
    Object? verdict = null,
    Object? reflectionNote = freezed,
    Object? auditedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      verdict: null == verdict
          ? _value.verdict
          : verdict // ignore: cast_nullable_to_non_nullable
              as RegretVerdict,
      reflectionNote: freezed == reflectionNote
          ? _value.reflectionNote
          : reflectionNote // ignore: cast_nullable_to_non_nullable
              as String?,
      auditedAt: null == auditedAt
          ? _value.auditedAt
          : auditedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RegretAuditRecordEntityImplCopyWith<$Res>
    implements $RegretAuditRecordEntityCopyWith<$Res> {
  factory _$$RegretAuditRecordEntityImplCopyWith(
          _$RegretAuditRecordEntityImpl value,
          $Res Function(_$RegretAuditRecordEntityImpl) then) =
      __$$RegretAuditRecordEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String transactionId,
      RegretVerdict verdict,
      String? reflectionNote,
      DateTime auditedAt});
}

/// @nodoc
class __$$RegretAuditRecordEntityImplCopyWithImpl<$Res>
    extends _$RegretAuditRecordEntityCopyWithImpl<$Res,
        _$RegretAuditRecordEntityImpl>
    implements _$$RegretAuditRecordEntityImplCopyWith<$Res> {
  __$$RegretAuditRecordEntityImplCopyWithImpl(
      _$RegretAuditRecordEntityImpl _value,
      $Res Function(_$RegretAuditRecordEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? transactionId = null,
    Object? verdict = null,
    Object? reflectionNote = freezed,
    Object? auditedAt = null,
  }) {
    return _then(_$RegretAuditRecordEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      verdict: null == verdict
          ? _value.verdict
          : verdict // ignore: cast_nullable_to_non_nullable
              as RegretVerdict,
      reflectionNote: freezed == reflectionNote
          ? _value.reflectionNote
          : reflectionNote // ignore: cast_nullable_to_non_nullable
              as String?,
      auditedAt: null == auditedAt
          ? _value.auditedAt
          : auditedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$RegretAuditRecordEntityImpl implements _RegretAuditRecordEntity {
  const _$RegretAuditRecordEntityImpl(
      {required this.id,
      required this.transactionId,
      required this.verdict,
      this.reflectionNote,
      required this.auditedAt});

  @override
  final String id;
  @override
  final String transactionId;
  @override
  final RegretVerdict verdict;
  @override
  final String? reflectionNote;
  @override
  final DateTime auditedAt;

  @override
  String toString() {
    return 'RegretAuditRecordEntity(id: $id, transactionId: $transactionId, verdict: $verdict, reflectionNote: $reflectionNote, auditedAt: $auditedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegretAuditRecordEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.verdict, verdict) || other.verdict == verdict) &&
            (identical(other.reflectionNote, reflectionNote) ||
                other.reflectionNote == reflectionNote) &&
            (identical(other.auditedAt, auditedAt) ||
                other.auditedAt == auditedAt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, transactionId, verdict, reflectionNote, auditedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RegretAuditRecordEntityImplCopyWith<_$RegretAuditRecordEntityImpl>
      get copyWith => __$$RegretAuditRecordEntityImplCopyWithImpl<
          _$RegretAuditRecordEntityImpl>(this, _$identity);
}

abstract class _RegretAuditRecordEntity implements RegretAuditRecordEntity {
  const factory _RegretAuditRecordEntity(
      {required final String id,
      required final String transactionId,
      required final RegretVerdict verdict,
      final String? reflectionNote,
      required final DateTime auditedAt}) = _$RegretAuditRecordEntityImpl;

  @override
  String get id;
  @override
  String get transactionId;
  @override
  RegretVerdict get verdict;
  @override
  String? get reflectionNote;
  @override
  DateTime get auditedAt;
  @override
  @JsonKey(ignore: true)
  _$$RegretAuditRecordEntityImplCopyWith<_$RegretAuditRecordEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RegretAuditSummaryEntity {
  int get totalAudited => throw _privateConstructorUsedError;
  int get satisfiedCount => throw _privateConstructorUsedError;
  int get neutralCount => throw _privateConstructorUsedError;
  int get regretCount => throw _privateConstructorUsedError;
  int get satisfactionRateBasisPoints => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $RegretAuditSummaryEntityCopyWith<RegretAuditSummaryEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegretAuditSummaryEntityCopyWith<$Res> {
  factory $RegretAuditSummaryEntityCopyWith(RegretAuditSummaryEntity value,
          $Res Function(RegretAuditSummaryEntity) then) =
      _$RegretAuditSummaryEntityCopyWithImpl<$Res, RegretAuditSummaryEntity>;
  @useResult
  $Res call(
      {int totalAudited,
      int satisfiedCount,
      int neutralCount,
      int regretCount,
      int satisfactionRateBasisPoints});
}

/// @nodoc
class _$RegretAuditSummaryEntityCopyWithImpl<$Res,
        $Val extends RegretAuditSummaryEntity>
    implements $RegretAuditSummaryEntityCopyWith<$Res> {
  _$RegretAuditSummaryEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalAudited = null,
    Object? satisfiedCount = null,
    Object? neutralCount = null,
    Object? regretCount = null,
    Object? satisfactionRateBasisPoints = null,
  }) {
    return _then(_value.copyWith(
      totalAudited: null == totalAudited
          ? _value.totalAudited
          : totalAudited // ignore: cast_nullable_to_non_nullable
              as int,
      satisfiedCount: null == satisfiedCount
          ? _value.satisfiedCount
          : satisfiedCount // ignore: cast_nullable_to_non_nullable
              as int,
      neutralCount: null == neutralCount
          ? _value.neutralCount
          : neutralCount // ignore: cast_nullable_to_non_nullable
              as int,
      regretCount: null == regretCount
          ? _value.regretCount
          : regretCount // ignore: cast_nullable_to_non_nullable
              as int,
      satisfactionRateBasisPoints: null == satisfactionRateBasisPoints
          ? _value.satisfactionRateBasisPoints
          : satisfactionRateBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RegretAuditSummaryEntityImplCopyWith<$Res>
    implements $RegretAuditSummaryEntityCopyWith<$Res> {
  factory _$$RegretAuditSummaryEntityImplCopyWith(
          _$RegretAuditSummaryEntityImpl value,
          $Res Function(_$RegretAuditSummaryEntityImpl) then) =
      __$$RegretAuditSummaryEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalAudited,
      int satisfiedCount,
      int neutralCount,
      int regretCount,
      int satisfactionRateBasisPoints});
}

/// @nodoc
class __$$RegretAuditSummaryEntityImplCopyWithImpl<$Res>
    extends _$RegretAuditSummaryEntityCopyWithImpl<$Res,
        _$RegretAuditSummaryEntityImpl>
    implements _$$RegretAuditSummaryEntityImplCopyWith<$Res> {
  __$$RegretAuditSummaryEntityImplCopyWithImpl(
      _$RegretAuditSummaryEntityImpl _value,
      $Res Function(_$RegretAuditSummaryEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalAudited = null,
    Object? satisfiedCount = null,
    Object? neutralCount = null,
    Object? regretCount = null,
    Object? satisfactionRateBasisPoints = null,
  }) {
    return _then(_$RegretAuditSummaryEntityImpl(
      totalAudited: null == totalAudited
          ? _value.totalAudited
          : totalAudited // ignore: cast_nullable_to_non_nullable
              as int,
      satisfiedCount: null == satisfiedCount
          ? _value.satisfiedCount
          : satisfiedCount // ignore: cast_nullable_to_non_nullable
              as int,
      neutralCount: null == neutralCount
          ? _value.neutralCount
          : neutralCount // ignore: cast_nullable_to_non_nullable
              as int,
      regretCount: null == regretCount
          ? _value.regretCount
          : regretCount // ignore: cast_nullable_to_non_nullable
              as int,
      satisfactionRateBasisPoints: null == satisfactionRateBasisPoints
          ? _value.satisfactionRateBasisPoints
          : satisfactionRateBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$RegretAuditSummaryEntityImpl implements _RegretAuditSummaryEntity {
  const _$RegretAuditSummaryEntityImpl(
      {required this.totalAudited,
      required this.satisfiedCount,
      required this.neutralCount,
      required this.regretCount,
      required this.satisfactionRateBasisPoints});

  @override
  final int totalAudited;
  @override
  final int satisfiedCount;
  @override
  final int neutralCount;
  @override
  final int regretCount;
  @override
  final int satisfactionRateBasisPoints;

  @override
  String toString() {
    return 'RegretAuditSummaryEntity(totalAudited: $totalAudited, satisfiedCount: $satisfiedCount, neutralCount: $neutralCount, regretCount: $regretCount, satisfactionRateBasisPoints: $satisfactionRateBasisPoints)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegretAuditSummaryEntityImpl &&
            (identical(other.totalAudited, totalAudited) ||
                other.totalAudited == totalAudited) &&
            (identical(other.satisfiedCount, satisfiedCount) ||
                other.satisfiedCount == satisfiedCount) &&
            (identical(other.neutralCount, neutralCount) ||
                other.neutralCount == neutralCount) &&
            (identical(other.regretCount, regretCount) ||
                other.regretCount == regretCount) &&
            (identical(other.satisfactionRateBasisPoints,
                    satisfactionRateBasisPoints) ||
                other.satisfactionRateBasisPoints ==
                    satisfactionRateBasisPoints));
  }

  @override
  int get hashCode => Object.hash(runtimeType, totalAudited, satisfiedCount,
      neutralCount, regretCount, satisfactionRateBasisPoints);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RegretAuditSummaryEntityImplCopyWith<_$RegretAuditSummaryEntityImpl>
      get copyWith => __$$RegretAuditSummaryEntityImplCopyWithImpl<
          _$RegretAuditSummaryEntityImpl>(this, _$identity);
}

abstract class _RegretAuditSummaryEntity implements RegretAuditSummaryEntity {
  const factory _RegretAuditSummaryEntity(
          {required final int totalAudited,
          required final int satisfiedCount,
          required final int neutralCount,
          required final int regretCount,
          required final int satisfactionRateBasisPoints}) =
      _$RegretAuditSummaryEntityImpl;

  @override
  int get totalAudited;
  @override
  int get satisfiedCount;
  @override
  int get neutralCount;
  @override
  int get regretCount;
  @override
  int get satisfactionRateBasisPoints;
  @override
  @JsonKey(ignore: true)
  _$$RegretAuditSummaryEntityImplCopyWith<_$RegretAuditSummaryEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
