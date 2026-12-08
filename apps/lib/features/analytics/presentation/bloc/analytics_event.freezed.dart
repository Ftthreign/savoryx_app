// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'analytics_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AnalyticsEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(AnalyticsPeriod period) started,
    required TResult Function(AnalyticsPeriod period) periodChanged,
    required TResult Function(int? index) segmentToggled,
    required TResult Function(AnalyticsSummaryEntity summary) summaryUpdated,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsPeriod period)? started,
    TResult? Function(AnalyticsPeriod period)? periodChanged,
    TResult? Function(int? index)? segmentToggled,
    TResult? Function(AnalyticsSummaryEntity summary)? summaryUpdated,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(AnalyticsPeriod period)? started,
    TResult Function(AnalyticsPeriod period)? periodChanged,
    TResult Function(int? index)? segmentToggled,
    TResult Function(AnalyticsSummaryEntity summary)? summaryUpdated,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AnalyticsStarted value) started,
    required TResult Function(AnalyticsPeriodChanged value) periodChanged,
    required TResult Function(AnalyticsSegmentToggled value) segmentToggled,
    required TResult Function(AnalyticsSummaryUpdated value) summaryUpdated,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsStarted value)? started,
    TResult? Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult? Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult? Function(AnalyticsSummaryUpdated value)? summaryUpdated,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AnalyticsStarted value)? started,
    TResult Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult Function(AnalyticsSummaryUpdated value)? summaryUpdated,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnalyticsEventCopyWith<$Res> {
  factory $AnalyticsEventCopyWith(
          AnalyticsEvent value, $Res Function(AnalyticsEvent) then) =
      _$AnalyticsEventCopyWithImpl<$Res, AnalyticsEvent>;
}

/// @nodoc
class _$AnalyticsEventCopyWithImpl<$Res, $Val extends AnalyticsEvent>
    implements $AnalyticsEventCopyWith<$Res> {
  _$AnalyticsEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$AnalyticsStartedImplCopyWith<$Res> {
  factory _$$AnalyticsStartedImplCopyWith(_$AnalyticsStartedImpl value,
          $Res Function(_$AnalyticsStartedImpl) then) =
      __$$AnalyticsStartedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AnalyticsPeriod period});
}

/// @nodoc
class __$$AnalyticsStartedImplCopyWithImpl<$Res>
    extends _$AnalyticsEventCopyWithImpl<$Res, _$AnalyticsStartedImpl>
    implements _$$AnalyticsStartedImplCopyWith<$Res> {
  __$$AnalyticsStartedImplCopyWithImpl(_$AnalyticsStartedImpl _value,
      $Res Function(_$AnalyticsStartedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
  }) {
    return _then(_$AnalyticsStartedImpl(
      period: null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as AnalyticsPeriod,
    ));
  }
}

/// @nodoc

class _$AnalyticsStartedImpl implements AnalyticsStarted {
  const _$AnalyticsStartedImpl({this.period = AnalyticsPeriod.currentMonth});

  @override
  @JsonKey()
  final AnalyticsPeriod period;

  @override
  String toString() {
    return 'AnalyticsEvent.started(period: $period)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsStartedImpl &&
            (identical(other.period, period) || other.period == period));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsStartedImplCopyWith<_$AnalyticsStartedImpl> get copyWith =>
      __$$AnalyticsStartedImplCopyWithImpl<_$AnalyticsStartedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(AnalyticsPeriod period) started,
    required TResult Function(AnalyticsPeriod period) periodChanged,
    required TResult Function(int? index) segmentToggled,
    required TResult Function(AnalyticsSummaryEntity summary) summaryUpdated,
  }) {
    return started(period);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsPeriod period)? started,
    TResult? Function(AnalyticsPeriod period)? periodChanged,
    TResult? Function(int? index)? segmentToggled,
    TResult? Function(AnalyticsSummaryEntity summary)? summaryUpdated,
  }) {
    return started?.call(period);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(AnalyticsPeriod period)? started,
    TResult Function(AnalyticsPeriod period)? periodChanged,
    TResult Function(int? index)? segmentToggled,
    TResult Function(AnalyticsSummaryEntity summary)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(period);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AnalyticsStarted value) started,
    required TResult Function(AnalyticsPeriodChanged value) periodChanged,
    required TResult Function(AnalyticsSegmentToggled value) segmentToggled,
    required TResult Function(AnalyticsSummaryUpdated value) summaryUpdated,
  }) {
    return started(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsStarted value)? started,
    TResult? Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult? Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult? Function(AnalyticsSummaryUpdated value)? summaryUpdated,
  }) {
    return started?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AnalyticsStarted value)? started,
    TResult Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult Function(AnalyticsSummaryUpdated value)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(this);
    }
    return orElse();
  }
}

abstract class AnalyticsStarted implements AnalyticsEvent {
  const factory AnalyticsStarted({final AnalyticsPeriod period}) =
      _$AnalyticsStartedImpl;

  AnalyticsPeriod get period;
  @JsonKey(ignore: true)
  _$$AnalyticsStartedImplCopyWith<_$AnalyticsStartedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AnalyticsPeriodChangedImplCopyWith<$Res> {
  factory _$$AnalyticsPeriodChangedImplCopyWith(
          _$AnalyticsPeriodChangedImpl value,
          $Res Function(_$AnalyticsPeriodChangedImpl) then) =
      __$$AnalyticsPeriodChangedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AnalyticsPeriod period});
}

/// @nodoc
class __$$AnalyticsPeriodChangedImplCopyWithImpl<$Res>
    extends _$AnalyticsEventCopyWithImpl<$Res, _$AnalyticsPeriodChangedImpl>
    implements _$$AnalyticsPeriodChangedImplCopyWith<$Res> {
  __$$AnalyticsPeriodChangedImplCopyWithImpl(
      _$AnalyticsPeriodChangedImpl _value,
      $Res Function(_$AnalyticsPeriodChangedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? period = null,
  }) {
    return _then(_$AnalyticsPeriodChangedImpl(
      null == period
          ? _value.period
          : period // ignore: cast_nullable_to_non_nullable
              as AnalyticsPeriod,
    ));
  }
}

/// @nodoc

class _$AnalyticsPeriodChangedImpl implements AnalyticsPeriodChanged {
  const _$AnalyticsPeriodChangedImpl(this.period);

  @override
  final AnalyticsPeriod period;

  @override
  String toString() {
    return 'AnalyticsEvent.periodChanged(period: $period)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsPeriodChangedImpl &&
            (identical(other.period, period) || other.period == period));
  }

  @override
  int get hashCode => Object.hash(runtimeType, period);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsPeriodChangedImplCopyWith<_$AnalyticsPeriodChangedImpl>
      get copyWith => __$$AnalyticsPeriodChangedImplCopyWithImpl<
          _$AnalyticsPeriodChangedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(AnalyticsPeriod period) started,
    required TResult Function(AnalyticsPeriod period) periodChanged,
    required TResult Function(int? index) segmentToggled,
    required TResult Function(AnalyticsSummaryEntity summary) summaryUpdated,
  }) {
    return periodChanged(period);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsPeriod period)? started,
    TResult? Function(AnalyticsPeriod period)? periodChanged,
    TResult? Function(int? index)? segmentToggled,
    TResult? Function(AnalyticsSummaryEntity summary)? summaryUpdated,
  }) {
    return periodChanged?.call(period);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(AnalyticsPeriod period)? started,
    TResult Function(AnalyticsPeriod period)? periodChanged,
    TResult Function(int? index)? segmentToggled,
    TResult Function(AnalyticsSummaryEntity summary)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (periodChanged != null) {
      return periodChanged(period);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AnalyticsStarted value) started,
    required TResult Function(AnalyticsPeriodChanged value) periodChanged,
    required TResult Function(AnalyticsSegmentToggled value) segmentToggled,
    required TResult Function(AnalyticsSummaryUpdated value) summaryUpdated,
  }) {
    return periodChanged(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsStarted value)? started,
    TResult? Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult? Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult? Function(AnalyticsSummaryUpdated value)? summaryUpdated,
  }) {
    return periodChanged?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AnalyticsStarted value)? started,
    TResult Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult Function(AnalyticsSummaryUpdated value)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (periodChanged != null) {
      return periodChanged(this);
    }
    return orElse();
  }
}

abstract class AnalyticsPeriodChanged implements AnalyticsEvent {
  const factory AnalyticsPeriodChanged(final AnalyticsPeriod period) =
      _$AnalyticsPeriodChangedImpl;

  AnalyticsPeriod get period;
  @JsonKey(ignore: true)
  _$$AnalyticsPeriodChangedImplCopyWith<_$AnalyticsPeriodChangedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AnalyticsSegmentToggledImplCopyWith<$Res> {
  factory _$$AnalyticsSegmentToggledImplCopyWith(
          _$AnalyticsSegmentToggledImpl value,
          $Res Function(_$AnalyticsSegmentToggledImpl) then) =
      __$$AnalyticsSegmentToggledImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int? index});
}

/// @nodoc
class __$$AnalyticsSegmentToggledImplCopyWithImpl<$Res>
    extends _$AnalyticsEventCopyWithImpl<$Res, _$AnalyticsSegmentToggledImpl>
    implements _$$AnalyticsSegmentToggledImplCopyWith<$Res> {
  __$$AnalyticsSegmentToggledImplCopyWithImpl(
      _$AnalyticsSegmentToggledImpl _value,
      $Res Function(_$AnalyticsSegmentToggledImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? index = freezed,
  }) {
    return _then(_$AnalyticsSegmentToggledImpl(
      freezed == index
          ? _value.index
          : index // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class _$AnalyticsSegmentToggledImpl implements AnalyticsSegmentToggled {
  const _$AnalyticsSegmentToggledImpl(this.index);

  @override
  final int? index;

  @override
  String toString() {
    return 'AnalyticsEvent.segmentToggled(index: $index)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsSegmentToggledImpl &&
            (identical(other.index, index) || other.index == index));
  }

  @override
  int get hashCode => Object.hash(runtimeType, index);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsSegmentToggledImplCopyWith<_$AnalyticsSegmentToggledImpl>
      get copyWith => __$$AnalyticsSegmentToggledImplCopyWithImpl<
          _$AnalyticsSegmentToggledImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(AnalyticsPeriod period) started,
    required TResult Function(AnalyticsPeriod period) periodChanged,
    required TResult Function(int? index) segmentToggled,
    required TResult Function(AnalyticsSummaryEntity summary) summaryUpdated,
  }) {
    return segmentToggled(index);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsPeriod period)? started,
    TResult? Function(AnalyticsPeriod period)? periodChanged,
    TResult? Function(int? index)? segmentToggled,
    TResult? Function(AnalyticsSummaryEntity summary)? summaryUpdated,
  }) {
    return segmentToggled?.call(index);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(AnalyticsPeriod period)? started,
    TResult Function(AnalyticsPeriod period)? periodChanged,
    TResult Function(int? index)? segmentToggled,
    TResult Function(AnalyticsSummaryEntity summary)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (segmentToggled != null) {
      return segmentToggled(index);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(AnalyticsStarted value) started,
    required TResult Function(AnalyticsPeriodChanged value) periodChanged,
    required TResult Function(AnalyticsSegmentToggled value) segmentToggled,
    required TResult Function(AnalyticsSummaryUpdated value) summaryUpdated,
  }) {
    return segmentToggled(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsStarted value)? started,
    TResult? Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult? Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult? Function(AnalyticsSummaryUpdated value)? summaryUpdated,
  }) {
    return segmentToggled?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AnalyticsStarted value)? started,
    TResult Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult Function(AnalyticsSummaryUpdated value)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (segmentToggled != null) {
      return segmentToggled(this);
    }
    return orElse();
  }
}

abstract class AnalyticsSegmentToggled implements AnalyticsEvent {
  const factory AnalyticsSegmentToggled(final int? index) =
      _$AnalyticsSegmentToggledImpl;

  int? get index;
  @JsonKey(ignore: true)
  _$$AnalyticsSegmentToggledImplCopyWith<_$AnalyticsSegmentToggledImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AnalyticsSummaryUpdatedImplCopyWith<$Res> {
  factory _$$AnalyticsSummaryUpdatedImplCopyWith(
          _$AnalyticsSummaryUpdatedImpl value,
          $Res Function(_$AnalyticsSummaryUpdatedImpl) then) =
      __$$AnalyticsSummaryUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AnalyticsSummaryEntity summary});

  $AnalyticsSummaryEntityCopyWith<$Res> get summary;
}

/// @nodoc
class __$$AnalyticsSummaryUpdatedImplCopyWithImpl<$Res>
    extends _$AnalyticsEventCopyWithImpl<$Res, _$AnalyticsSummaryUpdatedImpl>
    implements _$$AnalyticsSummaryUpdatedImplCopyWith<$Res> {
  __$$AnalyticsSummaryUpdatedImplCopyWithImpl(
      _$AnalyticsSummaryUpdatedImpl _value,
      $Res Function(_$AnalyticsSummaryUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
  }) {
    return _then(_$AnalyticsSummaryUpdatedImpl(
      null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as AnalyticsSummaryEntity,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $AnalyticsSummaryEntityCopyWith<$Res> get summary {
    return $AnalyticsSummaryEntityCopyWith<$Res>(_value.summary, (value) {
      return _then(_value.copyWith(summary: value));
    });
  }
}

/// @nodoc

class _$AnalyticsSummaryUpdatedImpl implements AnalyticsSummaryUpdated {
  const _$AnalyticsSummaryUpdatedImpl(this.summary);

  @override
  final AnalyticsSummaryEntity summary;

  @override
  String toString() {
    return 'AnalyticsEvent.summaryUpdated(summary: $summary)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnalyticsSummaryUpdatedImpl &&
            (identical(other.summary, summary) || other.summary == summary));
  }

  @override
  int get hashCode => Object.hash(runtimeType, summary);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AnalyticsSummaryUpdatedImplCopyWith<_$AnalyticsSummaryUpdatedImpl>
      get copyWith => __$$AnalyticsSummaryUpdatedImplCopyWithImpl<
          _$AnalyticsSummaryUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(AnalyticsPeriod period) started,
    required TResult Function(AnalyticsPeriod period) periodChanged,
    required TResult Function(int? index) segmentToggled,
    required TResult Function(AnalyticsSummaryEntity summary) summaryUpdated,
  }) {
    return summaryUpdated(summary);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsPeriod period)? started,
    TResult? Function(AnalyticsPeriod period)? periodChanged,
    TResult? Function(int? index)? segmentToggled,
    TResult? Function(AnalyticsSummaryEntity summary)? summaryUpdated,
  }) {
    return summaryUpdated?.call(summary);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(AnalyticsPeriod period)? started,
    TResult Function(AnalyticsPeriod period)? periodChanged,
    TResult Function(int? index)? segmentToggled,
    TResult Function(AnalyticsSummaryEntity summary)? summaryUpdated,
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
    required TResult Function(AnalyticsStarted value) started,
    required TResult Function(AnalyticsPeriodChanged value) periodChanged,
    required TResult Function(AnalyticsSegmentToggled value) segmentToggled,
    required TResult Function(AnalyticsSummaryUpdated value) summaryUpdated,
  }) {
    return summaryUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(AnalyticsStarted value)? started,
    TResult? Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult? Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult? Function(AnalyticsSummaryUpdated value)? summaryUpdated,
  }) {
    return summaryUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(AnalyticsStarted value)? started,
    TResult Function(AnalyticsPeriodChanged value)? periodChanged,
    TResult Function(AnalyticsSegmentToggled value)? segmentToggled,
    TResult Function(AnalyticsSummaryUpdated value)? summaryUpdated,
    required TResult orElse(),
  }) {
    if (summaryUpdated != null) {
      return summaryUpdated(this);
    }
    return orElse();
  }
}

abstract class AnalyticsSummaryUpdated implements AnalyticsEvent {
  const factory AnalyticsSummaryUpdated(final AnalyticsSummaryEntity summary) =
      _$AnalyticsSummaryUpdatedImpl;

  AnalyticsSummaryEntity get summary;
  @JsonKey(ignore: true)
  _$$AnalyticsSummaryUpdatedImplCopyWith<_$AnalyticsSummaryUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}
