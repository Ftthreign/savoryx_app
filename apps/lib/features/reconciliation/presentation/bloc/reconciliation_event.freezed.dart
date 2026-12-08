// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reconciliation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ReconciliationEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String accountId, BigInt physicalBalance, String notes)
        submitted,
    required TResult Function() reset,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult? Function()? reset,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult Function()? reset,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationSubmitted value) submitted,
    required TResult Function(ReconciliationReset value) reset,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationSubmitted value)? submitted,
    TResult? Function(ReconciliationReset value)? reset,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationSubmitted value)? submitted,
    TResult Function(ReconciliationReset value)? reset,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReconciliationEventCopyWith<$Res> {
  factory $ReconciliationEventCopyWith(
          ReconciliationEvent value, $Res Function(ReconciliationEvent) then) =
      _$ReconciliationEventCopyWithImpl<$Res, ReconciliationEvent>;
}

/// @nodoc
class _$ReconciliationEventCopyWithImpl<$Res, $Val extends ReconciliationEvent>
    implements $ReconciliationEventCopyWith<$Res> {
  _$ReconciliationEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$ReconciliationSubmittedImplCopyWith<$Res> {
  factory _$$ReconciliationSubmittedImplCopyWith(
          _$ReconciliationSubmittedImpl value,
          $Res Function(_$ReconciliationSubmittedImpl) then) =
      __$$ReconciliationSubmittedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String accountId, BigInt physicalBalance, String notes});
}

/// @nodoc
class __$$ReconciliationSubmittedImplCopyWithImpl<$Res>
    extends _$ReconciliationEventCopyWithImpl<$Res,
        _$ReconciliationSubmittedImpl>
    implements _$$ReconciliationSubmittedImplCopyWith<$Res> {
  __$$ReconciliationSubmittedImplCopyWithImpl(
      _$ReconciliationSubmittedImpl _value,
      $Res Function(_$ReconciliationSubmittedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountId = null,
    Object? physicalBalance = null,
    Object? notes = null,
  }) {
    return _then(_$ReconciliationSubmittedImpl(
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      physicalBalance: null == physicalBalance
          ? _value.physicalBalance
          : physicalBalance // ignore: cast_nullable_to_non_nullable
              as BigInt,
      notes: null == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ReconciliationSubmittedImpl implements ReconciliationSubmitted {
  const _$ReconciliationSubmittedImpl(
      {required this.accountId,
      required this.physicalBalance,
      this.notes = ''});

  @override
  final String accountId;
  @override
  final BigInt physicalBalance;
  @override
  @JsonKey()
  final String notes;

  @override
  String toString() {
    return 'ReconciliationEvent.submitted(accountId: $accountId, physicalBalance: $physicalBalance, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationSubmittedImpl &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.physicalBalance, physicalBalance) ||
                other.physicalBalance == physicalBalance) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, accountId, physicalBalance, notes);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReconciliationSubmittedImplCopyWith<_$ReconciliationSubmittedImpl>
      get copyWith => __$$ReconciliationSubmittedImplCopyWithImpl<
          _$ReconciliationSubmittedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String accountId, BigInt physicalBalance, String notes)
        submitted,
    required TResult Function() reset,
  }) {
    return submitted(accountId, physicalBalance, notes);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult? Function()? reset,
  }) {
    return submitted?.call(accountId, physicalBalance, notes);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult Function()? reset,
    required TResult orElse(),
  }) {
    if (submitted != null) {
      return submitted(accountId, physicalBalance, notes);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationSubmitted value) submitted,
    required TResult Function(ReconciliationReset value) reset,
  }) {
    return submitted(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationSubmitted value)? submitted,
    TResult? Function(ReconciliationReset value)? reset,
  }) {
    return submitted?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationSubmitted value)? submitted,
    TResult Function(ReconciliationReset value)? reset,
    required TResult orElse(),
  }) {
    if (submitted != null) {
      return submitted(this);
    }
    return orElse();
  }
}

abstract class ReconciliationSubmitted implements ReconciliationEvent {
  const factory ReconciliationSubmitted(
      {required final String accountId,
      required final BigInt physicalBalance,
      final String notes}) = _$ReconciliationSubmittedImpl;

  String get accountId;
  BigInt get physicalBalance;
  String get notes;
  @JsonKey(ignore: true)
  _$$ReconciliationSubmittedImplCopyWith<_$ReconciliationSubmittedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ReconciliationResetImplCopyWith<$Res> {
  factory _$$ReconciliationResetImplCopyWith(_$ReconciliationResetImpl value,
          $Res Function(_$ReconciliationResetImpl) then) =
      __$$ReconciliationResetImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ReconciliationResetImplCopyWithImpl<$Res>
    extends _$ReconciliationEventCopyWithImpl<$Res, _$ReconciliationResetImpl>
    implements _$$ReconciliationResetImplCopyWith<$Res> {
  __$$ReconciliationResetImplCopyWithImpl(_$ReconciliationResetImpl _value,
      $Res Function(_$ReconciliationResetImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$ReconciliationResetImpl implements ReconciliationReset {
  const _$ReconciliationResetImpl();

  @override
  String toString() {
    return 'ReconciliationEvent.reset()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReconciliationResetImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            String accountId, BigInt physicalBalance, String notes)
        submitted,
    required TResult Function() reset,
  }) {
    return reset();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult? Function()? reset,
  }) {
    return reset?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String accountId, BigInt physicalBalance, String notes)?
        submitted,
    TResult Function()? reset,
    required TResult orElse(),
  }) {
    if (reset != null) {
      return reset();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ReconciliationSubmitted value) submitted,
    required TResult Function(ReconciliationReset value) reset,
  }) {
    return reset(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ReconciliationSubmitted value)? submitted,
    TResult? Function(ReconciliationReset value)? reset,
  }) {
    return reset?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ReconciliationSubmitted value)? submitted,
    TResult Function(ReconciliationReset value)? reset,
    required TResult orElse(),
  }) {
    if (reset != null) {
      return reset(this);
    }
    return orElse();
  }
}

abstract class ReconciliationReset implements ReconciliationEvent {
  const factory ReconciliationReset() = _$ReconciliationResetImpl;
}
