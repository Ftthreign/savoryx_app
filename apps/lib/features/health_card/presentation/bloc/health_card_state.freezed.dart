// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_card_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$HealthCardState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            ExecutiveHealthEntity report, bool isPrivacyMasked)
        loaded,
    required TResult Function(String message) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult? Function(String message)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardInitial value) initial,
    required TResult Function(HealthCardLoading value) loading,
    required TResult Function(HealthCardLoaded value) loaded,
    required TResult Function(HealthCardFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardInitial value)? initial,
    TResult? Function(HealthCardLoading value)? loading,
    TResult? Function(HealthCardLoaded value)? loaded,
    TResult? Function(HealthCardFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardInitial value)? initial,
    TResult Function(HealthCardLoading value)? loading,
    TResult Function(HealthCardLoaded value)? loaded,
    TResult Function(HealthCardFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HealthCardStateCopyWith<$Res> {
  factory $HealthCardStateCopyWith(
          HealthCardState value, $Res Function(HealthCardState) then) =
      _$HealthCardStateCopyWithImpl<$Res, HealthCardState>;
}

/// @nodoc
class _$HealthCardStateCopyWithImpl<$Res, $Val extends HealthCardState>
    implements $HealthCardStateCopyWith<$Res> {
  _$HealthCardStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$HealthCardInitialImplCopyWith<$Res> {
  factory _$$HealthCardInitialImplCopyWith(_$HealthCardInitialImpl value,
          $Res Function(_$HealthCardInitialImpl) then) =
      __$$HealthCardInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$HealthCardInitialImplCopyWithImpl<$Res>
    extends _$HealthCardStateCopyWithImpl<$Res, _$HealthCardInitialImpl>
    implements _$$HealthCardInitialImplCopyWith<$Res> {
  __$$HealthCardInitialImplCopyWithImpl(_$HealthCardInitialImpl _value,
      $Res Function(_$HealthCardInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$HealthCardInitialImpl extends HealthCardInitial {
  const _$HealthCardInitialImpl() : super._();

  @override
  String toString() {
    return 'HealthCardState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$HealthCardInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            ExecutiveHealthEntity report, bool isPrivacyMasked)
        loaded,
    required TResult Function(String message) failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult? Function(String message)? failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult Function(String message)? failure,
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
    required TResult Function(HealthCardInitial value) initial,
    required TResult Function(HealthCardLoading value) loading,
    required TResult Function(HealthCardLoaded value) loaded,
    required TResult Function(HealthCardFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardInitial value)? initial,
    TResult? Function(HealthCardLoading value)? loading,
    TResult? Function(HealthCardLoaded value)? loaded,
    TResult? Function(HealthCardFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardInitial value)? initial,
    TResult Function(HealthCardLoading value)? loading,
    TResult Function(HealthCardLoaded value)? loaded,
    TResult Function(HealthCardFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class HealthCardInitial extends HealthCardState {
  const factory HealthCardInitial() = _$HealthCardInitialImpl;
  const HealthCardInitial._() : super._();
}

/// @nodoc
abstract class _$$HealthCardLoadingImplCopyWith<$Res> {
  factory _$$HealthCardLoadingImplCopyWith(_$HealthCardLoadingImpl value,
          $Res Function(_$HealthCardLoadingImpl) then) =
      __$$HealthCardLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$HealthCardLoadingImplCopyWithImpl<$Res>
    extends _$HealthCardStateCopyWithImpl<$Res, _$HealthCardLoadingImpl>
    implements _$$HealthCardLoadingImplCopyWith<$Res> {
  __$$HealthCardLoadingImplCopyWithImpl(_$HealthCardLoadingImpl _value,
      $Res Function(_$HealthCardLoadingImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$HealthCardLoadingImpl extends HealthCardLoading {
  const _$HealthCardLoadingImpl() : super._();

  @override
  String toString() {
    return 'HealthCardState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$HealthCardLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            ExecutiveHealthEntity report, bool isPrivacyMasked)
        loaded,
    required TResult Function(String message) failure,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult? Function(String message)? failure,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardInitial value) initial,
    required TResult Function(HealthCardLoading value) loading,
    required TResult Function(HealthCardLoaded value) loaded,
    required TResult Function(HealthCardFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardInitial value)? initial,
    TResult? Function(HealthCardLoading value)? loading,
    TResult? Function(HealthCardLoaded value)? loaded,
    TResult? Function(HealthCardFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardInitial value)? initial,
    TResult Function(HealthCardLoading value)? loading,
    TResult Function(HealthCardLoaded value)? loaded,
    TResult Function(HealthCardFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class HealthCardLoading extends HealthCardState {
  const factory HealthCardLoading() = _$HealthCardLoadingImpl;
  const HealthCardLoading._() : super._();
}

/// @nodoc
abstract class _$$HealthCardLoadedImplCopyWith<$Res> {
  factory _$$HealthCardLoadedImplCopyWith(_$HealthCardLoadedImpl value,
          $Res Function(_$HealthCardLoadedImpl) then) =
      __$$HealthCardLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({ExecutiveHealthEntity report, bool isPrivacyMasked});

  $ExecutiveHealthEntityCopyWith<$Res> get report;
}

/// @nodoc
class __$$HealthCardLoadedImplCopyWithImpl<$Res>
    extends _$HealthCardStateCopyWithImpl<$Res, _$HealthCardLoadedImpl>
    implements _$$HealthCardLoadedImplCopyWith<$Res> {
  __$$HealthCardLoadedImplCopyWithImpl(_$HealthCardLoadedImpl _value,
      $Res Function(_$HealthCardLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? report = null,
    Object? isPrivacyMasked = null,
  }) {
    return _then(_$HealthCardLoadedImpl(
      report: null == report
          ? _value.report
          : report // ignore: cast_nullable_to_non_nullable
              as ExecutiveHealthEntity,
      isPrivacyMasked: null == isPrivacyMasked
          ? _value.isPrivacyMasked
          : isPrivacyMasked // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $ExecutiveHealthEntityCopyWith<$Res> get report {
    return $ExecutiveHealthEntityCopyWith<$Res>(_value.report, (value) {
      return _then(_value.copyWith(report: value));
    });
  }
}

/// @nodoc

class _$HealthCardLoadedImpl extends HealthCardLoaded {
  const _$HealthCardLoadedImpl(
      {required this.report, this.isPrivacyMasked = false})
      : super._();

  @override
  final ExecutiveHealthEntity report;
  @override
  @JsonKey()
  final bool isPrivacyMasked;

  @override
  String toString() {
    return 'HealthCardState.loaded(report: $report, isPrivacyMasked: $isPrivacyMasked)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthCardLoadedImpl &&
            (identical(other.report, report) || other.report == report) &&
            (identical(other.isPrivacyMasked, isPrivacyMasked) ||
                other.isPrivacyMasked == isPrivacyMasked));
  }

  @override
  int get hashCode => Object.hash(runtimeType, report, isPrivacyMasked);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthCardLoadedImplCopyWith<_$HealthCardLoadedImpl> get copyWith =>
      __$$HealthCardLoadedImplCopyWithImpl<_$HealthCardLoadedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            ExecutiveHealthEntity report, bool isPrivacyMasked)
        loaded,
    required TResult Function(String message) failure,
  }) {
    return loaded(report, isPrivacyMasked);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult? Function(String message)? failure,
  }) {
    return loaded?.call(report, isPrivacyMasked);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(report, isPrivacyMasked);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardInitial value) initial,
    required TResult Function(HealthCardLoading value) loading,
    required TResult Function(HealthCardLoaded value) loaded,
    required TResult Function(HealthCardFailure value) failure,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardInitial value)? initial,
    TResult? Function(HealthCardLoading value)? loading,
    TResult? Function(HealthCardLoaded value)? loaded,
    TResult? Function(HealthCardFailure value)? failure,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardInitial value)? initial,
    TResult Function(HealthCardLoading value)? loading,
    TResult Function(HealthCardLoaded value)? loaded,
    TResult Function(HealthCardFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class HealthCardLoaded extends HealthCardState {
  const factory HealthCardLoaded(
      {required final ExecutiveHealthEntity report,
      final bool isPrivacyMasked}) = _$HealthCardLoadedImpl;
  const HealthCardLoaded._() : super._();

  ExecutiveHealthEntity get report;
  bool get isPrivacyMasked;
  @JsonKey(ignore: true)
  _$$HealthCardLoadedImplCopyWith<_$HealthCardLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$HealthCardFailureImplCopyWith<$Res> {
  factory _$$HealthCardFailureImplCopyWith(_$HealthCardFailureImpl value,
          $Res Function(_$HealthCardFailureImpl) then) =
      __$$HealthCardFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$HealthCardFailureImplCopyWithImpl<$Res>
    extends _$HealthCardStateCopyWithImpl<$Res, _$HealthCardFailureImpl>
    implements _$$HealthCardFailureImplCopyWith<$Res> {
  __$$HealthCardFailureImplCopyWithImpl(_$HealthCardFailureImpl _value,
      $Res Function(_$HealthCardFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$HealthCardFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$HealthCardFailureImpl extends HealthCardFailure {
  const _$HealthCardFailureImpl({required this.message}) : super._();

  @override
  final String message;

  @override
  String toString() {
    return 'HealthCardState.failure(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthCardFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthCardFailureImplCopyWith<_$HealthCardFailureImpl> get copyWith =>
      __$$HealthCardFailureImplCopyWithImpl<_$HealthCardFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            ExecutiveHealthEntity report, bool isPrivacyMasked)
        loaded,
    required TResult Function(String message) failure,
  }) {
    return failure(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult? Function(String message)? failure,
  }) {
    return failure?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(ExecutiveHealthEntity report, bool isPrivacyMasked)?
        loaded,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardInitial value) initial,
    required TResult Function(HealthCardLoading value) loading,
    required TResult Function(HealthCardLoaded value) loaded,
    required TResult Function(HealthCardFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardInitial value)? initial,
    TResult? Function(HealthCardLoading value)? loading,
    TResult? Function(HealthCardLoaded value)? loaded,
    TResult? Function(HealthCardFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardInitial value)? initial,
    TResult Function(HealthCardLoading value)? loading,
    TResult Function(HealthCardLoaded value)? loaded,
    TResult Function(HealthCardFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class HealthCardFailure extends HealthCardState {
  const factory HealthCardFailure({required final String message}) =
      _$HealthCardFailureImpl;
  const HealthCardFailure._() : super._();

  String get message;
  @JsonKey(ignore: true)
  _$$HealthCardFailureImplCopyWith<_$HealthCardFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
