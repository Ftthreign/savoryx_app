// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BudgetEntity {
  String get id => throw _privateConstructorUsedError;
  String get categoryId => throw _privateConstructorUsedError;
  String get period => throw _privateConstructorUsedError;
  BigInt get allocatedAmount => throw _privateConstructorUsedError;
  BigInt get spentAmount => throw _privateConstructorUsedError;
  BigInt get rolloverAmount => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get deletedAt => throw _privateConstructorUsedError;
  bool get isSynced => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $BudgetEntityCopyWith<BudgetEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetEntityCopyWith<$Res> {
  factory $BudgetEntityCopyWith(
          BudgetEntity value, $Res Function(BudgetEntity) then) =
      _$BudgetEntityCopyWithImpl<$Res, BudgetEntity>;
  @useResult
  $Res call(
      {String id,
      String categoryId,
      String period,
      BigInt allocatedAmount,
      BigInt spentAmount,
      BigInt rolloverAmount,
      bool isActive,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? deletedAt,
      bool isSynced});
}

/// @nodoc
class _$BudgetEntityCopyWithImpl<$Res, $Val extends BudgetEntity>
    implements $BudgetEntityCopyWith<$Res> {
  _$BudgetEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? categoryId = null,
    Object? period = null,
    Object? allocatedAmount = null,
    Object? spentAmount = null,
    Object? rolloverAmount = null,
    Object? isActive = null,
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
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      allocatedAmount: null == allocatedAmount
          ? _value.allocatedAmount
          : allocatedAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      spentAmount: null == spentAmount
          ? _value.spentAmount
          : spentAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      rolloverAmount: null == rolloverAmount
          ? _value.rolloverAmount
          : rolloverAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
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
abstract class _$$BudgetEntityImplCopyWith<$Res>
    implements $BudgetEntityCopyWith<$Res> {
  factory _$$BudgetEntityImplCopyWith(
          _$BudgetEntityImpl value, $Res Function(_$BudgetEntityImpl) then) =
      __$$BudgetEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String categoryId,
      String period,
      BigInt allocatedAmount,
      BigInt spentAmount,
      BigInt rolloverAmount,
      bool isActive,
      DateTime createdAt,
      DateTime updatedAt,
      DateTime? deletedAt,
      bool isSynced});
}

/// @nodoc
class __$$BudgetEntityImplCopyWithImpl<$Res>
    extends _$BudgetEntityCopyWithImpl<$Res, _$BudgetEntityImpl>
    implements _$$BudgetEntityImplCopyWith<$Res> {
  __$$BudgetEntityImplCopyWithImpl(
      _$BudgetEntityImpl _value, $Res Function(_$BudgetEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? categoryId = null,
    Object? period = null,
    Object? allocatedAmount = null,
    Object? spentAmount = null,
    Object? rolloverAmount = null,
    Object? isActive = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
    Object? isSynced = null,
  }) {
    return _then(_$BudgetEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: null == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String,
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      allocatedAmount: null == allocatedAmount
          ? _value.allocatedAmount
          : allocatedAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      spentAmount: null == spentAmount
          ? _value.spentAmount
          : spentAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      rolloverAmount: null == rolloverAmount
          ? _value.rolloverAmount
          : rolloverAmount // ignore: cast_nullable_to_non_nullable
              as BigInt,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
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

class _$BudgetEntityImpl extends _BudgetEntity {
  const _$BudgetEntityImpl(
      {required this.id,
      required this.categoryId,
      required this.period,
      required this.allocatedAmount,
      required this.spentAmount,
      required this.rolloverAmount,
      this.isActive = true,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt,
      this.isSynced = false})
      : super._();

  @override
  final String id;
  @override
  final String categoryId;
  @override
  final String period;
  @override
  final BigInt allocatedAmount;
  @override
  final BigInt spentAmount;
  @override
  final BigInt rolloverAmount;
  @override
  @JsonKey()
  final bool isActive;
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
    return 'BudgetEntity(id: $id, categoryId: $categoryId, period: $period, allocatedAmount: $allocatedAmount, spentAmount: $spentAmount, rolloverAmount: $rolloverAmount, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt, deletedAt: $deletedAt, isSynced: $isSynced)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.allocatedAmount, allocatedAmount) ||
                other.allocatedAmount == allocatedAmount) &&
            (identical(other.spentAmount, spentAmount) ||
                other.spentAmount == spentAmount) &&
            (identical(other.rolloverAmount, rolloverAmount) ||
                other.rolloverAmount == rolloverAmount) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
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
      categoryId,
      period,
      allocatedAmount,
      spentAmount,
      rolloverAmount,
      isActive,
      createdAt,
      updatedAt,
      deletedAt,
      isSynced);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetEntityImplCopyWith<_$BudgetEntityImpl> get copyWith =>
      __$$BudgetEntityImplCopyWithImpl<_$BudgetEntityImpl>(this, _$identity);
}

abstract class _BudgetEntity extends BudgetEntity {
  const factory _BudgetEntity(
      {required final String id,
      required final String categoryId,
      required final String period,
      required final BigInt allocatedAmount,
      required final BigInt spentAmount,
      required final BigInt rolloverAmount,
      final bool isActive,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final DateTime? deletedAt,
      final bool isSynced}) = _$BudgetEntityImpl;
  const _BudgetEntity._() : super._();

  @override
  String get id;
  @override
  String get categoryId;
  @override
  String get period;
  @override
  BigInt get allocatedAmount;
  @override
  BigInt get spentAmount;
  @override
  BigInt get rolloverAmount;
  @override
  bool get isActive;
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
  _$$BudgetEntityImplCopyWith<_$BudgetEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$RolloverResultEntity {
  String get targetPeriod => throw _privateConstructorUsedError;
  String get priorPeriod => throw _privateConstructorUsedError;
  List<BudgetEntity> get updatedBudgets => throw _privateConstructorUsedError;
  BigInt get totalRolloverApplied => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $RolloverResultEntityCopyWith<RolloverResultEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RolloverResultEntityCopyWith<$Res> {
  factory $RolloverResultEntityCopyWith(RolloverResultEntity value,
          $Res Function(RolloverResultEntity) then) =
      _$RolloverResultEntityCopyWithImpl<$Res, RolloverResultEntity>;
  @useResult
  $Res call(
      {String targetPeriod,
      String priorPeriod,
      List<BudgetEntity> updatedBudgets,
      BigInt totalRolloverApplied});
}

/// @nodoc
class _$RolloverResultEntityCopyWithImpl<$Res,
        $Val extends RolloverResultEntity>
    implements $RolloverResultEntityCopyWith<$Res> {
  _$RolloverResultEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetPeriod = null,
    Object? priorPeriod = null,
    Object? updatedBudgets = null,
    Object? totalRolloverApplied = null,
  }) {
    return _then(_value.copyWith(
      targetPeriod: null == targetPeriod
          ? _value.targetPeriod
          : targetPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      priorPeriod: null == priorPeriod
          ? _value.priorPeriod
          : priorPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      updatedBudgets: null == updatedBudgets
          ? _value.updatedBudgets
          : updatedBudgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
      totalRolloverApplied: null == totalRolloverApplied
          ? _value.totalRolloverApplied
          : totalRolloverApplied // ignore: cast_nullable_to_non_nullable
              as BigInt,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RolloverResultEntityImplCopyWith<$Res>
    implements $RolloverResultEntityCopyWith<$Res> {
  factory _$$RolloverResultEntityImplCopyWith(_$RolloverResultEntityImpl value,
          $Res Function(_$RolloverResultEntityImpl) then) =
      __$$RolloverResultEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String targetPeriod,
      String priorPeriod,
      List<BudgetEntity> updatedBudgets,
      BigInt totalRolloverApplied});
}

/// @nodoc
class __$$RolloverResultEntityImplCopyWithImpl<$Res>
    extends _$RolloverResultEntityCopyWithImpl<$Res, _$RolloverResultEntityImpl>
    implements _$$RolloverResultEntityImplCopyWith<$Res> {
  __$$RolloverResultEntityImplCopyWithImpl(_$RolloverResultEntityImpl _value,
      $Res Function(_$RolloverResultEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetPeriod = null,
    Object? priorPeriod = null,
    Object? updatedBudgets = null,
    Object? totalRolloverApplied = null,
  }) {
    return _then(_$RolloverResultEntityImpl(
      targetPeriod: null == targetPeriod
          ? _value.targetPeriod
          : targetPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      priorPeriod: null == priorPeriod
          ? _value.priorPeriod
          : priorPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      updatedBudgets: null == updatedBudgets
          ? _value._updatedBudgets
          : updatedBudgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
      totalRolloverApplied: null == totalRolloverApplied
          ? _value.totalRolloverApplied
          : totalRolloverApplied // ignore: cast_nullable_to_non_nullable
              as BigInt,
    ));
  }
}

/// @nodoc

class _$RolloverResultEntityImpl implements _RolloverResultEntity {
  const _$RolloverResultEntityImpl(
      {required this.targetPeriod,
      required this.priorPeriod,
      required final List<BudgetEntity> updatedBudgets,
      required this.totalRolloverApplied})
      : _updatedBudgets = updatedBudgets;

  @override
  final String targetPeriod;
  @override
  final String priorPeriod;
  final List<BudgetEntity> _updatedBudgets;
  @override
  List<BudgetEntity> get updatedBudgets {
    if (_updatedBudgets is EqualUnmodifiableListView) return _updatedBudgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_updatedBudgets);
  }

  @override
  final BigInt totalRolloverApplied;

  @override
  String toString() {
    return 'RolloverResultEntity(targetPeriod: $targetPeriod, priorPeriod: $priorPeriod, updatedBudgets: $updatedBudgets, totalRolloverApplied: $totalRolloverApplied)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RolloverResultEntityImpl &&
            (identical(other.targetPeriod, targetPeriod) ||
                other.targetPeriod == targetPeriod) &&
            (identical(other.priorPeriod, priorPeriod) ||
                other.priorPeriod == priorPeriod) &&
            const DeepCollectionEquality()
                .equals(other._updatedBudgets, _updatedBudgets) &&
            (identical(other.totalRolloverApplied, totalRolloverApplied) ||
                other.totalRolloverApplied == totalRolloverApplied));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      targetPeriod,
      priorPeriod,
      const DeepCollectionEquality().hash(_updatedBudgets),
      totalRolloverApplied);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RolloverResultEntityImplCopyWith<_$RolloverResultEntityImpl>
      get copyWith =>
          __$$RolloverResultEntityImplCopyWithImpl<_$RolloverResultEntityImpl>(
              this, _$identity);
}

abstract class _RolloverResultEntity implements RolloverResultEntity {
  const factory _RolloverResultEntity(
      {required final String targetPeriod,
      required final String priorPeriod,
      required final List<BudgetEntity> updatedBudgets,
      required final BigInt totalRolloverApplied}) = _$RolloverResultEntityImpl;

  @override
  String get targetPeriod;
  @override
  String get priorPeriod;
  @override
  List<BudgetEntity> get updatedBudgets;
  @override
  BigInt get totalRolloverApplied;
  @override
  @JsonKey(ignore: true)
  _$$RolloverResultEntityImplCopyWith<_$RolloverResultEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$DailyRunwayEntity {
  String get period => throw _privateConstructorUsedError;
  List<BudgetEntity> get budgets => throw _privateConstructorUsedError;
  BigInt get totalEffectiveBudget => throw _privateConstructorUsedError;
  BigInt get totalSpent => throw _privateConstructorUsedError;
  BigInt get totalRolloverApplied => throw _privateConstructorUsedError;
  DailyRunwayResult get runway => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $DailyRunwayEntityCopyWith<DailyRunwayEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyRunwayEntityCopyWith<$Res> {
  factory $DailyRunwayEntityCopyWith(
          DailyRunwayEntity value, $Res Function(DailyRunwayEntity) then) =
      _$DailyRunwayEntityCopyWithImpl<$Res, DailyRunwayEntity>;
  @useResult
  $Res call(
      {String period,
      List<BudgetEntity> budgets,
      BigInt totalEffectiveBudget,
      BigInt totalSpent,
      BigInt totalRolloverApplied,
      DailyRunwayResult runway});
}

/// @nodoc
class _$DailyRunwayEntityCopyWithImpl<$Res, $Val extends DailyRunwayEntity>
    implements $DailyRunwayEntityCopyWith<$Res> {
  _$DailyRunwayEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? budgets = null,
    Object? totalEffectiveBudget = null,
    Object? totalSpent = null,
    Object? totalRolloverApplied = null,
    Object? runway = null,
  }) {
    return _then(_value.copyWith(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      budgets: null == budgets
          ? _value.budgets
          : budgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
      totalEffectiveBudget: null == totalEffectiveBudget
          ? _value.totalEffectiveBudget
          : totalEffectiveBudget // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalSpent: null == totalSpent
          ? _value.totalSpent
          : totalSpent // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalRolloverApplied: null == totalRolloverApplied
          ? _value.totalRolloverApplied
          : totalRolloverApplied // ignore: cast_nullable_to_non_nullable
              as BigInt,
      runway: null == runway
          ? _value.runway
          : runway // ignore: cast_nullable_to_non_nullable
              as DailyRunwayResult,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DailyRunwayEntityImplCopyWith<$Res>
    implements $DailyRunwayEntityCopyWith<$Res> {
  factory _$$DailyRunwayEntityImplCopyWith(_$DailyRunwayEntityImpl value,
          $Res Function(_$DailyRunwayEntityImpl) then) =
      __$$DailyRunwayEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String period,
      List<BudgetEntity> budgets,
      BigInt totalEffectiveBudget,
      BigInt totalSpent,
      BigInt totalRolloverApplied,
      DailyRunwayResult runway});
}

/// @nodoc
class __$$DailyRunwayEntityImplCopyWithImpl<$Res>
    extends _$DailyRunwayEntityCopyWithImpl<$Res, _$DailyRunwayEntityImpl>
    implements _$$DailyRunwayEntityImplCopyWith<$Res> {
  __$$DailyRunwayEntityImplCopyWithImpl(_$DailyRunwayEntityImpl _value,
      $Res Function(_$DailyRunwayEntityImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? budgets = null,
    Object? totalEffectiveBudget = null,
    Object? totalSpent = null,
    Object? totalRolloverApplied = null,
    Object? runway = null,
  }) {
    return _then(_$DailyRunwayEntityImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      budgets: null == budgets
          ? _value._budgets
          : budgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
      totalEffectiveBudget: null == totalEffectiveBudget
          ? _value.totalEffectiveBudget
          : totalEffectiveBudget // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalSpent: null == totalSpent
          ? _value.totalSpent
          : totalSpent // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalRolloverApplied: null == totalRolloverApplied
          ? _value.totalRolloverApplied
          : totalRolloverApplied // ignore: cast_nullable_to_non_nullable
              as BigInt,
      runway: null == runway
          ? _value.runway
          : runway // ignore: cast_nullable_to_non_nullable
              as DailyRunwayResult,
    ));
  }
}

/// @nodoc

class _$DailyRunwayEntityImpl implements _DailyRunwayEntity {
  const _$DailyRunwayEntityImpl(
      {required this.period,
      required final List<BudgetEntity> budgets,
      required this.totalEffectiveBudget,
      required this.totalSpent,
      required this.totalRolloverApplied,
      required this.runway})
      : _budgets = budgets;

  @override
  final String period;
  final List<BudgetEntity> _budgets;
  @override
  List<BudgetEntity> get budgets {
    if (_budgets is EqualUnmodifiableListView) return _budgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_budgets);
  }

  @override
  final BigInt totalEffectiveBudget;
  @override
  final BigInt totalSpent;
  @override
  final BigInt totalRolloverApplied;
  @override
  final DailyRunwayResult runway;

  @override
  String toString() {
    return 'DailyRunwayEntity(period: $period, budgets: $budgets, totalEffectiveBudget: $totalEffectiveBudget, totalSpent: $totalSpent, totalRolloverApplied: $totalRolloverApplied, runway: $runway)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyRunwayEntityImpl &&
            (identical(other.period, period) || other.period == period) &&
            const DeepCollectionEquality().equals(other._budgets, _budgets) &&
            (identical(other.totalEffectiveBudget, totalEffectiveBudget) ||
                other.totalEffectiveBudget == totalEffectiveBudget) &&
            (identical(other.totalSpent, totalSpent) ||
                other.totalSpent == totalSpent) &&
            (identical(other.totalRolloverApplied, totalRolloverApplied) ||
                other.totalRolloverApplied == totalRolloverApplied) &&
            (identical(other.runway, runway) || other.runway == runway));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      period,
      const DeepCollectionEquality().hash(_budgets),
      totalEffectiveBudget,
      totalSpent,
      totalRolloverApplied,
      runway);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyRunwayEntityImplCopyWith<_$DailyRunwayEntityImpl> get copyWith =>
      __$$DailyRunwayEntityImplCopyWithImpl<_$DailyRunwayEntityImpl>(
          this, _$identity);
}

abstract class _DailyRunwayEntity implements DailyRunwayEntity {
  const factory _DailyRunwayEntity(
      {required final String period,
      required final List<BudgetEntity> budgets,
      required final BigInt totalEffectiveBudget,
      required final BigInt totalSpent,
      required final BigInt totalRolloverApplied,
      required final DailyRunwayResult runway}) = _$DailyRunwayEntityImpl;

  @override
  String get period;
  @override
  List<BudgetEntity> get budgets;
  @override
  BigInt get totalEffectiveBudget;
  @override
  BigInt get totalSpent;
  @override
  BigInt get totalRolloverApplied;
  @override
  DailyRunwayResult get runway;
  @override
  @JsonKey(ignore: true)
  _$$DailyRunwayEntityImplCopyWith<_$DailyRunwayEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
