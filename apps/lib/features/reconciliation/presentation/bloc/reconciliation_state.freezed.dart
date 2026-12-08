// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reconciliation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ReconciliationState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(ReconciliationResultEntity result) success,
    required TResult Function(String message) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(ReconciliationResultEntity result)? success,
    TResult? Function(String message)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(ReconciliationResultEntity result)? success,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationInitial value) initial,
    required TResult Function(ReconciliationSubmitting value) submitting,
    required TResult Function(ReconciliationSuccess value) success,
    required TResult Function(ReconciliationFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationInitial value)? initial,
    TResult? Function(ReconciliationSubmitting value)? submitting,
    TResult? Function(ReconciliationSuccess value)? success,
    TResult? Function(ReconciliationFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationInitial value)? initial,
    TResult Function(ReconciliationSubmitting value)? submitting,
    TResult Function(ReconciliationSuccess value)? success,
    TResult Function(ReconciliationFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReconciliationStateCopyWith<$Res> {
  factory $ReconciliationStateCopyWith(
          ReconciliationState value, $Res Function(ReconciliationState) then) =
      _$ReconciliationStateCopyWithImpl<$Res, ReconciliationState>;
}

/// @nodoc
class _$ReconciliationStateCopyWithImpl<$Res, $Val extends ReconciliationState>
    implements $ReconciliationStateCopyWith<$Res> {
  _$ReconciliationStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$ReconciliationInitialImplCopyWith<$Res> {
  factory _$$ReconciliationInitialImplCopyWith(
          _$ReconciliationInitialImpl value,
          $Res Function(_$ReconciliationInitialImpl) then) =
      __$$ReconciliationInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ReconciliationInitialImplCopyWithImpl<$Res>
    extends _$ReconciliationStateCopyWithImpl<$Res, _$ReconciliationInitialImpl>
    implements _$$ReconciliationInitialImplCopyWith<$Res> {
  __$$ReconciliationInitialImplCopyWithImpl(_$ReconciliationInitialImpl _value,
      $Res Function(_$ReconciliationInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$ReconciliationInitialImpl extends ReconciliationInitial {
  const _$ReconciliationInitialImpl() : super._();

  @override
  String toString() {
    return 'ReconciliationState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(ReconciliationResultEntity result) success,
    required TResult Function(String message) failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(ReconciliationResultEntity result)? success,
    TResult? Function(String message)? failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(ReconciliationResultEntity result)? success,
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
    required TResult Function(ReconciliationInitial value) initial,
    required TResult Function(ReconciliationSubmitting value) submitting,
    required TResult Function(ReconciliationSuccess value) success,
    required TResult Function(ReconciliationFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationInitial value)? initial,
    TResult? Function(ReconciliationSubmitting value)? submitting,
    TResult? Function(ReconciliationSuccess value)? success,
    TResult? Function(ReconciliationFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationInitial value)? initial,
    TResult Function(ReconciliationSubmitting value)? submitting,
    TResult Function(ReconciliationSuccess value)? success,
    TResult Function(ReconciliationFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class ReconciliationInitial extends ReconciliationState {
  const factory ReconciliationInitial() = _$ReconciliationInitialImpl;
  const ReconciliationInitial._() : super._();
}

/// @nodoc
abstract class _$$ReconciliationSubmittingImplCopyWith<$Res> {
  factory _$$ReconciliationSubmittingImplCopyWith(
          _$ReconciliationSubmittingImpl value,
          $Res Function(_$ReconciliationSubmittingImpl) then) =
      __$$ReconciliationSubmittingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ReconciliationSubmittingImplCopyWithImpl<$Res>
    extends _$ReconciliationStateCopyWithImpl<$Res,
        _$ReconciliationSubmittingImpl>
    implements _$$ReconciliationSubmittingImplCopyWith<$Res> {
  __$$ReconciliationSubmittingImplCopyWithImpl(
      _$ReconciliationSubmittingImpl _value,
      $Res Function(_$ReconciliationSubmittingImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$ReconciliationSubmittingImpl extends ReconciliationSubmitting {
  const _$ReconciliationSubmittingImpl() : super._();

  @override
  String toString() {
    return 'ReconciliationState.submitting()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationSubmittingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(ReconciliationResultEntity result) success,
    required TResult Function(String message) failure,
  }) {
    return submitting();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(ReconciliationResultEntity result)? success,
    TResult? Function(String message)? failure,
  }) {
    return submitting?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(ReconciliationResultEntity result)? success,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) {
    if (submitting != null) {
      return submitting();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationInitial value) initial,
    required TResult Function(ReconciliationSubmitting value) submitting,
    required TResult Function(ReconciliationSuccess value) success,
    required TResult Function(ReconciliationFailure value) failure,
  }) {
    return submitting(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationInitial value)? initial,
    TResult? Function(ReconciliationSubmitting value)? submitting,
    TResult? Function(ReconciliationSuccess value)? success,
    TResult? Function(ReconciliationFailure value)? failure,
  }) {
    return submitting?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationInitial value)? initial,
    TResult Function(ReconciliationSubmitting value)? submitting,
    TResult Function(ReconciliationSuccess value)? success,
    TResult Function(ReconciliationFailure value)? failure,
    required TResult orElse(),
  }) {
    if (submitting != null) {
      return submitting(this);
    }
    return orElse();
  }
}

abstract class ReconciliationSubmitting extends ReconciliationState {
  const factory ReconciliationSubmitting() = _$ReconciliationSubmittingImpl;
  const ReconciliationSubmitting._() : super._();
}

/// @nodoc
abstract class _$$ReconciliationSuccessImplCopyWith<$Res> {
  factory _$$ReconciliationSuccessImplCopyWith(
          _$ReconciliationSuccessImpl value,
          $Res Function(_$ReconciliationSuccessImpl) then) =
      __$$ReconciliationSuccessImplCopyWithImpl<$Res>;
  @useResult
  $Res call({ReconciliationResultEntity result});

  $ReconciliationResultEntityCopyWith<$Res> get result;
}

/// @nodoc
class __$$ReconciliationSuccessImplCopyWithImpl<$Res>
    extends _$ReconciliationStateCopyWithImpl<$Res, _$ReconciliationSuccessImpl>
    implements _$$ReconciliationSuccessImplCopyWith<$Res> {
  __$$ReconciliationSuccessImplCopyWithImpl(_$ReconciliationSuccessImpl _value,
      $Res Function(_$ReconciliationSuccessImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? result = null,
  }) {
    return _then(_$ReconciliationSuccessImpl(
      null == result
          ? _value.result
          : result // ignore: cast_nullable_to_non_nullable
              as ReconciliationResultEntity,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $ReconciliationResultEntityCopyWith<$Res> get result {
    return $ReconciliationResultEntityCopyWith<$Res>(_value.result, (value) {
      return _then(_value.copyWith(result: value));
    });
  }
}

/// @nodoc

class _$ReconciliationSuccessImpl extends ReconciliationSuccess {
  const _$ReconciliationSuccessImpl(this.result) : super._();

  @override
  final ReconciliationResultEntity result;

  @override
  String toString() {
    return 'ReconciliationState.success(result: $result)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationSuccessImpl &&
            (identical(other.result, result) || other.result == result));
  }

  @override
  int get hashCode => Object.hash(runtimeType, result);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReconciliationSuccessImplCopyWith<_$ReconciliationSuccessImpl>
      get copyWith => __$$ReconciliationSuccessImplCopyWithImpl<
          _$ReconciliationSuccessImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(ReconciliationResultEntity result) success,
    required TResult Function(String message) failure,
  }) {
    return success(result);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(ReconciliationResultEntity result)? success,
    TResult? Function(String message)? failure,
  }) {
    return success?.call(result);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(ReconciliationResultEntity result)? success,
    TResult Function(String message)? failure,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(result);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationInitial value) initial,
    required TResult Function(ReconciliationSubmitting value) submitting,
    required TResult Function(ReconciliationSuccess value) success,
    required TResult Function(ReconciliationFailure value) failure,
  }) {
    return success(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationInitial value)? initial,
    TResult? Function(ReconciliationSubmitting value)? submitting,
    TResult? Function(ReconciliationSuccess value)? success,
    TResult? Function(ReconciliationFailure value)? failure,
  }) {
    return success?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationInitial value)? initial,
    TResult Function(ReconciliationSubmitting value)? submitting,
    TResult Function(ReconciliationSuccess value)? success,
    TResult Function(ReconciliationFailure value)? failure,
    required TResult orElse(),
  }) {
    if (success != null) {
      return success(this);
    }
    return orElse();
  }
}

abstract class ReconciliationSuccess extends ReconciliationState {
  const factory ReconciliationSuccess(final ReconciliationResultEntity result) =
      _$ReconciliationSuccessImpl;
  const ReconciliationSuccess._() : super._();

  ReconciliationResultEntity get result;
  @JsonKey(ignore: true)
  _$$ReconciliationSuccessImplCopyWith<_$ReconciliationSuccessImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ReconciliationFailureImplCopyWith<$Res> {
  factory _$$ReconciliationFailureImplCopyWith(
          _$ReconciliationFailureImpl value,
          $Res Function(_$ReconciliationFailureImpl) then) =
      __$$ReconciliationFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ReconciliationFailureImplCopyWithImpl<$Res>
    extends _$ReconciliationStateCopyWithImpl<$Res, _$ReconciliationFailureImpl>
    implements _$$ReconciliationFailureImplCopyWith<$Res> {
  __$$ReconciliationFailureImplCopyWithImpl(_$ReconciliationFailureImpl _value,
      $Res Function(_$ReconciliationFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ReconciliationFailureImpl(
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ReconciliationFailureImpl extends ReconciliationFailure {
  const _$ReconciliationFailureImpl(this.message) : super._();

  @override
  final String message;

  @override
  String toString() {
    return 'ReconciliationState.failure(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationFailureImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReconciliationFailureImplCopyWith<_$ReconciliationFailureImpl>
      get copyWith => __$$ReconciliationFailureImplCopyWithImpl<
          _$ReconciliationFailureImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() submitting,
    required TResult Function(ReconciliationResultEntity result) success,
    required TResult Function(String message) failure,
  }) {
    return failure(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? submitting,
    TResult? Function(ReconciliationResultEntity result)? success,
    TResult? Function(String message)? failure,
  }) {
    return failure?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? submitting,
    TResult Function(ReconciliationResultEntity result)? success,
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
    required TResult Function(ReconciliationInitial value) initial,
    required TResult Function(ReconciliationSubmitting value) submitting,
    required TResult Function(ReconciliationSuccess value) success,
    required TResult Function(ReconciliationFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationInitial value)? initial,
    TResult? Function(ReconciliationSubmitting value)? submitting,
    TResult? Function(ReconciliationSuccess value)? success,
    TResult? Function(ReconciliationFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationInitial value)? initial,
    TResult Function(ReconciliationSubmitting value)? submitting,
    TResult Function(ReconciliationSuccess value)? success,
    TResult Function(ReconciliationFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class ReconciliationFailure extends ReconciliationState {
  const factory ReconciliationFailure(final String message) =
      _$ReconciliationFailureImpl;
  const ReconciliationFailure._() : super._();

  String get message;
  @JsonKey(ignore: true)
  _$$ReconciliationFailureImplCopyWith<_$ReconciliationFailureImpl>
      get copyWith => throw _privateConstructorUsedError;
}
