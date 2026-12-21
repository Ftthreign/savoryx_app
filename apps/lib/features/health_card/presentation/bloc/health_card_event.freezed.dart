// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_card_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$HealthCardEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceDateUtc) started,
    required TResult Function(ExecutiveHealthEntity report) summaryUpdated,
    required TResult Function() privacyToggled,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceDateUtc)? started,
    TResult? Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult? Function()? privacyToggled,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceDateUtc)? started,
    TResult Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult Function()? privacyToggled,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardStarted value) started,
    required TResult Function(HealthCardSummaryUpdated value) summaryUpdated,
    required TResult Function(HealthCardPrivacyToggled value) privacyToggled,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardStarted value)? started,
    TResult? Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult? Function(HealthCardPrivacyToggled value)? privacyToggled,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardStarted value)? started,
    TResult Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult Function(HealthCardPrivacyToggled value)? privacyToggled,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HealthCardEventCopyWith<$Res> {
  factory $HealthCardEventCopyWith(
          HealthCardEvent value, $Res Function(HealthCardEvent) then) =
      _$HealthCardEventCopyWithImpl<$Res, HealthCardEvent>;
}

/// @nodoc
class _$HealthCardEventCopyWithImpl<$Res, $Val extends HealthCardEvent>
    implements $HealthCardEventCopyWith<$Res> {
  _$HealthCardEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$HealthCardStartedImplCopyWith<$Res> {
  factory _$$HealthCardStartedImplCopyWith(_$HealthCardStartedImpl value,
          $Res Function(_$HealthCardStartedImpl) then) =
      __$$HealthCardStartedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DateTime? referenceDateUtc});
}

/// @nodoc
class __$$HealthCardStartedImplCopyWithImpl<$Res>
    extends _$HealthCardEventCopyWithImpl<$Res, _$HealthCardStartedImpl>
    implements _$$HealthCardStartedImplCopyWith<$Res> {
  __$$HealthCardStartedImplCopyWithImpl(_$HealthCardStartedImpl _value,
      $Res Function(_$HealthCardStartedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? referenceDateUtc = freezed,
  }) {
    return _then(_$HealthCardStartedImpl(
      referenceDateUtc: freezed == referenceDateUtc
          ? _value.referenceDateUtc
          : referenceDateUtc // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$HealthCardStartedImpl implements HealthCardStarted {
  const _$HealthCardStartedImpl({this.referenceDateUtc});

  @override
  final DateTime? referenceDateUtc;

  @override
  String toString() {
    return 'HealthCardEvent.started(referenceDateUtc: $referenceDateUtc)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthCardStartedImpl &&
            (identical(other.referenceDateUtc, referenceDateUtc) ||
                other.referenceDateUtc == referenceDateUtc));
  }

  @override
  int get hashCode => Object.hash(runtimeType, referenceDateUtc);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthCardStartedImplCopyWith<_$HealthCardStartedImpl> get copyWith =>
      __$$HealthCardStartedImplCopyWithImpl<_$HealthCardStartedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceDateUtc) started,
    required TResult Function(ExecutiveHealthEntity report) summaryUpdated,
    required TResult Function() privacyToggled,
  }) {
    return started(referenceDateUtc);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceDateUtc)? started,
    TResult? Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult? Function()? privacyToggled,
  }) {
    return started?.call(referenceDateUtc);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceDateUtc)? started,
    TResult Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult Function()? privacyToggled,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(referenceDateUtc);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardStarted value) started,
    required TResult Function(HealthCardSummaryUpdated value) summaryUpdated,
    required TResult Function(HealthCardPrivacyToggled value) privacyToggled,
  }) {
    return started(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardStarted value)? started,
    TResult? Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult? Function(HealthCardPrivacyToggled value)? privacyToggled,
  }) {
    return started?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardStarted value)? started,
    TResult Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult Function(HealthCardPrivacyToggled value)? privacyToggled,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(this);
    }
    return orElse();
  }
}

abstract class HealthCardStarted implements HealthCardEvent {
  const factory HealthCardStarted({final DateTime? referenceDateUtc}) =
      _$HealthCardStartedImpl;

  DateTime? get referenceDateUtc;
  @JsonKey(ignore: true)
  _$$HealthCardStartedImplCopyWith<_$HealthCardStartedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$HealthCardSummaryUpdatedImplCopyWith<$Res> {
  factory _$$HealthCardSummaryUpdatedImplCopyWith(
          _$HealthCardSummaryUpdatedImpl value,
          $Res Function(_$HealthCardSummaryUpdatedImpl) then) =
      __$$HealthCardSummaryUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({ExecutiveHealthEntity report});

  $ExecutiveHealthEntityCopyWith<$Res> get report;
}

/// @nodoc
class __$$HealthCardSummaryUpdatedImplCopyWithImpl<$Res>
    extends _$HealthCardEventCopyWithImpl<$Res, _$HealthCardSummaryUpdatedImpl>
    implements _$$HealthCardSummaryUpdatedImplCopyWith<$Res> {
  __$$HealthCardSummaryUpdatedImplCopyWithImpl(
      _$HealthCardSummaryUpdatedImpl _value,
      $Res Function(_$HealthCardSummaryUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? report = null,
  }) {
    return _then(_$HealthCardSummaryUpdatedImpl(
      null == report
          ? _value.report
          : report // ignore: cast_nullable_to_non_nullable
              as ExecutiveHealthEntity,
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

class _$HealthCardSummaryUpdatedImpl implements HealthCardSummaryUpdated {
  const _$HealthCardSummaryUpdatedImpl(this.report);

  @override
  final ExecutiveHealthEntity report;

  @override
  String toString() {
    return 'HealthCardEvent.summaryUpdated(report: $report)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthCardSummaryUpdatedImpl &&
            (identical(other.report, report) || other.report == report));
  }

  @override
  int get hashCode => Object.hash(runtimeType, report);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthCardSummaryUpdatedImplCopyWith<_$HealthCardSummaryUpdatedImpl>
      get copyWith => __$$HealthCardSummaryUpdatedImplCopyWithImpl<
          _$HealthCardSummaryUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceDateUtc) started,
    required TResult Function(ExecutiveHealthEntity report) summaryUpdated,
    required TResult Function() privacyToggled,
  }) {
    return summaryUpdated(report);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceDateUtc)? started,
    TResult? Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult? Function()? privacyToggled,
  }) {
    return summaryUpdated?.call(report);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceDateUtc)? started,
    TResult Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult Function()? privacyToggled,
    required TResult orElse(),
  }) {
    if (summaryUpdated != null) {
      return summaryUpdated(report);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardStarted value) started,
    required TResult Function(HealthCardSummaryUpdated value) summaryUpdated,
    required TResult Function(HealthCardPrivacyToggled value) privacyToggled,
  }) {
    return summaryUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardStarted value)? started,
    TResult? Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult? Function(HealthCardPrivacyToggled value)? privacyToggled,
  }) {
    return summaryUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardStarted value)? started,
    TResult Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult Function(HealthCardPrivacyToggled value)? privacyToggled,
    required TResult orElse(),
  }) {
    if (summaryUpdated != null) {
      return summaryUpdated(this);
    }
    return orElse();
  }
}

abstract class HealthCardSummaryUpdated implements HealthCardEvent {
  const factory HealthCardSummaryUpdated(final ExecutiveHealthEntity report) =
      _$HealthCardSummaryUpdatedImpl;

  ExecutiveHealthEntity get report;
  @JsonKey(ignore: true)
  _$$HealthCardSummaryUpdatedImplCopyWith<_$HealthCardSummaryUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$HealthCardPrivacyToggledImplCopyWith<$Res> {
  factory _$$HealthCardPrivacyToggledImplCopyWith(
          _$HealthCardPrivacyToggledImpl value,
          $Res Function(_$HealthCardPrivacyToggledImpl) then) =
      __$$HealthCardPrivacyToggledImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$HealthCardPrivacyToggledImplCopyWithImpl<$Res>
    extends _$HealthCardEventCopyWithImpl<$Res, _$HealthCardPrivacyToggledImpl>
    implements _$$HealthCardPrivacyToggledImplCopyWith<$Res> {
  __$$HealthCardPrivacyToggledImplCopyWithImpl(
      _$HealthCardPrivacyToggledImpl _value,
      $Res Function(_$HealthCardPrivacyToggledImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$HealthCardPrivacyToggledImpl implements HealthCardPrivacyToggled {
  const _$HealthCardPrivacyToggledImpl();

  @override
  String toString() {
    return 'HealthCardEvent.privacyToggled()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthCardPrivacyToggledImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(DateTime? referenceDateUtc) started,
    required TResult Function(ExecutiveHealthEntity report) summaryUpdated,
    required TResult Function() privacyToggled,
  }) {
    return privacyToggled();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(DateTime? referenceDateUtc)? started,
    TResult? Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult? Function()? privacyToggled,
  }) {
    return privacyToggled?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(DateTime? referenceDateUtc)? started,
    TResult Function(ExecutiveHealthEntity report)? summaryUpdated,
    TResult Function()? privacyToggled,
    required TResult orElse(),
  }) {
    if (privacyToggled != null) {
      return privacyToggled();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(HealthCardStarted value) started,
    required TResult Function(HealthCardSummaryUpdated value) summaryUpdated,
    required TResult Function(HealthCardPrivacyToggled value) privacyToggled,
  }) {
    return privacyToggled(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(HealthCardStarted value)? started,
    TResult? Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult? Function(HealthCardPrivacyToggled value)? privacyToggled,
  }) {
    return privacyToggled?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(HealthCardStarted value)? started,
    TResult Function(HealthCardSummaryUpdated value)? summaryUpdated,
    TResult Function(HealthCardPrivacyToggled value)? privacyToggled,
    required TResult orElse(),
  }) {
    if (privacyToggled != null) {
      return privacyToggled(this);
    }
    return orElse();
  }
}

abstract class HealthCardPrivacyToggled implements HealthCardEvent {
  const factory HealthCardPrivacyToggled() = _$HealthCardPrivacyToggledImpl;
}
