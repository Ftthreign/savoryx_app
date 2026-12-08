// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DebtState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(List<DebtEntity> debts) loading,
    required TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)
        loaded,
    required TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(List<DebtEntity> debts)? loading,
    TResult? Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult? Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(List<DebtEntity> debts)? loading,
    TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtInitial value) initial,
    required TResult Function(DebtLoading value) loading,
    required TResult Function(DebtLoaded value) loaded,
    required TResult Function(DebtFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtInitial value)? initial,
    TResult? Function(DebtLoading value)? loading,
    TResult? Function(DebtLoaded value)? loaded,
    TResult? Function(DebtFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtInitial value)? initial,
    TResult Function(DebtLoading value)? loading,
    TResult Function(DebtLoaded value)? loaded,
    TResult Function(DebtFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DebtStateCopyWith<$Res> {
  factory $DebtStateCopyWith(DebtState value, $Res Function(DebtState) then) =
      _$DebtStateCopyWithImpl<$Res, DebtState>;
}

/// @nodoc
class _$DebtStateCopyWithImpl<$Res, $Val extends DebtState>
    implements $DebtStateCopyWith<$Res> {
  _$DebtStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$DebtInitialImplCopyWith<$Res> {
  factory _$$DebtInitialImplCopyWith(
          _$DebtInitialImpl value, $Res Function(_$DebtInitialImpl) then) =
      __$$DebtInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$DebtInitialImplCopyWithImpl<$Res>
    extends _$DebtStateCopyWithImpl<$Res, _$DebtInitialImpl>
    implements _$$DebtInitialImplCopyWith<$Res> {
  __$$DebtInitialImplCopyWithImpl(
      _$DebtInitialImpl _value, $Res Function(_$DebtInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$DebtInitialImpl extends DebtInitial {
  const _$DebtInitialImpl() : super._();

  @override
  String toString() {
    return 'DebtState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$DebtInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(List<DebtEntity> debts) loading,
    required TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)
        loaded,
    required TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)
        failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(List<DebtEntity> debts)? loading,
    TResult? Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult? Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(List<DebtEntity> debts)? loading,
    TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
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
    required TResult Function(DebtInitial value) initial,
    required TResult Function(DebtLoading value) loading,
    required TResult Function(DebtLoaded value) loaded,
    required TResult Function(DebtFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtInitial value)? initial,
    TResult? Function(DebtLoading value)? loading,
    TResult? Function(DebtLoaded value)? loaded,
    TResult? Function(DebtFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtInitial value)? initial,
    TResult Function(DebtLoading value)? loading,
    TResult Function(DebtLoaded value)? loaded,
    TResult Function(DebtFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class DebtInitial extends DebtState {
  const factory DebtInitial() = _$DebtInitialImpl;
  const DebtInitial._() : super._();
}

/// @nodoc
abstract class _$$DebtLoadingImplCopyWith<$Res> {
  factory _$$DebtLoadingImplCopyWith(
          _$DebtLoadingImpl value, $Res Function(_$DebtLoadingImpl) then) =
      __$$DebtLoadingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<DebtEntity> debts});
}

/// @nodoc
class __$$DebtLoadingImplCopyWithImpl<$Res>
    extends _$DebtStateCopyWithImpl<$Res, _$DebtLoadingImpl>
    implements _$$DebtLoadingImplCopyWith<$Res> {
  __$$DebtLoadingImplCopyWithImpl(
      _$DebtLoadingImpl _value, $Res Function(_$DebtLoadingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? debts = null,
  }) {
    return _then(_$DebtLoadingImpl(
      debts: null == debts
          ? _value._debts
          : debts // ignore: cast_nullable_to_non_nullable
              as List<DebtEntity>,
    ));
  }
}

/// @nodoc

class _$DebtLoadingImpl extends DebtLoading {
  const _$DebtLoadingImpl({final List<DebtEntity> debts = const []})
      : _debts = debts,
        super._();

  final List<DebtEntity> _debts;
  @override
  @JsonKey()
  List<DebtEntity> get debts {
    if (_debts is EqualUnmodifiableListView) return _debts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_debts);
  }

  @override
  String toString() {
    return 'DebtState.loading(debts: $debts)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtLoadingImpl &&
            const DeepCollectionEquality().equals(other._debts, _debts));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_debts));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtLoadingImplCopyWith<_$DebtLoadingImpl> get copyWith =>
      __$$DebtLoadingImplCopyWithImpl<_$DebtLoadingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(List<DebtEntity> debts) loading,
    required TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)
        loaded,
    required TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)
        failure,
  }) {
    return loading(debts);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(List<DebtEntity> debts)? loading,
    TResult? Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult? Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
  }) {
    return loading?.call(debts);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(List<DebtEntity> debts)? loading,
    TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(debts);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtInitial value) initial,
    required TResult Function(DebtLoading value) loading,
    required TResult Function(DebtLoaded value) loaded,
    required TResult Function(DebtFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtInitial value)? initial,
    TResult? Function(DebtLoading value)? loading,
    TResult? Function(DebtLoaded value)? loaded,
    TResult? Function(DebtFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtInitial value)? initial,
    TResult Function(DebtLoading value)? loading,
    TResult Function(DebtLoaded value)? loaded,
    TResult Function(DebtFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class DebtLoading extends DebtState {
  const factory DebtLoading({final List<DebtEntity> debts}) = _$DebtLoadingImpl;
  const DebtLoading._() : super._();

  List<DebtEntity> get debts;
  @JsonKey(ignore: true)
  _$$DebtLoadingImplCopyWith<_$DebtLoadingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtLoadedImplCopyWith<$Res> {
  factory _$$DebtLoadedImplCopyWith(
          _$DebtLoadedImpl value, $Res Function(_$DebtLoadedImpl) then) =
      __$$DebtLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {List<DebtEntity> debts,
      BigInt totalActiveLent,
      BigInt totalActiveBorrowed,
      DebtSettlementReceipt? lastSettlementReceipt});
}

/// @nodoc
class __$$DebtLoadedImplCopyWithImpl<$Res>
    extends _$DebtStateCopyWithImpl<$Res, _$DebtLoadedImpl>
    implements _$$DebtLoadedImplCopyWith<$Res> {
  __$$DebtLoadedImplCopyWithImpl(
      _$DebtLoadedImpl _value, $Res Function(_$DebtLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? debts = null,
    Object? totalActiveLent = null,
    Object? totalActiveBorrowed = null,
    Object? lastSettlementReceipt = freezed,
  }) {
    return _then(_$DebtLoadedImpl(
      debts: null == debts
          ? _value._debts
          : debts // ignore: cast_nullable_to_non_nullable
              as List<DebtEntity>,
      totalActiveLent: null == totalActiveLent
          ? _value.totalActiveLent
          : totalActiveLent // ignore: cast_nullable_to_non_nullable
              as BigInt,
      totalActiveBorrowed: null == totalActiveBorrowed
          ? _value.totalActiveBorrowed
          : totalActiveBorrowed // ignore: cast_nullable_to_non_nullable
              as BigInt,
      lastSettlementReceipt: freezed == lastSettlementReceipt
          ? _value.lastSettlementReceipt
          : lastSettlementReceipt // ignore: cast_nullable_to_non_nullable
              as DebtSettlementReceipt?,
    ));
  }
}

/// @nodoc

class _$DebtLoadedImpl extends DebtLoaded {
  const _$DebtLoadedImpl(
      {required final List<DebtEntity> debts,
      required this.totalActiveLent,
      required this.totalActiveBorrowed,
      this.lastSettlementReceipt})
      : _debts = debts,
        super._();

  final List<DebtEntity> _debts;
  @override
  List<DebtEntity> get debts {
    if (_debts is EqualUnmodifiableListView) return _debts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_debts);
  }

  @override
  final BigInt totalActiveLent;
  @override
  final BigInt totalActiveBorrowed;
  @override
  final DebtSettlementReceipt? lastSettlementReceipt;

  @override
  String toString() {
    return 'DebtState.loaded(debts: $debts, totalActiveLent: $totalActiveLent, totalActiveBorrowed: $totalActiveBorrowed, lastSettlementReceipt: $lastSettlementReceipt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtLoadedImpl &&
            const DeepCollectionEquality().equals(other._debts, _debts) &&
            (identical(other.totalActiveLent, totalActiveLent) ||
                other.totalActiveLent == totalActiveLent) &&
            (identical(other.totalActiveBorrowed, totalActiveBorrowed) ||
                other.totalActiveBorrowed == totalActiveBorrowed) &&
            (identical(other.lastSettlementReceipt, lastSettlementReceipt) ||
                other.lastSettlementReceipt == lastSettlementReceipt));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_debts),
      totalActiveLent,
      totalActiveBorrowed,
      lastSettlementReceipt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtLoadedImplCopyWith<_$DebtLoadedImpl> get copyWith =>
      __$$DebtLoadedImplCopyWithImpl<_$DebtLoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(List<DebtEntity> debts) loading,
    required TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)
        loaded,
    required TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)
        failure,
  }) {
    return loaded(
        debts, totalActiveLent, totalActiveBorrowed, lastSettlementReceipt);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(List<DebtEntity> debts)? loading,
    TResult? Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult? Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
  }) {
    return loaded?.call(
        debts, totalActiveLent, totalActiveBorrowed, lastSettlementReceipt);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(List<DebtEntity> debts)? loading,
    TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(
          debts, totalActiveLent, totalActiveBorrowed, lastSettlementReceipt);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtInitial value) initial,
    required TResult Function(DebtLoading value) loading,
    required TResult Function(DebtLoaded value) loaded,
    required TResult Function(DebtFailure value) failure,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtInitial value)? initial,
    TResult? Function(DebtLoading value)? loading,
    TResult? Function(DebtLoaded value)? loaded,
    TResult? Function(DebtFailure value)? failure,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtInitial value)? initial,
    TResult Function(DebtLoading value)? loading,
    TResult Function(DebtLoaded value)? loaded,
    TResult Function(DebtFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class DebtLoaded extends DebtState {
  const factory DebtLoaded(
      {required final List<DebtEntity> debts,
      required final BigInt totalActiveLent,
      required final BigInt totalActiveBorrowed,
      final DebtSettlementReceipt? lastSettlementReceipt}) = _$DebtLoadedImpl;
  const DebtLoaded._() : super._();

  List<DebtEntity> get debts;
  BigInt get totalActiveLent;
  BigInt get totalActiveBorrowed;
  DebtSettlementReceipt? get lastSettlementReceipt;
  @JsonKey(ignore: true)
  _$$DebtLoadedImplCopyWith<_$DebtLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtFailureImplCopyWith<$Res> {
  factory _$$DebtFailureImplCopyWith(
          _$DebtFailureImpl value, $Res Function(_$DebtFailureImpl) then) =
      __$$DebtFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String message,
      List<DebtEntity> debts,
      BigInt? totalActiveLent,
      BigInt? totalActiveBorrowed});
}

/// @nodoc
class __$$DebtFailureImplCopyWithImpl<$Res>
    extends _$DebtStateCopyWithImpl<$Res, _$DebtFailureImpl>
    implements _$$DebtFailureImplCopyWith<$Res> {
  __$$DebtFailureImplCopyWithImpl(
      _$DebtFailureImpl _value, $Res Function(_$DebtFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? debts = null,
    Object? totalActiveLent = freezed,
    Object? totalActiveBorrowed = freezed,
  }) {
    return _then(_$DebtFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      debts: null == debts
          ? _value._debts
          : debts // ignore: cast_nullable_to_non_nullable
              as List<DebtEntity>,
      totalActiveLent: freezed == totalActiveLent
          ? _value.totalActiveLent
          : totalActiveLent // ignore: cast_nullable_to_non_nullable
              as BigInt?,
      totalActiveBorrowed: freezed == totalActiveBorrowed
          ? _value.totalActiveBorrowed
          : totalActiveBorrowed // ignore: cast_nullable_to_non_nullable
              as BigInt?,
    ));
  }
}

/// @nodoc

class _$DebtFailureImpl extends DebtFailure {
  const _$DebtFailureImpl(
      {required this.message,
      final List<DebtEntity> debts = const [],
      this.totalActiveLent,
      this.totalActiveBorrowed})
      : _debts = debts,
        super._();

  @override
  final String message;
  final List<DebtEntity> _debts;
  @override
  @JsonKey()
  List<DebtEntity> get debts {
    if (_debts is EqualUnmodifiableListView) return _debts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_debts);
  }

  @override
  final BigInt? totalActiveLent;
  @override
  final BigInt? totalActiveBorrowed;

  @override
  String toString() {
    return 'DebtState.failure(message: $message, debts: $debts, totalActiveLent: $totalActiveLent, totalActiveBorrowed: $totalActiveBorrowed)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._debts, _debts) &&
            (identical(other.totalActiveLent, totalActiveLent) ||
                other.totalActiveLent == totalActiveLent) &&
            (identical(other.totalActiveBorrowed, totalActiveBorrowed) ||
                other.totalActiveBorrowed == totalActiveBorrowed));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      message,
      const DeepCollectionEquality().hash(_debts),
      totalActiveLent,
      totalActiveBorrowed);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtFailureImplCopyWith<_$DebtFailureImpl> get copyWith =>
      __$$DebtFailureImplCopyWithImpl<_$DebtFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(List<DebtEntity> debts) loading,
    required TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)
        loaded,
    required TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)
        failure,
  }) {
    return failure(message, debts, totalActiveLent, totalActiveBorrowed);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(List<DebtEntity> debts)? loading,
    TResult? Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult? Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
  }) {
    return failure?.call(message, debts, totalActiveLent, totalActiveBorrowed);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(List<DebtEntity> debts)? loading,
    TResult Function(
            List<DebtEntity> debts,
            BigInt totalActiveLent,
            BigInt totalActiveBorrowed,
            DebtSettlementReceipt? lastSettlementReceipt)?
        loaded,
    TResult Function(String message, List<DebtEntity> debts,
            BigInt? totalActiveLent, BigInt? totalActiveBorrowed)?
        failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(message, debts, totalActiveLent, totalActiveBorrowed);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtInitial value) initial,
    required TResult Function(DebtLoading value) loading,
    required TResult Function(DebtLoaded value) loaded,
    required TResult Function(DebtFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtInitial value)? initial,
    TResult? Function(DebtLoading value)? loading,
    TResult? Function(DebtLoaded value)? loaded,
    TResult? Function(DebtFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtInitial value)? initial,
    TResult Function(DebtLoading value)? loading,
    TResult Function(DebtLoaded value)? loaded,
    TResult Function(DebtFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class DebtFailure extends DebtState {
  const factory DebtFailure(
      {required final String message,
      final List<DebtEntity> debts,
      final BigInt? totalActiveLent,
      final BigInt? totalActiveBorrowed}) = _$DebtFailureImpl;
  const DebtFailure._() : super._();

  String get message;
  List<DebtEntity> get debts;
  BigInt? get totalActiveLent;
  BigInt? get totalActiveBorrowed;
  @JsonKey(ignore: true)
  _$$DebtFailureImplCopyWith<_$DebtFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
