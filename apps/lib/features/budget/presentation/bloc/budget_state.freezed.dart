// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BudgetState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? period, List<BudgetEntity> budgets)
        loading,
    required TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)
        loaded,
    required TResult Function(
            String message, String? period, List<BudgetEntity> budgets)
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult? Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult? Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetInitial value) initial,
    required TResult Function(BudgetLoading value) loading,
    required TResult Function(BudgetLoaded value) loaded,
    required TResult Function(BudgetFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetInitial value)? initial,
    TResult? Function(BudgetLoading value)? loading,
    TResult? Function(BudgetLoaded value)? loaded,
    TResult? Function(BudgetFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetInitial value)? initial,
    TResult Function(BudgetLoading value)? loading,
    TResult Function(BudgetLoaded value)? loaded,
    TResult Function(BudgetFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetStateCopyWith<$Res> {
  factory $BudgetStateCopyWith(
          BudgetState value, $Res Function(BudgetState) then) =
      _$BudgetStateCopyWithImpl<$Res, BudgetState>;
}

/// @nodoc
class _$BudgetStateCopyWithImpl<$Res, $Val extends BudgetState>
    implements $BudgetStateCopyWith<$Res> {
  _$BudgetStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$BudgetInitialImplCopyWith<$Res> {
  factory _$$BudgetInitialImplCopyWith(
          _$BudgetInitialImpl value, $Res Function(_$BudgetInitialImpl) then) =
      __$$BudgetInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$BudgetInitialImplCopyWithImpl<$Res>
    extends _$BudgetStateCopyWithImpl<$Res, _$BudgetInitialImpl>
    implements _$$BudgetInitialImplCopyWith<$Res> {
  __$$BudgetInitialImplCopyWithImpl(
      _$BudgetInitialImpl _value, $Res Function(_$BudgetInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$BudgetInitialImpl extends BudgetInitial {
  const _$BudgetInitialImpl() : super._();

  @override
  String toString() {
    return 'BudgetState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$BudgetInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? period, List<BudgetEntity> budgets)
        loading,
    required TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)
        loaded,
    required TResult Function(
            String message, String? period, List<BudgetEntity> budgets)
        failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult? Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult? Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetInitial value) initial,
    required TResult Function(BudgetLoading value) loading,
    required TResult Function(BudgetLoaded value) loaded,
    required TResult Function(BudgetFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetInitial value)? initial,
    TResult? Function(BudgetLoading value)? loading,
    TResult? Function(BudgetLoaded value)? loaded,
    TResult? Function(BudgetFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetInitial value)? initial,
    TResult Function(BudgetLoading value)? loading,
    TResult Function(BudgetLoaded value)? loaded,
    TResult Function(BudgetFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class BudgetInitial extends BudgetState {
  const factory BudgetInitial() = _$BudgetInitialImpl;
  const BudgetInitial._() : super._();
}

/// @nodoc
abstract class _$$BudgetLoadingImplCopyWith<$Res> {
  factory _$$BudgetLoadingImplCopyWith(
          _$BudgetLoadingImpl value, $Res Function(_$BudgetLoadingImpl) then) =
      __$$BudgetLoadingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? period, List<BudgetEntity> budgets});
}

/// @nodoc
class __$$BudgetLoadingImplCopyWithImpl<$Res>
    extends _$BudgetStateCopyWithImpl<$Res, _$BudgetLoadingImpl>
    implements _$$BudgetLoadingImplCopyWith<$Res> {
  __$$BudgetLoadingImplCopyWithImpl(
      _$BudgetLoadingImpl _value, $Res Function(_$BudgetLoadingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = freezed,
    Object? budgets = null,
  }) {
    return _then(_$BudgetLoadingImpl(
      period: freezed == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
      budgets: null == budgets
          ? _value._budgets
          : budgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
    ));
  }
}

/// @nodoc

class _$BudgetLoadingImpl extends BudgetLoading {
  const _$BudgetLoadingImpl(
      {this.period, final List<BudgetEntity> budgets = const []})
      : _budgets = budgets,
        super._();

  @override
  final String? period;
  final List<BudgetEntity> _budgets;
  @override
  @JsonKey()
  List<BudgetEntity> get budgets {
    if (_budgets is EqualUnmodifiableListView) return _budgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_budgets);
  }

  @override
  String toString() {
    return 'BudgetState.loading(period: $period, budgets: $budgets)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetLoadingImpl &&
            (identical(other.period, period) || other.period == period) &&
            const DeepCollectionEquality().equals(other._budgets, _budgets));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, period, const DeepCollectionEquality().hash(_budgets));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetLoadingImplCopyWith<_$BudgetLoadingImpl> get copyWith =>
      __$$BudgetLoadingImplCopyWithImpl<_$BudgetLoadingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? period, List<BudgetEntity> budgets)
        loading,
    required TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)
        loaded,
    required TResult Function(
            String message, String? period, List<BudgetEntity> budgets)
        failure,
  }) {
    return loading(period, budgets);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult? Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult? Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
  }) {
    return loading?.call(period, budgets);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(period, budgets);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetInitial value) initial,
    required TResult Function(BudgetLoading value) loading,
    required TResult Function(BudgetLoaded value) loaded,
    required TResult Function(BudgetFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetInitial value)? initial,
    TResult? Function(BudgetLoading value)? loading,
    TResult? Function(BudgetLoaded value)? loaded,
    TResult? Function(BudgetFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetInitial value)? initial,
    TResult Function(BudgetLoading value)? loading,
    TResult Function(BudgetLoaded value)? loaded,
    TResult Function(BudgetFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class BudgetLoading extends BudgetState {
  const factory BudgetLoading(
      {final String? period,
      final List<BudgetEntity> budgets}) = _$BudgetLoadingImpl;
  const BudgetLoading._() : super._();

  String? get period;
  List<BudgetEntity> get budgets;
  @JsonKey(ignore: true)
  _$$BudgetLoadingImplCopyWith<_$BudgetLoadingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BudgetLoadedImplCopyWith<$Res> {
  factory _$$BudgetLoadedImplCopyWith(
          _$BudgetLoadedImpl value, $Res Function(_$BudgetLoadedImpl) then) =
      __$$BudgetLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DailyRunwayEntity runway, RolloverResultEntity? lastRollover});

  $DailyRunwayEntityCopyWith<$Res> get runway;
  $RolloverResultEntityCopyWith<$Res>? get lastRollover;
}

/// @nodoc
class __$$BudgetLoadedImplCopyWithImpl<$Res>
    extends _$BudgetStateCopyWithImpl<$Res, _$BudgetLoadedImpl>
    implements _$$BudgetLoadedImplCopyWith<$Res> {
  __$$BudgetLoadedImplCopyWithImpl(
      _$BudgetLoadedImpl _value, $Res Function(_$BudgetLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? runway = null,
    Object? lastRollover = freezed,
  }) {
    return _then(_$BudgetLoadedImpl(
      runway: null == runway
          ? _value.runway
          : runway // ignore: cast_nullable_to_non_nullable
              as DailyRunwayEntity,
      lastRollover: freezed == lastRollover
          ? _value.lastRollover
          : lastRollover // ignore: cast_nullable_to_non_nullable
              as RolloverResultEntity?,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $DailyRunwayEntityCopyWith<$Res> get runway {
    return $DailyRunwayEntityCopyWith<$Res>(_value.runway, (value) {
      return _then(_value.copyWith(runway: value));
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $RolloverResultEntityCopyWith<$Res>? get lastRollover {
    if (_value.lastRollover == null) {
      return null;
    }

    return $RolloverResultEntityCopyWith<$Res>(_value.lastRollover!, (value) {
      return _then(_value.copyWith(lastRollover: value));
    });
  }
}

/// @nodoc

class _$BudgetLoadedImpl extends BudgetLoaded {
  const _$BudgetLoadedImpl({required this.runway, this.lastRollover})
      : super._();

  @override
  final DailyRunwayEntity runway;
  @override
  final RolloverResultEntity? lastRollover;

  @override
  String toString() {
    return 'BudgetState.loaded(runway: $runway, lastRollover: $lastRollover)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetLoadedImpl &&
            (identical(other.runway, runway) || other.runway == runway) &&
            (identical(other.lastRollover, lastRollover) ||
                other.lastRollover == lastRollover));
  }

  @override
  int get hashCode => Object.hash(runtimeType, runway, lastRollover);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetLoadedImplCopyWith<_$BudgetLoadedImpl> get copyWith =>
      __$$BudgetLoadedImplCopyWithImpl<_$BudgetLoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? period, List<BudgetEntity> budgets)
        loading,
    required TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)
        loaded,
    required TResult Function(
            String message, String? period, List<BudgetEntity> budgets)
        failure,
  }) {
    return loaded(runway, lastRollover);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult? Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult? Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
  }) {
    return loaded?.call(runway, lastRollover);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(runway, lastRollover);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetInitial value) initial,
    required TResult Function(BudgetLoading value) loading,
    required TResult Function(BudgetLoaded value) loaded,
    required TResult Function(BudgetFailure value) failure,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetInitial value)? initial,
    TResult? Function(BudgetLoading value)? loading,
    TResult? Function(BudgetLoaded value)? loaded,
    TResult? Function(BudgetFailure value)? failure,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetInitial value)? initial,
    TResult Function(BudgetLoading value)? loading,
    TResult Function(BudgetLoaded value)? loaded,
    TResult Function(BudgetFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class BudgetLoaded extends BudgetState {
  const factory BudgetLoaded(
      {required final DailyRunwayEntity runway,
      final RolloverResultEntity? lastRollover}) = _$BudgetLoadedImpl;
  const BudgetLoaded._() : super._();

  DailyRunwayEntity get runway;
  RolloverResultEntity? get lastRollover;
  @JsonKey(ignore: true)
  _$$BudgetLoadedImplCopyWith<_$BudgetLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BudgetFailureImplCopyWith<$Res> {
  factory _$$BudgetFailureImplCopyWith(
          _$BudgetFailureImpl value, $Res Function(_$BudgetFailureImpl) then) =
      __$$BudgetFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message, String? period, List<BudgetEntity> budgets});
}

/// @nodoc
class __$$BudgetFailureImplCopyWithImpl<$Res>
    extends _$BudgetStateCopyWithImpl<$Res, _$BudgetFailureImpl>
    implements _$$BudgetFailureImplCopyWith<$Res> {
  __$$BudgetFailureImplCopyWithImpl(
      _$BudgetFailureImpl _value, $Res Function(_$BudgetFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? period = freezed,
    Object? budgets = null,
  }) {
    return _then(_$BudgetFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      period: freezed == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as String?,
      budgets: null == budgets
          ? _value._budgets
          : budgets // ignore: cast_nullable_to_non_nullable
              as List<BudgetEntity>,
    ));
  }
}

/// @nodoc

class _$BudgetFailureImpl extends BudgetFailure {
  const _$BudgetFailureImpl(
      {required this.message,
      this.period,
      final List<BudgetEntity> budgets = const []})
      : _budgets = budgets,
        super._();

  @override
  final String message;
  @override
  final String? period;
  final List<BudgetEntity> _budgets;
  @override
  @JsonKey()
  List<BudgetEntity> get budgets {
    if (_budgets is EqualUnmodifiableListView) return _budgets;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_budgets);
  }

  @override
  String toString() {
    return 'BudgetState.failure(message: $message, period: $period, budgets: $budgets)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.period, period) || other.period == period) &&
            const DeepCollectionEquality().equals(other._budgets, _budgets));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, period,
      const DeepCollectionEquality().hash(_budgets));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetFailureImplCopyWith<_$BudgetFailureImpl> get copyWith =>
      __$$BudgetFailureImplCopyWithImpl<_$BudgetFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? period, List<BudgetEntity> budgets)
        loading,
    required TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)
        loaded,
    required TResult Function(
            String message, String? period, List<BudgetEntity> budgets)
        failure,
  }) {
    return failure(message, period, budgets);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult? Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult? Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
  }) {
    return failure?.call(message, period, budgets);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? period, List<BudgetEntity> budgets)? loading,
    TResult Function(
            DailyRunwayEntity runway, RolloverResultEntity? lastRollover)?
        loaded,
    TResult Function(
            String message, String? period, List<BudgetEntity> budgets)?
        failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(message, period, budgets);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BudgetInitial value) initial,
    required TResult Function(BudgetLoading value) loading,
    required TResult Function(BudgetLoaded value) loaded,
    required TResult Function(BudgetFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BudgetInitial value)? initial,
    TResult? Function(BudgetLoading value)? loading,
    TResult? Function(BudgetLoaded value)? loaded,
    TResult? Function(BudgetFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BudgetInitial value)? initial,
    TResult Function(BudgetLoading value)? loading,
    TResult Function(BudgetLoaded value)? loaded,
    TResult Function(BudgetFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class BudgetFailure extends BudgetState {
  const factory BudgetFailure(
      {required final String message,
      final String? period,
      final List<BudgetEntity> budgets}) = _$BudgetFailureImpl;
  const BudgetFailure._() : super._();

  String get message;
  String? get period;
  List<BudgetEntity> get budgets;
  @JsonKey(ignore: true)
  _$$BudgetFailureImplCopyWith<_$BudgetFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
