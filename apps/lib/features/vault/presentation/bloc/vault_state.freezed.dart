// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$VaultState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? accountId, List<VaultEntity> vaults)
        loading,
    required TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)
        loaded,
    required TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult? Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult? Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultInitial value) initial,
    required TResult Function(VaultLoading value) loading,
    required TResult Function(VaultLoaded value) loaded,
    required TResult Function(VaultFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultInitial value)? initial,
    TResult? Function(VaultLoading value)? loading,
    TResult? Function(VaultLoaded value)? loaded,
    TResult? Function(VaultFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultInitial value)? initial,
    TResult Function(VaultLoading value)? loading,
    TResult Function(VaultLoaded value)? loaded,
    TResult Function(VaultFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VaultStateCopyWith<$Res> {
  factory $VaultStateCopyWith(
          VaultState value, $Res Function(VaultState) then) =
      _$VaultStateCopyWithImpl<$Res, VaultState>;
}

/// @nodoc
class _$VaultStateCopyWithImpl<$Res, $Val extends VaultState>
    implements $VaultStateCopyWith<$Res> {
  _$VaultStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$VaultInitialImplCopyWith<$Res> {
  factory _$$VaultInitialImplCopyWith(
          _$VaultInitialImpl value, $Res Function(_$VaultInitialImpl) then) =
      __$$VaultInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$VaultInitialImplCopyWithImpl<$Res>
    extends _$VaultStateCopyWithImpl<$Res, _$VaultInitialImpl>
    implements _$$VaultInitialImplCopyWith<$Res> {
  __$$VaultInitialImplCopyWithImpl(
      _$VaultInitialImpl _value, $Res Function(_$VaultInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$VaultInitialImpl extends VaultInitial {
  const _$VaultInitialImpl() : super._();

  @override
  String toString() {
    return 'VaultState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$VaultInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? accountId, List<VaultEntity> vaults)
        loading,
    required TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)
        loaded,
    required TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)
        failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult? Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult? Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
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
    required TResult Function(VaultInitial value) initial,
    required TResult Function(VaultLoading value) loading,
    required TResult Function(VaultLoaded value) loaded,
    required TResult Function(VaultFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultInitial value)? initial,
    TResult? Function(VaultLoading value)? loading,
    TResult? Function(VaultLoaded value)? loaded,
    TResult? Function(VaultFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultInitial value)? initial,
    TResult Function(VaultLoading value)? loading,
    TResult Function(VaultLoaded value)? loaded,
    TResult Function(VaultFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class VaultInitial extends VaultState {
  const factory VaultInitial() = _$VaultInitialImpl;
  const VaultInitial._() : super._();
}

/// @nodoc
abstract class _$$VaultLoadingImplCopyWith<$Res> {
  factory _$$VaultLoadingImplCopyWith(
          _$VaultLoadingImpl value, $Res Function(_$VaultLoadingImpl) then) =
      __$$VaultLoadingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String? accountId, List<VaultEntity> vaults});
}

/// @nodoc
class __$$VaultLoadingImplCopyWithImpl<$Res>
    extends _$VaultStateCopyWithImpl<$Res, _$VaultLoadingImpl>
    implements _$$VaultLoadingImplCopyWith<$Res> {
  __$$VaultLoadingImplCopyWithImpl(
      _$VaultLoadingImpl _value, $Res Function(_$VaultLoadingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountId = freezed,
    Object? vaults = null,
  }) {
    return _then(_$VaultLoadingImpl(
      accountId: freezed == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String?,
      vaults: null == vaults
          ? _value._vaults
          : vaults // ignore: cast_nullable_to_non_nullable
              as List<VaultEntity>,
    ));
  }
}

/// @nodoc

class _$VaultLoadingImpl extends VaultLoading {
  const _$VaultLoadingImpl(
      {this.accountId, final List<VaultEntity> vaults = const []})
      : _vaults = vaults,
        super._();

  @override
  final String? accountId;
  final List<VaultEntity> _vaults;
  @override
  @JsonKey()
  List<VaultEntity> get vaults {
    if (_vaults is EqualUnmodifiableListView) return _vaults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vaults);
  }

  @override
  String toString() {
    return 'VaultState.loading(accountId: $accountId, vaults: $vaults)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultLoadingImpl &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            const DeepCollectionEquality().equals(other._vaults, _vaults));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, accountId, const DeepCollectionEquality().hash(_vaults));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultLoadingImplCopyWith<_$VaultLoadingImpl> get copyWith =>
      __$$VaultLoadingImplCopyWithImpl<_$VaultLoadingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? accountId, List<VaultEntity> vaults)
        loading,
    required TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)
        loaded,
    required TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)
        failure,
  }) {
    return loading(accountId, vaults);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult? Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult? Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
  }) {
    return loading?.call(accountId, vaults);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(accountId, vaults);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultInitial value) initial,
    required TResult Function(VaultLoading value) loading,
    required TResult Function(VaultLoaded value) loaded,
    required TResult Function(VaultFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultInitial value)? initial,
    TResult? Function(VaultLoading value)? loading,
    TResult? Function(VaultLoaded value)? loaded,
    TResult? Function(VaultFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultInitial value)? initial,
    TResult Function(VaultLoading value)? loading,
    TResult Function(VaultLoaded value)? loaded,
    TResult Function(VaultFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class VaultLoading extends VaultState {
  const factory VaultLoading(
      {final String? accountId,
      final List<VaultEntity> vaults}) = _$VaultLoadingImpl;
  const VaultLoading._() : super._();

  String? get accountId;
  List<VaultEntity> get vaults;
  @JsonKey(ignore: true)
  _$$VaultLoadingImplCopyWith<_$VaultLoadingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultLoadedImplCopyWith<$Res> {
  factory _$$VaultLoadedImplCopyWith(
          _$VaultLoadedImpl value, $Res Function(_$VaultLoadedImpl) then) =
      __$$VaultLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String accountId,
      List<VaultEntity> vaults,
      BalanceSegregationResult segregation});
}

/// @nodoc
class __$$VaultLoadedImplCopyWithImpl<$Res>
    extends _$VaultStateCopyWithImpl<$Res, _$VaultLoadedImpl>
    implements _$$VaultLoadedImplCopyWith<$Res> {
  __$$VaultLoadedImplCopyWithImpl(
      _$VaultLoadedImpl _value, $Res Function(_$VaultLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountId = null,
    Object? vaults = null,
    Object? segregation = null,
  }) {
    return _then(_$VaultLoadedImpl(
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      vaults: null == vaults
          ? _value._vaults
          : vaults // ignore: cast_nullable_to_non_nullable
              as List<VaultEntity>,
      segregation: null == segregation
          ? _value.segregation
          : segregation // ignore: cast_nullable_to_non_nullable
              as BalanceSegregationResult,
    ));
  }
}

/// @nodoc

class _$VaultLoadedImpl extends VaultLoaded {
  const _$VaultLoadedImpl(
      {required this.accountId,
      required final List<VaultEntity> vaults,
      required this.segregation})
      : _vaults = vaults,
        super._();

  @override
  final String accountId;
  final List<VaultEntity> _vaults;
  @override
  List<VaultEntity> get vaults {
    if (_vaults is EqualUnmodifiableListView) return _vaults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vaults);
  }

  @override
  final BalanceSegregationResult segregation;

  @override
  String toString() {
    return 'VaultState.loaded(accountId: $accountId, vaults: $vaults, segregation: $segregation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultLoadedImpl &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            const DeepCollectionEquality().equals(other._vaults, _vaults) &&
            (identical(other.segregation, segregation) ||
                other.segregation == segregation));
  }

  @override
  int get hashCode => Object.hash(runtimeType, accountId,
      const DeepCollectionEquality().hash(_vaults), segregation);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultLoadedImplCopyWith<_$VaultLoadedImpl> get copyWith =>
      __$$VaultLoadedImplCopyWithImpl<_$VaultLoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? accountId, List<VaultEntity> vaults)
        loading,
    required TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)
        loaded,
    required TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)
        failure,
  }) {
    return loaded(accountId, vaults, segregation);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult? Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult? Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
  }) {
    return loaded?.call(accountId, vaults, segregation);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(accountId, vaults, segregation);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultInitial value) initial,
    required TResult Function(VaultLoading value) loading,
    required TResult Function(VaultLoaded value) loaded,
    required TResult Function(VaultFailure value) failure,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultInitial value)? initial,
    TResult? Function(VaultLoading value)? loading,
    TResult? Function(VaultLoaded value)? loaded,
    TResult? Function(VaultFailure value)? failure,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultInitial value)? initial,
    TResult Function(VaultLoading value)? loading,
    TResult Function(VaultLoaded value)? loaded,
    TResult Function(VaultFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class VaultLoaded extends VaultState {
  const factory VaultLoaded(
      {required final String accountId,
      required final List<VaultEntity> vaults,
      required final BalanceSegregationResult segregation}) = _$VaultLoadedImpl;
  const VaultLoaded._() : super._();

  String get accountId;
  List<VaultEntity> get vaults;
  BalanceSegregationResult get segregation;
  @JsonKey(ignore: true)
  _$$VaultLoadedImplCopyWith<_$VaultLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$VaultFailureImplCopyWith<$Res> {
  factory _$$VaultFailureImplCopyWith(
          _$VaultFailureImpl value, $Res Function(_$VaultFailureImpl) then) =
      __$$VaultFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String message,
      String? accountId,
      List<VaultEntity> vaults,
      BalanceSegregationResult? segregation});
}

/// @nodoc
class __$$VaultFailureImplCopyWithImpl<$Res>
    extends _$VaultStateCopyWithImpl<$Res, _$VaultFailureImpl>
    implements _$$VaultFailureImplCopyWith<$Res> {
  __$$VaultFailureImplCopyWithImpl(
      _$VaultFailureImpl _value, $Res Function(_$VaultFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? accountId = freezed,
    Object? vaults = null,
    Object? segregation = freezed,
  }) {
    return _then(_$VaultFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: freezed == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String?,
      vaults: null == vaults
          ? _value._vaults
          : vaults // ignore: cast_nullable_to_non_nullable
              as List<VaultEntity>,
      segregation: freezed == segregation
          ? _value.segregation
          : segregation // ignore: cast_nullable_to_non_nullable
              as BalanceSegregationResult?,
    ));
  }
}

/// @nodoc

class _$VaultFailureImpl extends VaultFailure {
  const _$VaultFailureImpl(
      {required this.message,
      this.accountId,
      final List<VaultEntity> vaults = const [],
      this.segregation})
      : _vaults = vaults,
        super._();

  @override
  final String message;
  @override
  final String? accountId;
  final List<VaultEntity> _vaults;
  @override
  @JsonKey()
  List<VaultEntity> get vaults {
    if (_vaults is EqualUnmodifiableListView) return _vaults;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_vaults);
  }

  @override
  final BalanceSegregationResult? segregation;

  @override
  String toString() {
    return 'VaultState.failure(message: $message, accountId: $accountId, vaults: $vaults, segregation: $segregation)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VaultFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            const DeepCollectionEquality().equals(other._vaults, _vaults) &&
            (identical(other.segregation, segregation) ||
                other.segregation == segregation));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, accountId,
      const DeepCollectionEquality().hash(_vaults), segregation);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$VaultFailureImplCopyWith<_$VaultFailureImpl> get copyWith =>
      __$$VaultFailureImplCopyWithImpl<_$VaultFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function(String? accountId, List<VaultEntity> vaults)
        loading,
    required TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)
        loaded,
    required TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)
        failure,
  }) {
    return failure(message, accountId, vaults, segregation);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult? Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult? Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
  }) {
    return failure?.call(message, accountId, vaults, segregation);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function(String? accountId, List<VaultEntity> vaults)? loading,
    TResult Function(String accountId, List<VaultEntity> vaults,
            BalanceSegregationResult segregation)?
        loaded,
    TResult Function(String message, String? accountId,
            List<VaultEntity> vaults, BalanceSegregationResult? segregation)?
        failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(message, accountId, vaults, segregation);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(VaultInitial value) initial,
    required TResult Function(VaultLoading value) loading,
    required TResult Function(VaultLoaded value) loaded,
    required TResult Function(VaultFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(VaultInitial value)? initial,
    TResult? Function(VaultLoading value)? loading,
    TResult? Function(VaultLoaded value)? loaded,
    TResult? Function(VaultFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(VaultInitial value)? initial,
    TResult Function(VaultLoading value)? loading,
    TResult Function(VaultLoaded value)? loaded,
    TResult Function(VaultFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class VaultFailure extends VaultState {
  const factory VaultFailure(
      {required final String message,
      final String? accountId,
      final List<VaultEntity> vaults,
      final BalanceSegregationResult? segregation}) = _$VaultFailureImpl;
  const VaultFailure._() : super._();

  String get message;
  String? get accountId;
  List<VaultEntity> get vaults;
  BalanceSegregationResult? get segregation;
  @JsonKey(ignore: true)
  _$$VaultFailureImplCopyWith<_$VaultFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
