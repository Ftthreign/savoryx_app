// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'behavioral_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BehavioralState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)
        loaded,
    required TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult? Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralInitial value) initial,
    required TResult Function(BehavioralLoading value) loading,
    required TResult Function(BehavioralLoaded value) loaded,
    required TResult Function(BehavioralFailure value) failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralInitial value)? initial,
    TResult? Function(BehavioralLoading value)? loading,
    TResult? Function(BehavioralLoaded value)? loaded,
    TResult? Function(BehavioralFailure value)? failure,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralInitial value)? initial,
    TResult Function(BehavioralLoading value)? loading,
    TResult Function(BehavioralLoaded value)? loaded,
    TResult Function(BehavioralFailure value)? failure,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BehavioralStateCopyWith<$Res> {
  factory $BehavioralStateCopyWith(
          BehavioralState value, $Res Function(BehavioralState) then) =
      _$BehavioralStateCopyWithImpl<$Res, BehavioralState>;
}

/// @nodoc
class _$BehavioralStateCopyWithImpl<$Res, $Val extends BehavioralState>
    implements $BehavioralStateCopyWith<$Res> {
  _$BehavioralStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$BehavioralInitialImplCopyWith<$Res> {
  factory _$$BehavioralInitialImplCopyWith(_$BehavioralInitialImpl value,
          $Res Function(_$BehavioralInitialImpl) then) =
      __$$BehavioralInitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$BehavioralInitialImplCopyWithImpl<$Res>
    extends _$BehavioralStateCopyWithImpl<$Res, _$BehavioralInitialImpl>
    implements _$$BehavioralInitialImplCopyWith<$Res> {
  __$$BehavioralInitialImplCopyWithImpl(_$BehavioralInitialImpl _value,
      $Res Function(_$BehavioralInitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$BehavioralInitialImpl extends BehavioralInitial {
  const _$BehavioralInitialImpl() : super._();

  @override
  String toString() {
    return 'BehavioralState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$BehavioralInitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)
        loaded,
    required TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)
        failure,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult? Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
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
    required TResult Function(BehavioralInitial value) initial,
    required TResult Function(BehavioralLoading value) loading,
    required TResult Function(BehavioralLoaded value) loaded,
    required TResult Function(BehavioralFailure value) failure,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralInitial value)? initial,
    TResult? Function(BehavioralLoading value)? loading,
    TResult? Function(BehavioralLoaded value)? loaded,
    TResult? Function(BehavioralFailure value)? failure,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralInitial value)? initial,
    TResult Function(BehavioralLoading value)? loading,
    TResult Function(BehavioralLoaded value)? loaded,
    TResult Function(BehavioralFailure value)? failure,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class BehavioralInitial extends BehavioralState {
  const factory BehavioralInitial() = _$BehavioralInitialImpl;
  const BehavioralInitial._() : super._();
}

/// @nodoc
abstract class _$$BehavioralLoadingImplCopyWith<$Res> {
  factory _$$BehavioralLoadingImplCopyWith(_$BehavioralLoadingImpl value,
          $Res Function(_$BehavioralLoadingImpl) then) =
      __$$BehavioralLoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$BehavioralLoadingImplCopyWithImpl<$Res>
    extends _$BehavioralStateCopyWithImpl<$Res, _$BehavioralLoadingImpl>
    implements _$$BehavioralLoadingImplCopyWith<$Res> {
  __$$BehavioralLoadingImplCopyWithImpl(_$BehavioralLoadingImpl _value,
      $Res Function(_$BehavioralLoadingImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$BehavioralLoadingImpl extends BehavioralLoading {
  const _$BehavioralLoadingImpl() : super._();

  @override
  String toString() {
    return 'BehavioralState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$BehavioralLoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)
        loaded,
    required TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)
        failure,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult? Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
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
    required TResult Function(BehavioralInitial value) initial,
    required TResult Function(BehavioralLoading value) loading,
    required TResult Function(BehavioralLoaded value) loaded,
    required TResult Function(BehavioralFailure value) failure,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralInitial value)? initial,
    TResult? Function(BehavioralLoading value)? loading,
    TResult? Function(BehavioralLoaded value)? loaded,
    TResult? Function(BehavioralFailure value)? failure,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralInitial value)? initial,
    TResult Function(BehavioralLoading value)? loading,
    TResult Function(BehavioralLoaded value)? loaded,
    TResult Function(BehavioralFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class BehavioralLoading extends BehavioralState {
  const factory BehavioralLoading() = _$BehavioralLoadingImpl;
  const BehavioralLoading._() : super._();
}

/// @nodoc
abstract class _$$BehavioralLoadedImplCopyWith<$Res> {
  factory _$$BehavioralLoadedImplCopyWith(_$BehavioralLoadedImpl value,
          $Res Function(_$BehavioralLoadedImpl) then) =
      __$$BehavioralLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {List<CostPerUseItemEntity> items,
      List<DueRegretTransactionEntity> dueRegretAudits,
      RegretAuditSummaryEntity auditSummary,
      String? statusMessage});

  $RegretAuditSummaryEntityCopyWith<$Res> get auditSummary;
}

/// @nodoc
class __$$BehavioralLoadedImplCopyWithImpl<$Res>
    extends _$BehavioralStateCopyWithImpl<$Res, _$BehavioralLoadedImpl>
    implements _$$BehavioralLoadedImplCopyWith<$Res> {
  __$$BehavioralLoadedImplCopyWithImpl(_$BehavioralLoadedImpl _value,
      $Res Function(_$BehavioralLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? dueRegretAudits = null,
    Object? auditSummary = null,
    Object? statusMessage = freezed,
  }) {
    return _then(_$BehavioralLoadedImpl(
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CostPerUseItemEntity>,
      dueRegretAudits: null == dueRegretAudits
          ? _value._dueRegretAudits
          : dueRegretAudits // ignore: cast_nullable_to_non_nullable
              as List<DueRegretTransactionEntity>,
      auditSummary: null == auditSummary
          ? _value.auditSummary
          : auditSummary // ignore: cast_nullable_to_non_nullable
              as RegretAuditSummaryEntity,
      statusMessage: freezed == statusMessage
          ? _value.statusMessage
          : statusMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $RegretAuditSummaryEntityCopyWith<$Res> get auditSummary {
    return $RegretAuditSummaryEntityCopyWith<$Res>(_value.auditSummary,
        (value) {
      return _then(_value.copyWith(auditSummary: value));
    });
  }
}

/// @nodoc

class _$BehavioralLoadedImpl extends BehavioralLoaded {
  const _$BehavioralLoadedImpl(
      {required final List<CostPerUseItemEntity> items,
      required final List<DueRegretTransactionEntity> dueRegretAudits,
      required this.auditSummary,
      this.statusMessage})
      : _items = items,
        _dueRegretAudits = dueRegretAudits,
        super._();

  final List<CostPerUseItemEntity> _items;
  @override
  List<CostPerUseItemEntity> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  final List<DueRegretTransactionEntity> _dueRegretAudits;
  @override
  List<DueRegretTransactionEntity> get dueRegretAudits {
    if (_dueRegretAudits is EqualUnmodifiableListView) return _dueRegretAudits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dueRegretAudits);
  }

  @override
  final RegretAuditSummaryEntity auditSummary;
  @override
  final String? statusMessage;

  @override
  String toString() {
    return 'BehavioralState.loaded(items: $items, dueRegretAudits: $dueRegretAudits, auditSummary: $auditSummary, statusMessage: $statusMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralLoadedImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            const DeepCollectionEquality()
                .equals(other._dueRegretAudits, _dueRegretAudits) &&
            (identical(other.auditSummary, auditSummary) ||
                other.auditSummary == auditSummary) &&
            (identical(other.statusMessage, statusMessage) ||
                other.statusMessage == statusMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_items),
      const DeepCollectionEquality().hash(_dueRegretAudits),
      auditSummary,
      statusMessage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralLoadedImplCopyWith<_$BehavioralLoadedImpl> get copyWith =>
      __$$BehavioralLoadedImplCopyWithImpl<_$BehavioralLoadedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)
        loaded,
    required TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)
        failure,
  }) {
    return loaded(items, dueRegretAudits, auditSummary, statusMessage);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult? Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
  }) {
    return loaded?.call(items, dueRegretAudits, auditSummary, statusMessage);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(items, dueRegretAudits, auditSummary, statusMessage);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralInitial value) initial,
    required TResult Function(BehavioralLoading value) loading,
    required TResult Function(BehavioralLoaded value) loaded,
    required TResult Function(BehavioralFailure value) failure,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralInitial value)? initial,
    TResult? Function(BehavioralLoading value)? loading,
    TResult? Function(BehavioralLoaded value)? loaded,
    TResult? Function(BehavioralFailure value)? failure,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralInitial value)? initial,
    TResult Function(BehavioralLoading value)? loading,
    TResult Function(BehavioralLoaded value)? loaded,
    TResult Function(BehavioralFailure value)? failure,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class BehavioralLoaded extends BehavioralState {
  const factory BehavioralLoaded(
      {required final List<CostPerUseItemEntity> items,
      required final List<DueRegretTransactionEntity> dueRegretAudits,
      required final RegretAuditSummaryEntity auditSummary,
      final String? statusMessage}) = _$BehavioralLoadedImpl;
  const BehavioralLoaded._() : super._();

  List<CostPerUseItemEntity> get items;
  List<DueRegretTransactionEntity> get dueRegretAudits;
  RegretAuditSummaryEntity get auditSummary;
  String? get statusMessage;
  @JsonKey(ignore: true)
  _$$BehavioralLoadedImplCopyWith<_$BehavioralLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralFailureImplCopyWith<$Res> {
  factory _$$BehavioralFailureImplCopyWith(_$BehavioralFailureImpl value,
          $Res Function(_$BehavioralFailureImpl) then) =
      __$$BehavioralFailureImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String message,
      List<CostPerUseItemEntity> items,
      List<DueRegretTransactionEntity> dueRegretAudits});
}

/// @nodoc
class __$$BehavioralFailureImplCopyWithImpl<$Res>
    extends _$BehavioralStateCopyWithImpl<$Res, _$BehavioralFailureImpl>
    implements _$$BehavioralFailureImplCopyWith<$Res> {
  __$$BehavioralFailureImplCopyWithImpl(_$BehavioralFailureImpl _value,
      $Res Function(_$BehavioralFailureImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
    Object? items = null,
    Object? dueRegretAudits = null,
  }) {
    return _then(_$BehavioralFailureImpl(
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CostPerUseItemEntity>,
      dueRegretAudits: null == dueRegretAudits
          ? _value._dueRegretAudits
          : dueRegretAudits // ignore: cast_nullable_to_non_nullable
              as List<DueRegretTransactionEntity>,
    ));
  }
}

/// @nodoc

class _$BehavioralFailureImpl extends BehavioralFailure {
  const _$BehavioralFailureImpl(
      {required this.message,
      final List<CostPerUseItemEntity> items = const <CostPerUseItemEntity>[],
      final List<DueRegretTransactionEntity> dueRegretAudits =
          const <DueRegretTransactionEntity>[]})
      : _items = items,
        _dueRegretAudits = dueRegretAudits,
        super._();

  @override
  final String message;
  final List<CostPerUseItemEntity> _items;
  @override
  @JsonKey()
  List<CostPerUseItemEntity> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  final List<DueRegretTransactionEntity> _dueRegretAudits;
  @override
  @JsonKey()
  List<DueRegretTransactionEntity> get dueRegretAudits {
    if (_dueRegretAudits is EqualUnmodifiableListView) return _dueRegretAudits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dueRegretAudits);
  }

  @override
  String toString() {
    return 'BehavioralState.failure(message: $message, items: $items, dueRegretAudits: $dueRegretAudits)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralFailureImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            const DeepCollectionEquality()
                .equals(other._dueRegretAudits, _dueRegretAudits));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      message,
      const DeepCollectionEquality().hash(_items),
      const DeepCollectionEquality().hash(_dueRegretAudits));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralFailureImplCopyWith<_$BehavioralFailureImpl> get copyWith =>
      __$$BehavioralFailureImplCopyWithImpl<_$BehavioralFailureImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)
        loaded,
    required TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)
        failure,
  }) {
    return failure(message, items, dueRegretAudits);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult? Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
  }) {
    return failure?.call(message, items, dueRegretAudits);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(
            List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits,
            RegretAuditSummaryEntity auditSummary,
            String? statusMessage)?
        loaded,
    TResult Function(String message, List<CostPerUseItemEntity> items,
            List<DueRegretTransactionEntity> dueRegretAudits)?
        failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(message, items, dueRegretAudits);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralInitial value) initial,
    required TResult Function(BehavioralLoading value) loading,
    required TResult Function(BehavioralLoaded value) loaded,
    required TResult Function(BehavioralFailure value) failure,
  }) {
    return failure(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralInitial value)? initial,
    TResult? Function(BehavioralLoading value)? loading,
    TResult? Function(BehavioralLoaded value)? loaded,
    TResult? Function(BehavioralFailure value)? failure,
  }) {
    return failure?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralInitial value)? initial,
    TResult Function(BehavioralLoading value)? loading,
    TResult Function(BehavioralLoaded value)? loaded,
    TResult Function(BehavioralFailure value)? failure,
    required TResult orElse(),
  }) {
    if (failure != null) {
      return failure(this);
    }
    return orElse();
  }
}

abstract class BehavioralFailure extends BehavioralState {
  const factory BehavioralFailure(
          {required final String message,
          final List<CostPerUseItemEntity> items,
          final List<DueRegretTransactionEntity> dueRegretAudits}) =
      _$BehavioralFailureImpl;
  const BehavioralFailure._() : super._();

  String get message;
  List<CostPerUseItemEntity> get items;
  List<DueRegretTransactionEntity> get dueRegretAudits;
  @JsonKey(ignore: true)
  _$$BehavioralFailureImplCopyWith<_$BehavioralFailureImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
