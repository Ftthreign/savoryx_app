// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BudgetEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String period, DateTime? referenceDate)
        loadPeriod,
    required TResult Function(List<BudgetEntity> budgets) budgetsUpdated,
    required TResult Function(BudgetEntity budget) upsertRequested,
    required TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)
        applyRolloverRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult? Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult? Function(BudgetEntity budget)? upsertRequested,
    TResult? Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult Function(BudgetEntity budget)? upsertRequested,
    TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetLoadPeriod value) loadPeriod,
    required TResult Function(BudgetsUpdated value) budgetsUpdated,
    required TResult Function(BudgetUpsertRequested value) upsertRequested,
    required TResult Function(BudgetApplyRolloverRequested value)
        applyRolloverRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetLoadPeriod value)? loadPeriod,
    TResult? Function(BudgetsUpdated value)? budgetsUpdated,
    TResult? Function(BudgetUpsertRequested value)? upsertRequested,
    TResult? Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetLoadPeriod value)? loadPeriod,
    TResult Function(BudgetsUpdated value)? budgetsUpdated,
    TResult Function(BudgetUpsertRequested value)? upsertRequested,
    TResult Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetEventCopyWith<$Res> {
  factory $BudgetEventCopyWith(
          BudgetEvent value, $Res Function(BudgetEvent) then) =
      _$BudgetEventCopyWithImpl<$Res, BudgetEvent>;
}

/// @nodoc
class _$BudgetEventCopyWithImpl<$Res, $Val extends BudgetEvent>
    implements $BudgetEventCopyWith<$Res> {
  _$BudgetEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$BudgetLoadPeriodImplCopyWith<$Res> {
  factory _$$BudgetLoadPeriodImplCopyWith(_$BudgetLoadPeriodImpl value,
          $Res Function(_$BudgetLoadPeriodImpl) then) =
      __$$BudgetLoadPeriodImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String period, DateTime? referenceDate});
}

/// @nodoc
class __$$BudgetLoadPeriodImplCopyWithImpl<$Res>
    extends _$BudgetEventCopyWithImpl<$Res, _$BudgetLoadPeriodImpl>
    implements _$$BudgetLoadPeriodImplCopyWith<$Res> {
  __$$BudgetLoadPeriodImplCopyWithImpl(_$BudgetLoadPeriodImpl _value,
      $Res Function(_$BudgetLoadPeriodImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
    Object? referenceDate = freezed,
  }) {
    return _then(_$BudgetLoadPeriodImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String,
      referenceDate: freezed == referenceDate
          ? _value.referenceDate
          : referenceDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$BudgetLoadPeriodImpl implements BudgetLoadPeriod {
  const _$BudgetLoadPeriodImpl({required this.period, this.referenceDate});

  @override
  final String period;
  @override
  final DateTime? referenceDate;

  @override
  String toString() {
    return 'BudgetEvent.loadPeriod(period: $period, referenceDate: $referenceDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetLoadPeriodImpl &&
            (identical(other.period, period) || other.period == period) &&
            (identical(other.referenceDate, referenceDate) ||
                other.referenceDate == referenceDate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period, referenceDate);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetLoadPeriodImplCopyWith<_$BudgetLoadPeriodImpl> get copyWith =>
      __$$BudgetLoadPeriodImplCopyWithImpl<_$BudgetLoadPeriodImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String period, DateTime? referenceDate)
        loadPeriod,
    required TResult Function(List<BudgetEntity> budgets) budgetsUpdated,
    required TResult Function(BudgetEntity budget) upsertRequested,
    required TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)
        applyRolloverRequested,
  }) {
    return loadPeriod(period, referenceDate);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult? Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult? Function(BudgetEntity budget)? upsertRequested,
    TResult? Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
  }) {
    return loadPeriod?.call(period, referenceDate);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult Function(BudgetEntity budget)? upsertRequested,
    TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (loadPeriod != null) {
      return loadPeriod(period, referenceDate);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetLoadPeriod value) loadPeriod,
    required TResult Function(BudgetsUpdated value) budgetsUpdated,
    required TResult Function(BudgetUpsertRequested value) upsertRequested,
    required TResult Function(BudgetApplyRolloverRequested value)
        applyRolloverRequested,
  }) {
    return loadPeriod(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetLoadPeriod value)? loadPeriod,
    TResult? Function(BudgetsUpdated value)? budgetsUpdated,
    TResult? Function(BudgetUpsertRequested value)? upsertRequested,
    TResult? Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
  }) {
    return loadPeriod?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetLoadPeriod value)? loadPeriod,
    TResult Function(BudgetsUpdated value)? budgetsUpdated,
    TResult Function(BudgetUpsertRequested value)? upsertRequested,
    TResult Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (loadPeriod != null) {
      return loadPeriod(this);
    }
    return orElse();
  }
}

abstract class BudgetLoadPeriod implements BudgetEvent {
  const factory BudgetLoadPeriod(
      {required final String period,
      final DateTime? referenceDate}) = _$BudgetLoadPeriodImpl;

  String get period;
  DateTime? get referenceDate;
  @JsonKey(ignore: true)
  _$$BudgetLoadPeriodImplCopyWith<_$BudgetLoadPeriodImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BudgetsUpdatedImplCopyWith<$Res> {
  factory _$$BudgetsUpdatedImplCopyWith(_$BudgetsUpdatedImpl value,
          $Res Function(_$BudgetsUpdatedImpl) then) =
      __$$BudgetsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<BudgetEntity> budgets});
}

/// @nodoc
class __$$BudgetsUpdatedImplCopyWithImpl<$Res>
    extends _$BudgetEventCopyWithImpl<$Res, _$BudgetsUpdatedImpl>
    implements _$$BudgetsUpdatedImplCopyWith<$Res> {
  __$$BudgetsUpdatedImplCopyWithImpl(
      _$BudgetsUpdatedImpl _value, $Res Function(_$BudgetsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? budgets = null,
  }) {
    return _then(_$BudgetsUpdatedImpl(
      null == budgets
          ? _value._budgets
          : budgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
    ));
  }
}

/// @nodoc

class _$BudgetsUpdatedImpl implements BudgetsUpdated {
  const _$BudgetsUpdatedImpl(final List<BudgetEntity> budgets)
      : _budgets = budgets;

  final List<BudgetEntity> _budgets;
  @override
  List<BudgetEntity> get budgets {
    if (_budgets is EqualUnmodifiableListView) return _budgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_budgets);
  }

  @override
  String toString() {
    return 'BudgetEvent.budgetsUpdated(budgets: $budgets)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._budgets, _budgets));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_budgets));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetsUpdatedImplCopyWith<_$BudgetsUpdatedImpl> get copyWith =>
      __$$BudgetsUpdatedImplCopyWithImpl<_$BudgetsUpdatedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String period, DateTime? referenceDate)
        loadPeriod,
    required TResult Function(List<BudgetEntity> budgets) budgetsUpdated,
    required TResult Function(BudgetEntity budget) upsertRequested,
    required TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)
        applyRolloverRequested,
  }) {
    return budgetsUpdated(budgets);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult? Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult? Function(BudgetEntity budget)? upsertRequested,
    TResult? Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
  }) {
    return budgetsUpdated?.call(budgets);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult Function(BudgetEntity budget)? upsertRequested,
    TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (budgetsUpdated != null) {
      return budgetsUpdated(budgets);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetLoadPeriod value) loadPeriod,
    required TResult Function(BudgetsUpdated value) budgetsUpdated,
    required TResult Function(BudgetUpsertRequested value) upsertRequested,
    required TResult Function(BudgetApplyRolloverRequested value)
        applyRolloverRequested,
  }) {
    return budgetsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetLoadPeriod value)? loadPeriod,
    TResult? Function(BudgetsUpdated value)? budgetsUpdated,
    TResult? Function(BudgetUpsertRequested value)? upsertRequested,
    TResult? Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
  }) {
    return budgetsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetLoadPeriod value)? loadPeriod,
    TResult Function(BudgetsUpdated value)? budgetsUpdated,
    TResult Function(BudgetUpsertRequested value)? upsertRequested,
    TResult Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (budgetsUpdated != null) {
      return budgetsUpdated(this);
    }
    return orElse();
  }
}

abstract class BudgetsUpdated implements BudgetEvent {
  const factory BudgetsUpdated(final List<BudgetEntity> budgets) =
      _$BudgetsUpdatedImpl;

  List<BudgetEntity> get budgets;
  @JsonKey(ignore: true)
  _$$BudgetsUpdatedImplCopyWith<_$BudgetsUpdatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BudgetUpsertRequestedImplCopyWith<$Res> {
  factory _$$BudgetUpsertRequestedImplCopyWith(
          _$BudgetUpsertRequestedImpl value,
          $Res Function(_$BudgetUpsertRequestedImpl) then) =
      __$$BudgetUpsertRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({BudgetEntity budget});

  $BudgetEntityCopyWith<$Res> get budget;
}

/// @nodoc
class __$$BudgetUpsertRequestedImplCopyWithImpl<$Res>
    extends _$BudgetEventCopyWithImpl<$Res, _$BudgetUpsertRequestedImpl>
    implements _$$BudgetUpsertRequestedImplCopyWith<$Res> {
  __$$BudgetUpsertRequestedImplCopyWithImpl(_$BudgetUpsertRequestedImpl _value,
      $Res Function(_$BudgetUpsertRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? budget = null,
  }) {
    return _then(_$BudgetUpsertRequestedImpl(
      null == budget
          ? _value.budget
          : budget // ignore: cast_nullable_to_non_nullable
              as BudgetEntity,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $BudgetEntityCopyWith<$Res> get budget {
    return $BudgetEntityCopyWith<$Res>(_value.budget, (value) {
      return _then(_value.copyWith(budget: value));
    });
  }
}

/// @nodoc

class _$BudgetUpsertRequestedImpl implements BudgetUpsertRequested {
  const _$BudgetUpsertRequestedImpl(this.budget);

  @override
  final BudgetEntity budget;

  @override
  String toString() {
    return 'BudgetEvent.upsertRequested(budget: $budget)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetUpsertRequestedImpl &&
            (identical(other.budget, budget) || other.budget == budget));
  }

  @override
  int get hashCode => Object.hash(runtimeType, budget);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetUpsertRequestedImplCopyWith<_$BudgetUpsertRequestedImpl>
      get copyWith => __$$BudgetUpsertRequestedImplCopyWithImpl<
          _$BudgetUpsertRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String period, DateTime? referenceDate)
        loadPeriod,
    required TResult Function(List<BudgetEntity> budgets) budgetsUpdated,
    required TResult Function(BudgetEntity budget) upsertRequested,
    required TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)
        applyRolloverRequested,
  }) {
    return upsertRequested(budget);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult? Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult? Function(BudgetEntity budget)? upsertRequested,
    TResult? Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
  }) {
    return upsertRequested?.call(budget);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult Function(BudgetEntity budget)? upsertRequested,
    TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (upsertRequested != null) {
      return upsertRequested(budget);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetLoadPeriod value) loadPeriod,
    required TResult Function(BudgetsUpdated value) budgetsUpdated,
    required TResult Function(BudgetUpsertRequested value) upsertRequested,
    required TResult Function(BudgetApplyRolloverRequested value)
        applyRolloverRequested,
  }) {
    return upsertRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetLoadPeriod value)? loadPeriod,
    TResult? Function(BudgetsUpdated value)? budgetsUpdated,
    TResult? Function(BudgetUpsertRequested value)? upsertRequested,
    TResult? Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
  }) {
    return upsertRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetLoadPeriod value)? loadPeriod,
    TResult Function(BudgetsUpdated value)? budgetsUpdated,
    TResult Function(BudgetUpsertRequested value)? upsertRequested,
    TResult Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (upsertRequested != null) {
      return upsertRequested(this);
    }
    return orElse();
  }
}

abstract class BudgetUpsertRequested implements BudgetEvent {
  const factory BudgetUpsertRequested(final BudgetEntity budget) =
      _$BudgetUpsertRequestedImpl;

  BudgetEntity get budget;
  @JsonKey(ignore: true)
  _$$BudgetUpsertRequestedImplCopyWith<_$BudgetUpsertRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BudgetApplyRolloverRequestedImplCopyWith<$Res> {
  factory _$$BudgetApplyRolloverRequestedImplCopyWith(
          _$BudgetApplyRolloverRequestedImpl value,
          $Res Function(_$BudgetApplyRolloverRequestedImpl) then) =
      __$$BudgetApplyRolloverRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String targetPeriod,
      String? priorPeriod,
      BigInt? maxSurplusCarryForward});
}

/// @nodoc
class __$$BudgetApplyRolloverRequestedImplCopyWithImpl<$Res>
    extends _$BudgetEventCopyWithImpl<$Res, _$BudgetApplyRolloverRequestedImpl>
    implements _$$BudgetApplyRolloverRequestedImplCopyWith<$Res> {
  __$$BudgetApplyRolloverRequestedImplCopyWithImpl(
      _$BudgetApplyRolloverRequestedImpl _value,
      $Res Function(_$BudgetApplyRolloverRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? targetPeriod = null,
    Object? priorPeriod = freezed,
    Object? maxSurplusCarryForward = freezed,
  }) {
    return _then(_$BudgetApplyRolloverRequestedImpl(
      targetPeriod: null == targetPeriod
          ? _value.targetPeriod
          : targetPeriod // ignore: cast_nullable_to_non_nullable
              as String,
      priorPeriod: freezed == priorPeriod
          ? _value.priorPeriod
          : priorPeriod // ignore: cast_nullable_to_non_nullable
              as String?,
      maxSurplusCarryForward: freezed == maxSurplusCarryForward
          ? _value.maxSurplusCarryForward
          : maxSurplusCarryForward // ignore: cast_nullable_to_non_nullable
              as BigInt?,
    ));
  }
}

/// @nodoc

class _$BudgetApplyRolloverRequestedImpl
    implements BudgetApplyRolloverRequested {
  const _$BudgetApplyRolloverRequestedImpl(
      {required this.targetPeriod,
      this.priorPeriod,
      this.maxSurplusCarryForward});

  @override
  final String targetPeriod;
  @override
  final String? priorPeriod;
  @override
  final BigInt? maxSurplusCarryForward;

  @override
  String toString() {
    return 'BudgetEvent.applyRolloverRequested(targetPeriod: $targetPeriod, priorPeriod: $priorPeriod, maxSurplusCarryForward: $maxSurplusCarryForward)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetApplyRolloverRequestedImpl &&
            (identical(other.targetPeriod, targetPeriod) ||
                other.targetPeriod == targetPeriod) &&
            (identical(other.priorPeriod, priorPeriod) ||
                other.priorPeriod == priorPeriod) &&
            (identical(other.maxSurplusCarryForward, maxSurplusCarryForward) ||
                other.maxSurplusCarryForward == maxSurplusCarryForward));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, targetPeriod, priorPeriod, maxSurplusCarryForward);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetApplyRolloverRequestedImplCopyWith<
          _$BudgetApplyRolloverRequestedImpl>
      get copyWith => __$$BudgetApplyRolloverRequestedImplCopyWithImpl<
          _$BudgetApplyRolloverRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String period, DateTime? referenceDate)
        loadPeriod,
    required TResult Function(List<BudgetEntity> budgets) budgetsUpdated,
    required TResult Function(BudgetEntity budget) upsertRequested,
    required TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)
        applyRolloverRequested,
  }) {
    return applyRolloverRequested(
        targetPeriod, priorPeriod, maxSurplusCarryForward);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult? Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult? Function(BudgetEntity budget)? upsertRequested,
    TResult? Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
  }) {
    return applyRolloverRequested?.call(
        targetPeriod, priorPeriod, maxSurplusCarryForward);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String period, DateTime? referenceDate)? loadPeriod,
    TResult Function(List<BudgetEntity> budgets)? budgetsUpdated,
    TResult Function(BudgetEntity budget)? upsertRequested,
    TResult Function(String targetPeriod, String? priorPeriod,
            BigInt? maxSurplusCarryForward)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (applyRolloverRequested != null) {
      return applyRolloverRequested(
          targetPeriod, priorPeriod, maxSurplusCarryForward);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetLoadPeriod value) loadPeriod,
    required TResult Function(BudgetsUpdated value) budgetsUpdated,
    required TResult Function(BudgetUpsertRequested value) upsertRequested,
    required TResult Function(BudgetApplyRolloverRequested value)
        applyRolloverRequested,
  }) {
    return applyRolloverRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetLoadPeriod value)? loadPeriod,
    TResult? Function(BudgetsUpdated value)? budgetsUpdated,
    TResult? Function(BudgetUpsertRequested value)? upsertRequested,
    TResult? Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
  }) {
    return applyRolloverRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetLoadPeriod value)? loadPeriod,
    TResult Function(BudgetsUpdated value)? budgetsUpdated,
    TResult Function(BudgetUpsertRequested value)? upsertRequested,
    TResult Function(BudgetApplyRolloverRequested value)?
        applyRolloverRequested,
    required TResult orElse(),
  }) {
    if (applyRolloverRequested != null) {
      return applyRolloverRequested(this);
    }
    return orElse();
  }
}

abstract class BudgetApplyRolloverRequested implements BudgetEvent {
  const factory BudgetApplyRolloverRequested(
          {required final String targetPeriod,
          final String? priorPeriod,
          final BigInt? maxSurplusCarryForward}) =
      _$BudgetApplyRolloverRequestedImpl;

  String get targetPeriod;
  String? get priorPeriod;
  BigInt? get maxSurplusCarryForward;
  @JsonKey(ignore: true)
  _$$BudgetApplyRolloverRequestedImplCopyWith<
          _$BudgetApplyRolloverRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}
