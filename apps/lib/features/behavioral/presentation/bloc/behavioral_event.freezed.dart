// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'behavioral_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BehavioralEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BehavioralEventCopyWith<$Res> {
  factory $BehavioralEventCopyWith(
          BehavioralEvent value, $Res Function(BehavioralEvent) then) =
      _$BehavioralEventCopyWithImpl<$Res, BehavioralEvent>;
}

/// @nodoc
class _$BehavioralEventCopyWithImpl<$Res, $Val extends BehavioralEvent>
    implements $BehavioralEventCopyWith<$Res> {
  _$BehavioralEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$BehavioralStartedImplCopyWith<$Res> {
  factory _$$BehavioralStartedImplCopyWith(_$BehavioralStartedImpl value,
          $Res Function(_$BehavioralStartedImpl) then) =
      __$$BehavioralStartedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DateTime? referenceUtc});
}

/// @nodoc
class __$$BehavioralStartedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res, _$BehavioralStartedImpl>
    implements _$$BehavioralStartedImplCopyWith<$Res> {
  __$$BehavioralStartedImplCopyWithImpl(_$BehavioralStartedImpl _value,
      $Res Function(_$BehavioralStartedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? referenceUtc = freezed,
  }) {
    return _then(_$BehavioralStartedImpl(
      referenceUtc: freezed == referenceUtc
          ? _value.referenceUtc
          : referenceUtc // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$BehavioralStartedImpl implements BehavioralStarted {
  const _$BehavioralStartedImpl({this.referenceUtc});

  @override
  final DateTime? referenceUtc;

  @override
  String toString() {
    return 'BehavioralEvent.started(referenceUtc: $referenceUtc)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralStartedImpl &&
            (identical(other.referenceUtc, referenceUtc) ||
                other.referenceUtc == referenceUtc));
  }

  @override
  int get hashCode => Object.hash(runtimeType, referenceUtc);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralStartedImplCopyWith<_$BehavioralStartedImpl> get copyWith =>
      __$$BehavioralStartedImplCopyWithImpl<_$BehavioralStartedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return started(referenceUtc);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return started?.call(referenceUtc);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(referenceUtc);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return started(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return started?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(this);
    }
    return orElse();
  }
}

abstract class BehavioralStarted implements BehavioralEvent {
  const factory BehavioralStarted({final DateTime? referenceUtc}) =
      _$BehavioralStartedImpl;

  DateTime? get referenceUtc;
  @JsonKey(ignore: true)
  _$$BehavioralStartedImplCopyWith<_$BehavioralStartedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralItemsUpdatedImplCopyWith<$Res> {
  factory _$$BehavioralItemsUpdatedImplCopyWith(
          _$BehavioralItemsUpdatedImpl value,
          $Res Function(_$BehavioralItemsUpdatedImpl) then) =
      __$$BehavioralItemsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<CostPerUseItemEntity> items});
}

/// @nodoc
class __$$BehavioralItemsUpdatedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res, _$BehavioralItemsUpdatedImpl>
    implements _$$BehavioralItemsUpdatedImplCopyWith<$Res> {
  __$$BehavioralItemsUpdatedImplCopyWithImpl(
      _$BehavioralItemsUpdatedImpl _value,
      $Res Function(_$BehavioralItemsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
  }) {
    return _then(_$BehavioralItemsUpdatedImpl(
      null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<CostPerUseItemEntity>,
    ));
  }
}

/// @nodoc

class _$BehavioralItemsUpdatedImpl implements BehavioralItemsUpdated {
  const _$BehavioralItemsUpdatedImpl(final List<CostPerUseItemEntity> items)
      : _items = items;

  final List<CostPerUseItemEntity> _items;
  @override
  List<CostPerUseItemEntity> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'BehavioralEvent.itemsUpdated(items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralItemsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_items));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralItemsUpdatedImplCopyWith<_$BehavioralItemsUpdatedImpl>
      get copyWith => __$$BehavioralItemsUpdatedImplCopyWithImpl<
          _$BehavioralItemsUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return itemsUpdated(items);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return itemsUpdated?.call(items);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (itemsUpdated != null) {
      return itemsUpdated(items);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return itemsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return itemsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (itemsUpdated != null) {
      return itemsUpdated(this);
    }
    return orElse();
  }
}

abstract class BehavioralItemsUpdated implements BehavioralEvent {
  const factory BehavioralItemsUpdated(final List<CostPerUseItemEntity> items) =
      _$BehavioralItemsUpdatedImpl;

  List<CostPerUseItemEntity> get items;
  @JsonKey(ignore: true)
  _$$BehavioralItemsUpdatedImplCopyWith<_$BehavioralItemsUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralDueAuditsUpdatedImplCopyWith<$Res> {
  factory _$$BehavioralDueAuditsUpdatedImplCopyWith(
          _$BehavioralDueAuditsUpdatedImpl value,
          $Res Function(_$BehavioralDueAuditsUpdatedImpl) then) =
      __$$BehavioralDueAuditsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<DueRegretTransactionEntity> dueAudits});
}

/// @nodoc
class __$$BehavioralDueAuditsUpdatedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res,
        _$BehavioralDueAuditsUpdatedImpl>
    implements _$$BehavioralDueAuditsUpdatedImplCopyWith<$Res> {
  __$$BehavioralDueAuditsUpdatedImplCopyWithImpl(
      _$BehavioralDueAuditsUpdatedImpl _value,
      $Res Function(_$BehavioralDueAuditsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dueAudits = null,
  }) {
    return _then(_$BehavioralDueAuditsUpdatedImpl(
      null == dueAudits
          ? _value._dueAudits
          : dueAudits // ignore: cast_nullable_to_non_nullable
              as List<DueRegretTransactionEntity>,
    ));
  }
}

/// @nodoc

class _$BehavioralDueAuditsUpdatedImpl implements BehavioralDueAuditsUpdated {
  const _$BehavioralDueAuditsUpdatedImpl(
      final List<DueRegretTransactionEntity> dueAudits)
      : _dueAudits = dueAudits;

  final List<DueRegretTransactionEntity> _dueAudits;
  @override
  List<DueRegretTransactionEntity> get dueAudits {
    if (_dueAudits is EqualUnmodifiableListView) return _dueAudits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dueAudits);
  }

  @override
  String toString() {
    return 'BehavioralEvent.dueAuditsUpdated(dueAudits: $dueAudits)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralDueAuditsUpdatedImpl &&
            const DeepCollectionEquality()
                .equals(other._dueAudits, _dueAudits));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_dueAudits));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralDueAuditsUpdatedImplCopyWith<_$BehavioralDueAuditsUpdatedImpl>
      get copyWith => __$$BehavioralDueAuditsUpdatedImplCopyWithImpl<
          _$BehavioralDueAuditsUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return dueAuditsUpdated(dueAudits);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return dueAuditsUpdated?.call(dueAudits);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (dueAuditsUpdated != null) {
      return dueAuditsUpdated(dueAudits);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return dueAuditsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return dueAuditsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (dueAuditsUpdated != null) {
      return dueAuditsUpdated(this);
    }
    return orElse();
  }
}

abstract class BehavioralDueAuditsUpdated implements BehavioralEvent {
  const factory BehavioralDueAuditsUpdated(
          final List<DueRegretTransactionEntity> dueAudits) =
      _$BehavioralDueAuditsUpdatedImpl;

  List<DueRegretTransactionEntity> get dueAudits;
  @JsonKey(ignore: true)
  _$$BehavioralDueAuditsUpdatedImplCopyWith<_$BehavioralDueAuditsUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralSummaryUpdatedImplCopyWith<$Res> {
  factory _$$BehavioralSummaryUpdatedImplCopyWith(
          _$BehavioralSummaryUpdatedImpl value,
          $Res Function(_$BehavioralSummaryUpdatedImpl) then) =
      __$$BehavioralSummaryUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({RegretAuditSummaryEntity summary});

  $RegretAuditSummaryEntityCopyWith<$Res> get summary;
}

/// @nodoc
class __$$BehavioralSummaryUpdatedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res, _$BehavioralSummaryUpdatedImpl>
    implements _$$BehavioralSummaryUpdatedImplCopyWith<$Res> {
  __$$BehavioralSummaryUpdatedImplCopyWithImpl(
      _$BehavioralSummaryUpdatedImpl _value,
      $Res Function(_$BehavioralSummaryUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
  }) {
    return _then(_$BehavioralSummaryUpdatedImpl(
      null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as RegretAuditSummaryEntity,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $RegretAuditSummaryEntityCopyWith<$Res> get summary {
    return $RegretAuditSummaryEntityCopyWith<$Res>(_value.summary, (value) {
      return _then(_value.copyWith(summary: value));
    });
  }
}

/// @nodoc

class _$BehavioralSummaryUpdatedImpl implements BehavioralSummaryUpdated {
  const _$BehavioralSummaryUpdatedImpl(this.summary);

  @override
  final RegretAuditSummaryEntity summary;

  @override
  String toString() {
    return 'BehavioralEvent.summaryUpdated(summary: $summary)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralSummaryUpdatedImpl &&
            (identical(other.summary, summary) || other.summary == summary));
  }

  @override
  int get hashCode => Object.hash(runtimeType, summary);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralSummaryUpdatedImplCopyWith<_$BehavioralSummaryUpdatedImpl>
      get copyWith => __$$BehavioralSummaryUpdatedImplCopyWithImpl<
          _$BehavioralSummaryUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return summaryUpdated(summary);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return summaryUpdated?.call(summary);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (summaryUpdated != null) {
      return summaryUpdated(summary);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return summaryUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return summaryUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (summaryUpdated != null) {
      return summaryUpdated(this);
    }
    return orElse();
  }
}

abstract class BehavioralSummaryUpdated implements BehavioralEvent {
  const factory BehavioralSummaryUpdated(
      final RegretAuditSummaryEntity summary) = _$BehavioralSummaryUpdatedImpl;

  RegretAuditSummaryEntity get summary;
  @JsonKey(ignore: true)
  _$$BehavioralSummaryUpdatedImplCopyWith<_$BehavioralSummaryUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralAddItemRequestedImplCopyWith<$Res> {
  factory _$$BehavioralAddItemRequestedImplCopyWith(
          _$BehavioralAddItemRequestedImpl value,
          $Res Function(_$BehavioralAddItemRequestedImpl) then) =
      __$$BehavioralAddItemRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String itemName, int purchasePriceMinorUnits, DateTime purchasedAt});
}

/// @nodoc
class __$$BehavioralAddItemRequestedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res,
        _$BehavioralAddItemRequestedImpl>
    implements _$$BehavioralAddItemRequestedImplCopyWith<$Res> {
  __$$BehavioralAddItemRequestedImplCopyWithImpl(
      _$BehavioralAddItemRequestedImpl _value,
      $Res Function(_$BehavioralAddItemRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? itemName = null,
    Object? purchasePriceMinorUnits = null,
    Object? purchasedAt = null,
  }) {
    return _then(_$BehavioralAddItemRequestedImpl(
      itemName: null == itemName
          ? _value.itemName
          : itemName // ignore: cast_nullable_to_non_nullable
              as String,
      purchasePriceMinorUnits: null == purchasePriceMinorUnits
          ? _value.purchasePriceMinorUnits
          : purchasePriceMinorUnits // ignore: cast_nullable_to_non_nullable
              as int,
      purchasedAt: null == purchasedAt
          ? _value.purchasedAt
          : purchasedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$BehavioralAddItemRequestedImpl implements BehavioralAddItemRequested {
  const _$BehavioralAddItemRequestedImpl(
      {required this.itemName,
      required this.purchasePriceMinorUnits,
      required this.purchasedAt});

  @override
  final String itemName;
  @override
  final int purchasePriceMinorUnits;
  @override
  final DateTime purchasedAt;

  @override
  String toString() {
    return 'BehavioralEvent.addItemRequested(itemName: $itemName, purchasePriceMinorUnits: $purchasePriceMinorUnits, purchasedAt: $purchasedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralAddItemRequestedImpl &&
            (identical(other.itemName, itemName) ||
                other.itemName == itemName) &&
            (identical(
                    other.purchasePriceMinorUnits, purchasePriceMinorUnits) ||
                other.purchasePriceMinorUnits == purchasePriceMinorUnits) &&
            (identical(other.purchasedAt, purchasedAt) ||
                other.purchasedAt == purchasedAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, itemName, purchasePriceMinorUnits, purchasedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralAddItemRequestedImplCopyWith<_$BehavioralAddItemRequestedImpl>
      get copyWith => __$$BehavioralAddItemRequestedImplCopyWithImpl<
          _$BehavioralAddItemRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return addItemRequested(itemName, purchasePriceMinorUnits, purchasedAt);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return addItemRequested?.call(
        itemName, purchasePriceMinorUnits, purchasedAt);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (addItemRequested != null) {
      return addItemRequested(itemName, purchasePriceMinorUnits, purchasedAt);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return addItemRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return addItemRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (addItemRequested != null) {
      return addItemRequested(this);
    }
    return orElse();
  }
}

abstract class BehavioralAddItemRequested implements BehavioralEvent {
  const factory BehavioralAddItemRequested(
      {required final String itemName,
      required final int purchasePriceMinorUnits,
      required final DateTime purchasedAt}) = _$BehavioralAddItemRequestedImpl;

  String get itemName;
  int get purchasePriceMinorUnits;
  DateTime get purchasedAt;
  @JsonKey(ignore: true)
  _$$BehavioralAddItemRequestedImplCopyWith<_$BehavioralAddItemRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralLogUsageRequestedImplCopyWith<$Res> {
  factory _$$BehavioralLogUsageRequestedImplCopyWith(
          _$BehavioralLogUsageRequestedImpl value,
          $Res Function(_$BehavioralLogUsageRequestedImpl) then) =
      __$$BehavioralLogUsageRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String itemId});
}

/// @nodoc
class __$$BehavioralLogUsageRequestedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res,
        _$BehavioralLogUsageRequestedImpl>
    implements _$$BehavioralLogUsageRequestedImplCopyWith<$Res> {
  __$$BehavioralLogUsageRequestedImplCopyWithImpl(
      _$BehavioralLogUsageRequestedImpl _value,
      $Res Function(_$BehavioralLogUsageRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? itemId = null,
  }) {
    return _then(_$BehavioralLogUsageRequestedImpl(
      null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$BehavioralLogUsageRequestedImpl implements BehavioralLogUsageRequested {
  const _$BehavioralLogUsageRequestedImpl(this.itemId);

  @override
  final String itemId;

  @override
  String toString() {
    return 'BehavioralEvent.logUsageRequested(itemId: $itemId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralLogUsageRequestedImpl &&
            (identical(other.itemId, itemId) || other.itemId == itemId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, itemId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralLogUsageRequestedImplCopyWith<_$BehavioralLogUsageRequestedImpl>
      get copyWith => __$$BehavioralLogUsageRequestedImplCopyWithImpl<
          _$BehavioralLogUsageRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return logUsageRequested(itemId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return logUsageRequested?.call(itemId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (logUsageRequested != null) {
      return logUsageRequested(itemId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return logUsageRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return logUsageRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (logUsageRequested != null) {
      return logUsageRequested(this);
    }
    return orElse();
  }
}

abstract class BehavioralLogUsageRequested implements BehavioralEvent {
  const factory BehavioralLogUsageRequested(final String itemId) =
      _$BehavioralLogUsageRequestedImpl;

  String get itemId;
  @JsonKey(ignore: true)
  _$$BehavioralLogUsageRequestedImplCopyWith<_$BehavioralLogUsageRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$BehavioralSubmitVerdictRequestedImplCopyWith<$Res> {
  factory _$$BehavioralSubmitVerdictRequestedImplCopyWith(
          _$BehavioralSubmitVerdictRequestedImpl value,
          $Res Function(_$BehavioralSubmitVerdictRequestedImpl) then) =
      __$$BehavioralSubmitVerdictRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call(
      {String transactionId, RegretVerdict verdict, String? reflectionNote});
}

/// @nodoc
class __$$BehavioralSubmitVerdictRequestedImplCopyWithImpl<$Res>
    extends _$BehavioralEventCopyWithImpl<$Res,
        _$BehavioralSubmitVerdictRequestedImpl>
    implements _$$BehavioralSubmitVerdictRequestedImplCopyWith<$Res> {
  __$$BehavioralSubmitVerdictRequestedImplCopyWithImpl(
      _$BehavioralSubmitVerdictRequestedImpl _value,
      $Res Function(_$BehavioralSubmitVerdictRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? transactionId = null,
    Object? verdict = null,
    Object? reflectionNote = freezed,
  }) {
    return _then(_$BehavioralSubmitVerdictRequestedImpl(
      transactionId: null == transactionId
          ? _value.transactionId
          : transactionId // ignore: cast_nullable_to_non_nullable
              as String,
      verdict: null == verdict
          ? _value.verdict
          : verdict // ignore: cast_nullable_to_non_nullable
              as RegretVerdict,
      reflectionNote: freezed == reflectionNote
          ? _value.reflectionNote
          : reflectionNote // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$BehavioralSubmitVerdictRequestedImpl
    implements BehavioralSubmitVerdictRequested {
  const _$BehavioralSubmitVerdictRequestedImpl(
      {required this.transactionId,
      required this.verdict,
      this.reflectionNote});

  @override
  final String transactionId;
  @override
  final RegretVerdict verdict;
  @override
  final String? reflectionNote;

  @override
  String toString() {
    return 'BehavioralEvent.submitVerdictRequested(transactionId: $transactionId, verdict: $verdict, reflectionNote: $reflectionNote)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BehavioralSubmitVerdictRequestedImpl &&
            (identical(other.transactionId, transactionId) ||
                other.transactionId == transactionId) &&
            (identical(other.verdict, verdict) || other.verdict == verdict) &&
            (identical(other.reflectionNote, reflectionNote) ||
                other.reflectionNote == reflectionNote));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, transactionId, verdict, reflectionNote);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BehavioralSubmitVerdictRequestedImplCopyWith<
          _$BehavioralSubmitVerdictRequestedImpl>
      get copyWith => __$$BehavioralSubmitVerdictRequestedImplCopyWithImpl<
          _$BehavioralSubmitVerdictRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceUtc) started,
    required TResult Function(List<CostPerUseItemEntity> items) itemsUpdated,
    required TResult Function(List<DueRegretTransactionEntity> dueAudits)
        dueAuditsUpdated,
    required TResult Function(RegretAuditSummaryEntity summary) summaryUpdated,
    required TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)
        addItemRequested,
    required TResult Function(String itemId) logUsageRequested,
    required TResult Function(
            String transactionId, RegretVerdict verdict, String? reflectionNote)
        submitVerdictRequested,
  }) {
    return submitVerdictRequested(transactionId, verdict, reflectionNote);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceUtc)? started,
    TResult? Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult? Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult? Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult? Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult? Function(String itemId)? logUsageRequested,
    TResult? Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
  }) {
    return submitVerdictRequested?.call(transactionId, verdict, reflectionNote);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceUtc)? started,
    TResult Function(List<CostPerUseItemEntity> items)? itemsUpdated,
    TResult Function(List<DueRegretTransactionEntity> dueAudits)?
        dueAuditsUpdated,
    TResult Function(RegretAuditSummaryEntity summary)? summaryUpdated,
    TResult Function(
            String itemName, int purchasePriceMinorUnits, DateTime purchasedAt)?
        addItemRequested,
    TResult Function(String itemId)? logUsageRequested,
    TResult Function(String transactionId, RegretVerdict verdict,
            String? reflectionNote)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (submitVerdictRequested != null) {
      return submitVerdictRequested(transactionId, verdict, reflectionNote);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BehavioralStarted value) started,
    required TResult Function(BehavioralItemsUpdated value) itemsUpdated,
    required TResult Function(BehavioralDueAuditsUpdated value)
        dueAuditsUpdated,
    required TResult Function(BehavioralSummaryUpdated value) summaryUpdated,
    required TResult Function(BehavioralAddItemRequested value)
        addItemRequested,
    required TResult Function(BehavioralLogUsageRequested value)
        logUsageRequested,
    required TResult Function(BehavioralSubmitVerdictRequested value)
        submitVerdictRequested,
  }) {
    return submitVerdictRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BehavioralStarted value)? started,
    TResult? Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult? Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult? Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult? Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult? Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult? Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
  }) {
    return submitVerdictRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BehavioralStarted value)? started,
    TResult Function(BehavioralItemsUpdated value)? itemsUpdated,
    TResult Function(BehavioralDueAuditsUpdated value)? dueAuditsUpdated,
    TResult Function(BehavioralSummaryUpdated value)? summaryUpdated,
    TResult Function(BehavioralAddItemRequested value)? addItemRequested,
    TResult Function(BehavioralLogUsageRequested value)? logUsageRequested,
    TResult Function(BehavioralSubmitVerdictRequested value)?
        submitVerdictRequested,
    required TResult orElse(),
  }) {
    if (submitVerdictRequested != null) {
      return submitVerdictRequested(this);
    }
    return orElse();
  }
}

abstract class BehavioralSubmitVerdictRequested implements BehavioralEvent {
  const factory BehavioralSubmitVerdictRequested(
      {required final String transactionId,
      required final RegretVerdict verdict,
      final String? reflectionNote}) = _$BehavioralSubmitVerdictRequestedImpl;

  String get transactionId;
  RegretVerdict get verdict;
  String? get reflectionNote;
  @JsonKey(ignore: true)
  _$$BehavioralSubmitVerdictRequestedImplCopyWith<
          _$BehavioralSubmitVerdictRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}
