// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$DebtEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DebtEventCopyWith<$Res> {
  factory $DebtEventCopyWith(DebtEvent value, $Res Function(DebtEvent) then) =
      _$DebtEventCopyWithImpl<$Res, DebtEvent>;
}

/// @nodoc
class _$DebtEventCopyWithImpl<$Res, $Val extends DebtEvent>
    implements $DebtEventCopyWith<$Res> {
  _$DebtEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$DebtLoadDebtsImplCopyWith<$Res> {
  factory _$$DebtLoadDebtsImplCopyWith(
          _$DebtLoadDebtsImpl value, $Res Function(_$DebtLoadDebtsImpl) then) =
      __$$DebtLoadDebtsImplCopyWithImpl<$Res>;
  @useResult
  $Res call({bool includeSettled});
}

/// @nodoc
class __$$DebtLoadDebtsImplCopyWithImpl<$Res>
    extends _$DebtEventCopyWithImpl<$Res, _$DebtLoadDebtsImpl>
    implements _$$DebtLoadDebtsImplCopyWith<$Res> {
  __$$DebtLoadDebtsImplCopyWithImpl(
      _$DebtLoadDebtsImpl _value, $Res Function(_$DebtLoadDebtsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? includeSettled = null,
  }) {
    return _then(_$DebtLoadDebtsImpl(
      includeSettled: null == includeSettled
          ? _value.includeSettled
          : includeSettled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$DebtLoadDebtsImpl implements DebtLoadDebts {
  const _$DebtLoadDebtsImpl({this.includeSettled = true});

  @override
  @JsonKey()
  final bool includeSettled;

  @override
  String toString() {
    return 'DebtEvent.loadDebts(includeSettled: $includeSettled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtLoadDebtsImpl &&
            (identical(other.includeSettled, includeSettled) ||
                other.includeSettled == includeSettled));
  }

  @override
  int get hashCode => Object.hash(runtimeType, includeSettled);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtLoadDebtsImplCopyWith<_$DebtLoadDebtsImpl> get copyWith =>
      __$$DebtLoadDebtsImplCopyWithImpl<_$DebtLoadDebtsImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) {
    return loadDebts(includeSettled);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) {
    return loadDebts?.call(includeSettled);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) {
    if (loadDebts != null) {
      return loadDebts(includeSettled);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) {
    return loadDebts(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) {
    return loadDebts?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) {
    if (loadDebts != null) {
      return loadDebts(this);
    }
    return orElse();
  }
}

abstract class DebtLoadDebts implements DebtEvent {
  const factory DebtLoadDebts({final bool includeSettled}) =
      _$DebtLoadDebtsImpl;

  bool get includeSettled;
  @JsonKey(ignore: true)
  _$$DebtLoadDebtsImplCopyWith<_$DebtLoadDebtsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtsUpdatedImplCopyWith<$Res> {
  factory _$$DebtsUpdatedImplCopyWith(
          _$DebtsUpdatedImpl value, $Res Function(_$DebtsUpdatedImpl) then) =
      __$$DebtsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<DebtEntity> debts});
}

/// @nodoc
class __$$DebtsUpdatedImplCopyWithImpl<$Res>
    extends _$DebtEventCopyWithImpl<$Res, _$DebtsUpdatedImpl>
    implements _$$DebtsUpdatedImplCopyWith<$Res> {
  __$$DebtsUpdatedImplCopyWithImpl(
      _$DebtsUpdatedImpl _value, $Res Function(_$DebtsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? debts = null,
  }) {
    return _then(_$DebtsUpdatedImpl(
      null == debts
          ? _value._debts
          : debts // ignore: cast_nullable_to_non_nullable
              as List<DebtEntity>,
    ));
  }
}

/// @nodoc

class _$DebtsUpdatedImpl implements DebtsUpdated {
  const _$DebtsUpdatedImpl(final List<DebtEntity> debts) : _debts = debts;

  final List<DebtEntity> _debts;
  @override
  List<DebtEntity> get debts {
    if (_debts is EqualUnmodifiableListView) return _debts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_debts);
  }

  @override
  String toString() {
    return 'DebtEvent.debtsUpdated(debts: $debts)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._debts, _debts));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_debts));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtsUpdatedImplCopyWith<_$DebtsUpdatedImpl> get copyWith =>
      __$$DebtsUpdatedImplCopyWithImpl<_$DebtsUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) {
    return debtsUpdated(debts);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) {
    return debtsUpdated?.call(debts);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) {
    if (debtsUpdated != null) {
      return debtsUpdated(debts);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) {
    return debtsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) {
    return debtsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) {
    if (debtsUpdated != null) {
      return debtsUpdated(this);
    }
    return orElse();
  }
}

abstract class DebtsUpdated implements DebtEvent {
  const factory DebtsUpdated(final List<DebtEntity> debts) = _$DebtsUpdatedImpl;

  List<DebtEntity> get debts;
  @JsonKey(ignore: true)
  _$$DebtsUpdatedImplCopyWith<_$DebtsUpdatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtSplitBillCreatedImplCopyWith<$Res> {
  factory _$$DebtSplitBillCreatedImplCopyWith(_$DebtSplitBillCreatedImpl value,
          $Res Function(_$DebtSplitBillCreatedImpl) then) =
      __$$DebtSplitBillCreatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({SplitBillRequest request});
}

/// @nodoc
class __$$DebtSplitBillCreatedImplCopyWithImpl<$Res>
    extends _$DebtEventCopyWithImpl<$Res, _$DebtSplitBillCreatedImpl>
    implements _$$DebtSplitBillCreatedImplCopyWith<$Res> {
  __$$DebtSplitBillCreatedImplCopyWithImpl(_$DebtSplitBillCreatedImpl _value,
      $Res Function(_$DebtSplitBillCreatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? request = null,
  }) {
    return _then(_$DebtSplitBillCreatedImpl(
      null == request
          ? _value.request
          : request // ignore: cast_nullable_to_non_nullable
              as SplitBillRequest,
    ));
  }
}

/// @nodoc

class _$DebtSplitBillCreatedImpl implements DebtSplitBillCreated {
  const _$DebtSplitBillCreatedImpl(this.request);

  @override
  final SplitBillRequest request;

  @override
  String toString() {
    return 'DebtEvent.splitBillCreated(request: $request)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtSplitBillCreatedImpl &&
            (identical(other.request, request) || other.request == request));
  }

  @override
  int get hashCode => Object.hash(runtimeType, request);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtSplitBillCreatedImplCopyWith<_$DebtSplitBillCreatedImpl>
      get copyWith =>
          __$$DebtSplitBillCreatedImplCopyWithImpl<_$DebtSplitBillCreatedImpl>(
              this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) {
    return splitBillCreated(request);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) {
    return splitBillCreated?.call(request);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) {
    if (splitBillCreated != null) {
      return splitBillCreated(request);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) {
    return splitBillCreated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) {
    return splitBillCreated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) {
    if (splitBillCreated != null) {
      return splitBillCreated(this);
    }
    return orElse();
  }
}

abstract class DebtSplitBillCreated implements DebtEvent {
  const factory DebtSplitBillCreated(final SplitBillRequest request) =
      _$DebtSplitBillCreatedImpl;

  SplitBillRequest get request;
  @JsonKey(ignore: true)
  _$$DebtSplitBillCreatedImplCopyWith<_$DebtSplitBillCreatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtSettledImplCopyWith<$Res> {
  factory _$$DebtSettledImplCopyWith(
          _$DebtSettledImpl value, $Res Function(_$DebtSettledImpl) then) =
      __$$DebtSettledImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String debtId, String accountId, BigInt? amount});
}

/// @nodoc
class __$$DebtSettledImplCopyWithImpl<$Res>
    extends _$DebtEventCopyWithImpl<$Res, _$DebtSettledImpl>
    implements _$$DebtSettledImplCopyWith<$Res> {
  __$$DebtSettledImplCopyWithImpl(
      _$DebtSettledImpl _value, $Res Function(_$DebtSettledImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? debtId = null,
    Object? accountId = null,
    Object? amount = freezed,
  }) {
    return _then(_$DebtSettledImpl(
      debtId: null == debtId
          ? _value.debtId
          : debtId // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: freezed == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as BigInt?,
    ));
  }
}

/// @nodoc

class _$DebtSettledImpl implements DebtSettled {
  const _$DebtSettledImpl(
      {required this.debtId, required this.accountId, this.amount});

  @override
  final String debtId;
  @override
  final String accountId;
  @override
  final BigInt? amount;

  @override
  String toString() {
    return 'DebtEvent.debtSettled(debtId: $debtId, accountId: $accountId, amount: $amount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtSettledImpl &&
            (identical(other.debtId, debtId) || other.debtId == debtId) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, debtId, accountId, amount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtSettledImplCopyWith<_$DebtSettledImpl> get copyWith =>
      __$$DebtSettledImplCopyWithImpl<_$DebtSettledImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) {
    return debtSettled(debtId, accountId, amount);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) {
    return debtSettled?.call(debtId, accountId, amount);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) {
    if (debtSettled != null) {
      return debtSettled(debtId, accountId, amount);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) {
    return debtSettled(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) {
    return debtSettled?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) {
    if (debtSettled != null) {
      return debtSettled(this);
    }
    return orElse();
  }
}

abstract class DebtSettled implements DebtEvent {
  const factory DebtSettled(
      {required final String debtId,
      required final String accountId,
      final BigInt? amount}) = _$DebtSettledImpl;

  String get debtId;
  String get accountId;
  BigInt? get amount;
  @JsonKey(ignore: true)
  _$$DebtSettledImplCopyWith<_$DebtSettledImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$DebtSettlementRevertedImplCopyWith<$Res> {
  factory _$$DebtSettlementRevertedImplCopyWith(
          _$DebtSettlementRevertedImpl value,
          $Res Function(_$DebtSettlementRevertedImpl) then) =
      __$$DebtSettlementRevertedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DebtSettlementReceipt receipt});
}

/// @nodoc
class __$$DebtSettlementRevertedImplCopyWithImpl<$Res>
    extends _$DebtEventCopyWithImpl<$Res, _$DebtSettlementRevertedImpl>
    implements _$$DebtSettlementRevertedImplCopyWith<$Res> {
  __$$DebtSettlementRevertedImplCopyWithImpl(
      _$DebtSettlementRevertedImpl _value,
      $Res Function(_$DebtSettlementRevertedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? receipt = null,
  }) {
    return _then(_$DebtSettlementRevertedImpl(
      null == receipt
          ? _value.receipt
          : receipt // ignore: cast_nullable_to_non_nullable
              as DebtSettlementReceipt,
    ));
  }
}

/// @nodoc

class _$DebtSettlementRevertedImpl implements DebtSettlementReverted {
  const _$DebtSettlementRevertedImpl(this.receipt);

  @override
  final DebtSettlementReceipt receipt;

  @override
  String toString() {
    return 'DebtEvent.settlementReverted(receipt: $receipt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DebtSettlementRevertedImpl &&
            (identical(other.receipt, receipt) || other.receipt == receipt));
  }

  @override
  int get hashCode => Object.hash(runtimeType, receipt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DebtSettlementRevertedImplCopyWith<_$DebtSettlementRevertedImpl>
      get copyWith => __$$DebtSettlementRevertedImplCopyWithImpl<
          _$DebtSettlementRevertedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool includeSettled) loadDebts,
    required TResult Function(List<DebtEntity> debts) debtsUpdated,
    required TResult Function(SplitBillRequest request) splitBillCreated,
    required TResult Function(String debtId, String accountId, BigInt? amount)
        debtSettled,
    required TResult Function(DebtSettlementReceipt receipt) settlementReverted,
  }) {
    return settlementReverted(receipt);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool includeSettled)? loadDebts,
    TResult? Function(List<DebtEntity> debts)? debtsUpdated,
    TResult? Function(SplitBillRequest request)? splitBillCreated,
    TResult? Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult? Function(DebtSettlementReceipt receipt)? settlementReverted,
  }) {
    return settlementReverted?.call(receipt);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool includeSettled)? loadDebts,
    TResult Function(List<DebtEntity> debts)? debtsUpdated,
    TResult Function(SplitBillRequest request)? splitBillCreated,
    TResult Function(String debtId, String accountId, BigInt? amount)?
        debtSettled,
    TResult Function(DebtSettlementReceipt receipt)? settlementReverted,
    required TResult orElse(),
  }) {
    if (settlementReverted != null) {
      return settlementReverted(receipt);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(DebtLoadDebts value) loadDebts,
    required TResult Function(DebtsUpdated value) debtsUpdated,
    required TResult Function(DebtSplitBillCreated value) splitBillCreated,
    required TResult Function(DebtSettled value) debtSettled,
    required TResult Function(DebtSettlementReverted value) settlementReverted,
  }) {
    return settlementReverted(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(DebtLoadDebts value)? loadDebts,
    TResult? Function(DebtsUpdated value)? debtsUpdated,
    TResult? Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult? Function(DebtSettled value)? debtSettled,
    TResult? Function(DebtSettlementReverted value)? settlementReverted,
  }) {
    return settlementReverted?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(DebtLoadDebts value)? loadDebts,
    TResult Function(DebtsUpdated value)? debtsUpdated,
    TResult Function(DebtSplitBillCreated value)? splitBillCreated,
    TResult Function(DebtSettled value)? debtSettled,
    TResult Function(DebtSettlementReverted value)? settlementReverted,
    required TResult orElse(),
  }) {
    if (settlementReverted != null) {
      return settlementReverted(this);
    }
    return orElse();
  }
}

abstract class DebtSettlementReverted implements DebtEvent {
  const factory DebtSettlementReverted(final DebtSettlementReceipt receipt) =
      _$DebtSettlementRevertedImpl;

  DebtSettlementReceipt get receipt;
  @JsonKey(ignore: true)
  _$$DebtSettlementRevertedImplCopyWith<_$DebtSettlementRevertedImpl>
      get copyWith => throw _privateConstructorUsedError;
}
