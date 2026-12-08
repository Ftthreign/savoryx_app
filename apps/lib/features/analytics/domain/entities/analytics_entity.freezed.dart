// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analytics_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AnalyticsCategorySliceEntity {
  String get categoryId => throw _privateConstructorUsedError;
  String get categoryName => throw _privateConstructorUsedError;
  String get colorHex => throw _privateConstructorUsedError;
  int get amountMinorUnits => throw _privateConstructorUsedError;
  int get transactionCount => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AnalyticsCategorySliceEntityCopyWith<AnalyticsCategorySliceEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnalyticsCategorySliceEntityCopyWith<$Res> {
  factory $AnalyticsCategorySliceEntityCopyWith(
          AnalyticsCategorySliceEntity value,
          $Res Function(AnalyticsCategorySliceEntity) then) =
      _$AnalyticsCategorySliceEntityCopyWithImpl<$Res,
          AnalyticsCategorySliceEntity>;
  @useResult
  $Res call(
      {String categoryId,
      String categoryName,
      String colorHex,
      int amountMinorUnits,
      int transactionCount});
}

/// @nodoc
class _$AnalyticsCategorySliceEntityCopyWithImpl<$Res,
        $Val extends AnalyticsCategorySliceEntity>
    implements $AnalyticsCategorySliceEntityCopyWith<$Res> {
  _$AnalyticsCategorySliceEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? categoryName = null,
    Object? colorHex = null,
    Object? amountMinorUnits = null,
    Object? transactionCount = null,
  }) {
    return _then(_value.copyWith(
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      transactionCount: null == transactionCount
          ? _value.transactionCount
          : transactionCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AnalyticsCategorySliceEntityImplCopyWith<$Res>
    implements $AnalyticsCategorySliceEntityCopyWith<$Res> {
  factory _$$AnalyticsCategorySliceEntityImplCopyWith(
          _$AnalyticsCategorySliceEntityImpl value,
          $Res Function(_$AnalyticsCategorySliceEntityImpl) then) =
      __$$AnalyticsCategorySliceEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String categoryId,
      String categoryName,
      String colorHex,
      int amountMinorUnits,
      int transactionCount});
}

/// @nodoc
class __$$AnalyticsCategorySliceEntityImplCopyWithImpl<$Res>
    extends _$AnalyticsCategorySliceEntityCopyWithImpl<$Res,
        _$AnalyticsCategorySliceEntityImpl>
    implements _$$AnalyticsCategorySliceEntityImplCopyWith<$Res> {
  __$$AnalyticsCategorySliceEntityImplCopyWithImpl(
      _$AnalyticsCategorySliceEntityImpl _value,
      $Res Function(_$AnalyticsCategorySliceEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? categoryName = null,
    Object? colorHex = null,
    Object? amountMinorUnits = null,
    Object? transactionCount = null,
  }) {
    return _then(_$AnalyticsCategorySliceEntityImpl(
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryName: null == categoryName
          ? _value.categoryName
          : categoryName // ignore: cast_nullable_to_non_nullable
              as String,
      colorHex: null == colorHex
          ? _value.colorHex
          : colorHex // ignore: cast_nullable_to_non_nullable
              as String,
      amountMinorUnits: null == amountMinorUnits
          ? _value.amountMinorUnits
          : amountMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      transactionCount: null == transactionCount
          ? _value.transactionCount
          : transactionCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$AnalyticsCategorySliceEntityImpl
    implements _AnalyticsCategorySliceEntity {
  const _$AnalyticsCategorySliceEntityImpl(
      {required this.categoryId,
      required this.categoryName,
      required this.colorHex,
      required this.amountMinorUnits,
      required this.transactionCount});

  @override
  final String categoryId;
  @override
  final String categoryName;
  @override
  final String colorHex;
  @override
  final int amountMinorUnits;
  @override
  final int transactionCount;

  @override
  String toString() {
    return 'AnalyticsCategorySliceEntity(categoryId: $categoryId, categoryName: $categoryName, colorHex: $colorHex, amountMinorUnits: $amountMinorUnits, transactionCount: $transactionCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsCategorySliceEntityImpl &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.categoryName, categoryName) ||
                other.categoryName == categoryName) &&
            (identical(other.colorHex, colorHex) ||
                other.colorHex == colorHex) &&
            (identical(other.amountMinorUnits, amountMinorUnits) ||
                other.amountMinorUnits == amountMinorUnits) &&
            (identical(other.transactionCount, transactionCount) ||
                other.transactionCount == transactionCount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, categoryId, categoryName,
      colorHex, amountMinorUnits, transactionCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsCategorySliceEntityImplCopyWith<
          _$AnalyticsCategorySliceEntityImpl>
      get copyWith => __$$AnalyticsCategorySliceEntityImplCopyWithImpl<
          _$AnalyticsCategorySliceEntityImpl>(this, _$identity);
}

abstract class _AnalyticsCategorySliceEntity
    implements AnalyticsCategorySliceEntity {
  const factory _AnalyticsCategorySliceEntity(
          {required final String categoryId,
          required final String categoryName,
          required final String colorHex,
          required final int amountMinorUnits,
          required final int transactionCount}) =
      _$AnalyticsCategorySliceEntityImpl;

  @override
  String get categoryId;
  @override
  String get categoryName;
  @override
  String get colorHex;
  @override
  int get amountMinorUnits;
  @override
  int get transactionCount;
  @override
  @JsonKey(ignore: true)
  _$$AnalyticsCategorySliceEntityImplCopyWith<
          _$AnalyticsCategorySliceEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$FinancialVelocityEntity {
  int get totalExpenseMinorUnits => throw _privateConstructorUsedError;
  int get totalIncomeMinorUnits => throw _privateConstructorUsedError;
  int get totalBudgetMinorUnits => throw _privateConstructorUsedError;
  int get velocityBasisPoints => throw _privateConstructorUsedError;
  int get savingsRateBasisPoints => throw _privateConstructorUsedError;
  bool get hasBudgetBaseline => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $FinancialVelocityEntityCopyWith<FinancialVelocityEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FinancialVelocityEntityCopyWith<$Res> {
  factory $FinancialVelocityEntityCopyWith(FinancialVelocityEntity value,
          $Res Function(FinancialVelocityEntity) then) =
      _$FinancialVelocityEntityCopyWithImpl<$Res, FinancialVelocityEntity>;
  @useResult
  $Res call(
      {int totalExpenseMinorUnits,
      int totalIncomeMinorUnits,
      int totalBudgetMinorUnits,
      int velocityBasisPoints,
      int savingsRateBasisPoints,
      bool hasBudgetBaseline});
}

/// @nodoc
class _$FinancialVelocityEntityCopyWithImpl<$Res,
        $Val extends FinancialVelocityEntity>
    implements $FinancialVelocityEntityCopyWith<$Res> {
  _$FinancialVelocityEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalExpenseMinorUnits = null,
    Object? totalIncomeMinorUnits = null,
    Object? totalBudgetMinorUnits = null,
    Object? velocityBasisPoints = null,
    Object? savingsRateBasisPoints = null,
    Object? hasBudgetBaseline = null,
  }) {
    return _then(_value.copyWith(
      totalExpenseMinorUnits: null == totalExpenseMinorUnits
          ? _value.totalExpenseMinorUnits
          : totalExpenseMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      totalIncomeMinorUnits: null == totalIncomeMinorUnits
          ? _value.totalIncomeMinorUnits
          : totalIncomeMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      totalBudgetMinorUnits: null == totalBudgetMinorUnits
          ? _value.totalBudgetMinorUnits
          : totalBudgetMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      velocityBasisPoints: null == velocityBasisPoints
          ? _value.velocityBasisPoints
          : velocityBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
      savingsRateBasisPoints: null == savingsRateBasisPoints
          ? _value.savingsRateBasisPoints
          : savingsRateBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
      hasBudgetBaseline: null == hasBudgetBaseline
          ? _value.hasBudgetBaseline
          : hasBudgetBaseline // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FinancialVelocityEntityImplCopyWith<$Res>
    implements $FinancialVelocityEntityCopyWith<$Res> {
  factory _$$FinancialVelocityEntityImplCopyWith(
          _$FinancialVelocityEntityImpl value,
          $Res Function(_$FinancialVelocityEntityImpl) then) =
      __$$FinancialVelocityEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalExpenseMinorUnits,
      int totalIncomeMinorUnits,
      int totalBudgetMinorUnits,
      int velocityBasisPoints,
      int savingsRateBasisPoints,
      bool hasBudgetBaseline});
}

/// @nodoc
class __$$FinancialVelocityEntityImplCopyWithImpl<$Res>
    extends _$FinancialVelocityEntityCopyWithImpl<$Res,
        _$FinancialVelocityEntityImpl>
    implements _$$FinancialVelocityEntityImplCopyWith<$Res> {
  __$$FinancialVelocityEntityImplCopyWithImpl(
      _$FinancialVelocityEntityImpl _value,
      $Res Function(_$FinancialVelocityEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalExpenseMinorUnits = null,
    Object? totalIncomeMinorUnits = null,
    Object? totalBudgetMinorUnits = null,
    Object? velocityBasisPoints = null,
    Object? savingsRateBasisPoints = null,
    Object? hasBudgetBaseline = null,
  }) {
    return _then(_$FinancialVelocityEntityImpl(
      totalExpenseMinorUnits: null == totalExpenseMinorUnits
          ? _value.totalExpenseMinorUnits
          : totalExpenseMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      totalIncomeMinorUnits: null == totalIncomeMinorUnits
          ? _value.totalIncomeMinorUnits
          : totalIncomeMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      totalBudgetMinorUnits: null == totalBudgetMinorUnits
          ? _value.totalBudgetMinorUnits
          : totalBudgetMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      velocityBasisPoints: null == velocityBasisPoints
          ? _value.velocityBasisPoints
          : velocityBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
      savingsRateBasisPoints: null == savingsRateBasisPoints
          ? _value.savingsRateBasisPoints
          : savingsRateBasisPoints // ignore: cast_nullable_to_non_nullable
              as int,
      hasBudgetBaseline: null == hasBudgetBaseline
          ? _value.hasBudgetBaseline
          : hasBudgetBaseline // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$FinancialVelocityEntityImpl implements _FinancialVelocityEntity {
  const _$FinancialVelocityEntityImpl(
      {required this.totalExpenseMinorUnits,
      required this.totalIncomeMinorUnits,
      required this.totalBudgetMinorUnits,
      required this.velocityBasisPoints,
      required this.savingsRateBasisPoints,
      this.hasBudgetBaseline = false});

  @override
  final int totalExpenseMinorUnits;
  @override
  final int totalIncomeMinorUnits;
  @override
  final int totalBudgetMinorUnits;
  @override
  final int velocityBasisPoints;
  @override
  final int savingsRateBasisPoints;
  @override
  @JsonKey()
  final bool hasBudgetBaseline;

  @override
  String toString() {
    return 'FinancialVelocityEntity(totalExpenseMinorUnits: $totalExpenseMinorUnits, totalIncomeMinorUnits: $totalIncomeMinorUnits, totalBudgetMinorUnits: $totalBudgetMinorUnits, velocityBasisPoints: $velocityBasisPoints, savingsRateBasisPoints: $savingsRateBasisPoints, hasBudgetBaseline: $hasBudgetBaseline)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FinancialVelocityEntityImpl &&
            (identical(other.totalExpenseMinorUnits, totalExpenseMinorUnits) ||
                other.totalExpenseMinorUnits == totalExpenseMinorUnits) &&
            (identical(other.totalIncomeMinorUnits, totalIncomeMinorUnits) ||
                other.totalIncomeMinorUnits == totalIncomeMinorUnits) &&
            (identical(other.totalBudgetMinorUnits, totalBudgetMinorUnits) ||
                other.totalBudgetMinorUnits == totalBudgetMinorUnits) &&
            (identical(other.velocityBasisPoints, velocityBasisPoints) ||
                other.velocityBasisPoints == velocityBasisPoints) &&
            (identical(other.savingsRateBasisPoints, savingsRateBasisPoints) ||
                other.savingsRateBasisPoints == savingsRateBasisPoints) &&
            (identical(other.hasBudgetBaseline, hasBudgetBaseline) ||
                other.hasBudgetBaseline == hasBudgetBaseline));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      totalExpenseMinorUnits,
      totalIncomeMinorUnits,
      totalBudgetMinorUnits,
      velocityBasisPoints,
      savingsRateBasisPoints,
      hasBudgetBaseline);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$FinancialVelocityEntityImplCopyWith<_$FinancialVelocityEntityImpl>
      get copyWith => __$$FinancialVelocityEntityImplCopyWithImpl<
          _$FinancialVelocityEntityImpl>(this, _$identity);
}

abstract class _FinancialVelocityEntity implements FinancialVelocityEntity {
  const factory _FinancialVelocityEntity(
      {required final int totalExpenseMinorUnits,
      required final int totalIncomeMinorUnits,
      required final int totalBudgetMinorUnits,
      required final int velocityBasisPoints,
      required final int savingsRateBasisPoints,
      final bool hasBudgetBaseline}) = _$FinancialVelocityEntityImpl;

  @override
  int get totalExpenseMinorUnits;
  @override
  int get totalIncomeMinorUnits;
  @override
  int get totalBudgetMinorUnits;
  @override
  int get velocityBasisPoints;
  @override
  int get savingsRateBasisPoints;
  @override
  bool get hasBudgetBaseline;
  @override
  @JsonKey(ignore: true)
  _$$FinancialVelocityEntityImplCopyWith<_$FinancialVelocityEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$AnalyticsSummaryEntity {
  AnalyticsPeriod get period => throw _privateConstructorUsedError;
  List<AnalyticsCategorySliceEntity> get slices =>
      throw _privateConstructorUsedError;
  FinancialVelocityEntity get velocity => throw _privateConstructorUsedError;
  int get totalExpenseMinorUnits => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AnalyticsSummaryEntityCopyWith<AnalyticsSummaryEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnalyticsSummaryEntityCopyWith<$Res> {
  factory $AnalyticsSummaryEntityCopyWith(AnalyticsSummaryEntity value,
          $Res Function(AnalyticsSummaryEntity) then) =
      _$AnalyticsSummaryEntityCopyWithImpl<$Res, AnalyticsSummaryEntity>;
  @useResult
  $Res call(
      {AnalyticsPeriod period,
      List<AnalyticsCategorySliceEntity> slices,
      FinancialVelocityEntity velocity,
      int totalExpenseMinorUnits});

  $FinancialVelocityEntityCopyWith<$Res> get velocity;
}

/// @nodoc
class _$AnalyticsSummaryEntityCopyWithImpl<$Res,
        $Val extends AnalyticsSummaryEntity>
    implements $AnalyticsSummaryEntityCopyWith<$Res> {
  _$AnalyticsSummaryEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? slices = null,
    Object? velocity = null,
    Object? totalExpenseMinorUnits = null,
  }) {
    return _then(_value.copyWith(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as AnalyticsPeriod,
      slices: null == slices
          ? _value.slices
          : slices // ignore: cast_nullable_to_non_nullable
              as List<AnalyticsCategorySliceEntity>,
      velocity: null == velocity
          ? _value.velocity
          : velocity // ignore: cast_nullable_to_non_nullable
              as FinancialVelocityEntity,
      totalExpenseMinorUnits: null == totalExpenseMinorUnits
          ? _value.totalExpenseMinorUnits
          : totalExpenseMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $FinancialVelocityEntityCopyWith<$Res> get velocity {
    return $FinancialVelocityEntityCopyWith<$Res>(_value.velocity, (value) {
      return _then(_value.copyWith(velocity: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AnalyticsSummaryEntityImplCopyWith<$Res>
    implements $AnalyticsSummaryEntityCopyWith<$Res> {
  factory _$$AnalyticsSummaryEntityImplCopyWith(
          _$AnalyticsSummaryEntityImpl value,
          $Res Function(_$AnalyticsSummaryEntityImpl) then) =
      __$$AnalyticsSummaryEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {AnalyticsPeriod period,
      List<AnalyticsCategorySliceEntity> slices,
      FinancialVelocityEntity velocity,
      int totalExpenseMinorUnits});

  @override
  $FinancialVelocityEntityCopyWith<$Res> get velocity;
}

/// @nodoc
class __$$AnalyticsSummaryEntityImplCopyWithImpl<$Res>
    extends _$AnalyticsSummaryEntityCopyWithImpl<$Res,
        _$AnalyticsSummaryEntityImpl>
    implements _$$AnalyticsSummaryEntityImplCopyWith<$Res> {
  __$$AnalyticsSummaryEntityImplCopyWithImpl(
      _$AnalyticsSummaryEntityImpl _value,
      $Res Function(_$AnalyticsSummaryEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? slices = null,
    Object? velocity = null,
    Object? totalExpenseMinorUnits = null,
  }) {
    return _then(_$AnalyticsSummaryEntityImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as AnalyticsPeriod,
      slices: null == slices
          ? _value._slices
          : slices // ignore: cast_nullable_to_non_nullable
              as List<AnalyticsCategorySliceEntity>,
      velocity: null == velocity
          ? _value.velocity
          : velocity // ignore: cast_nullable_to_non_nullable
              as FinancialVelocityEntity,
      totalExpenseMinorUnits: null == totalExpenseMinorUnits
          ? _value.totalExpenseMinorUnits
          : totalExpenseMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$AnalyticsSummaryEntityImpl implements _AnalyticsSummaryEntity {
  const _$AnalyticsSummaryEntityImpl(
      {required this.period,
      required final List<AnalyticsCategorySliceEntity> slices,
      required this.velocity,
      required this.totalExpenseMinorUnits})
      : _slices = slices;

  @override
  final AnalyticsPeriod period;
  final List<AnalyticsCategorySliceEntity> _slices;
  @override
  List<AnalyticsCategorySliceEntity> get slices {
    if (_slices is EqualUnmodifiableListView) return _slices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_slices);
  }

  @override
  final FinancialVelocityEntity velocity;
  @override
  final int totalExpenseMinorUnits;

  @override
  String toString() {
    return 'AnalyticsSummaryEntity(period: $period, slices: $slices, velocity: $velocity, totalExpenseMinorUnits: $totalExpenseMinorUnits)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsSummaryEntityImpl &&
            (identical(other.period, period) || other.period == period) &&
            const DeepCollectionEquality().equals(other._slices, _slices) &&
            (identical(other.velocity, velocity) ||
                other.velocity == velocity) &&
            (identical(other.totalExpenseMinorUnits, totalExpenseMinorUnits) ||
                other.totalExpenseMinorUnits == totalExpenseMinorUnits));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      const DeepCollectionEquality().hash(_slices),
      velocity,
      totalExpenseMinorUnits);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsSummaryEntityImplCopyWith<_$AnalyticsSummaryEntityImpl>
      get copyWith => __$$AnalyticsSummaryEntityImplCopyWithImpl<
          _$AnalyticsSummaryEntityImpl>(this, _$identity);
}

abstract class _AnalyticsSummaryEntity implements AnalyticsSummaryEntity {
  const factory _AnalyticsSummaryEntity(
          {required final AnalyticsPeriod period,
          required final List<AnalyticsCategorySliceEntity> slices,
          required final FinancialVelocityEntity velocity,
          required final int totalExpenseMinorUnits}) =
      _$AnalyticsSummaryEntityImpl;

  @override
  AnalyticsPeriod get period;
  @override
  List<AnalyticsCategorySliceEntity> get slices;
  @override
  FinancialVelocityEntity get velocity;
  @override
  int get totalExpenseMinorUnits;
  @override
  @JsonKey(ignore: true)
  _$$AnalyticsSummaryEntityImplCopyWith<_$AnalyticsSummaryEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
