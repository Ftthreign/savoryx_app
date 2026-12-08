// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_notification_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BankNotificationEvent {
  String get packageName => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get text => throw _privateConstructorUsedError;
  int get postTimeMs => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $BankNotificationEventCopyWith<BankNotificationEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BankNotificationEventCopyWith<$Res> {
  factory $BankNotificationEventCopyWith(BankNotificationEvent value,
          $Res Function(BankNotificationEvent) then) =
      _$BankNotificationEventCopyWithImpl<$Res, BankNotificationEvent>;
  @useResult
  $Res call({String packageName, String title, String text, int postTimeMs});
}

/// @nodoc
class _$BankNotificationEventCopyWithImpl<$Res,
        $Val extends BankNotificationEvent>
    implements $BankNotificationEventCopyWith<$Res> {
  _$BankNotificationEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? packageName = null,
    Object? title = null,
    Object? text = null,
    Object? postTimeMs = null,
  }) {
    return _then(_value.copyWith(
      packageName: null == packageName
          ? _value.packageName
          : packageName // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      postTimeMs: null == postTimeMs
          ? _value.postTimeMs
          : postTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BankNotificationEventImplCopyWith<$Res>
    implements $BankNotificationEventCopyWith<$Res> {
  factory _$$BankNotificationEventImplCopyWith(
          _$BankNotificationEventImpl value,
          $Res Function(_$BankNotificationEventImpl) then) =
      __$$BankNotificationEventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String packageName, String title, String text, int postTimeMs});
}

/// @nodoc
class __$$BankNotificationEventImplCopyWithImpl<$Res>
    extends _$BankNotificationEventCopyWithImpl<$Res,
        _$BankNotificationEventImpl>
    implements _$$BankNotificationEventImplCopyWith<$Res> {
  __$$BankNotificationEventImplCopyWithImpl(_$BankNotificationEventImpl _value,
      $Res Function(_$BankNotificationEventImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? packageName = null,
    Object? title = null,
    Object? text = null,
    Object? postTimeMs = null,
  }) {
    return _then(_$BankNotificationEventImpl(
      packageName: null == packageName
          ? _value.packageName
          : packageName // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
      postTimeMs: null == postTimeMs
          ? _value.postTimeMs
          : postTimeMs // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$BankNotificationEventImpl extends _BankNotificationEvent {
  const _$BankNotificationEventImpl(
      {required this.packageName,
      required this.title,
      required this.text,
      required this.postTimeMs})
      : super._();

  @override
  final String packageName;
  @override
  final String title;
  @override
  final String text;
  @override
  final int postTimeMs;

  @override
  String toString() {
    return 'BankNotificationEvent(packageName: $packageName, title: $title, text: $text, postTimeMs: $postTimeMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BankNotificationEventImpl &&
            (identical(other.packageName, packageName) ||
                other.packageName == packageName) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.text, text) || other.text == text) &&
            (identical(other.postTimeMs, postTimeMs) ||
                other.postTimeMs == postTimeMs));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, packageName, title, text, postTimeMs);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$BankNotificationEventImplCopyWith<_$BankNotificationEventImpl>
      get copyWith => __$$BankNotificationEventImplCopyWithImpl<
          _$BankNotificationEventImpl>(this, _$identity);
}

abstract class _BankNotificationEvent extends BankNotificationEvent {
  const factory _BankNotificationEvent(
      {required final String packageName,
      required final String title,
      required final String text,
      required final int postTimeMs}) = _$BankNotificationEventImpl;
  const _BankNotificationEvent._() : super._();

  @override
  String get packageName;
  @override
  String get title;
  @override
  String get text;
  @override
  int get postTimeMs;
  @override
  @JsonKey(ignore: true)
  _$$BankNotificationEventImplCopyWith<_$BankNotificationEventImpl>
      get copyWith => throw _privateConstructorUsedError;
}
