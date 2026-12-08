// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_parser_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$NotificationParserEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationParserEventCopyWith<$Res> {
  factory $NotificationParserEventCopyWith(NotificationParserEvent value,
          $Res Function(NotificationParserEvent) then) =
      _$NotificationParserEventCopyWithImpl<$Res, NotificationParserEvent>;
}

/// @nodoc
class _$NotificationParserEventCopyWithImpl<$Res,
        $Val extends NotificationParserEvent>
    implements $NotificationParserEventCopyWith<$Res> {
  _$NotificationParserEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$NotificationParserStartedImplCopyWith<$Res> {
  factory _$$NotificationParserStartedImplCopyWith(
          _$NotificationParserStartedImpl value,
          $Res Function(_$NotificationParserStartedImpl) then) =
      __$$NotificationParserStartedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({bool listenNativeStream});
}

/// @nodoc
class __$$NotificationParserStartedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserStartedImpl>
    implements _$$NotificationParserStartedImplCopyWith<$Res> {
  __$$NotificationParserStartedImplCopyWithImpl(
      _$NotificationParserStartedImpl _value,
      $Res Function(_$NotificationParserStartedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? listenNativeStream = null,
  }) {
    return _then(_$NotificationParserStartedImpl(
      listenNativeStream: null == listenNativeStream
          ? _value.listenNativeStream
          : listenNativeStream // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$NotificationParserStartedImpl implements NotificationParserStarted {
  const _$NotificationParserStartedImpl({this.listenNativeStream = false});

  @override
  @JsonKey()
  final bool listenNativeStream;

  @override
  String toString() {
    return 'NotificationParserEvent.started(listenNativeStream: $listenNativeStream)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserStartedImpl &&
            (identical(other.listenNativeStream, listenNativeStream) ||
                other.listenNativeStream == listenNativeStream));
  }

  @override
  int get hashCode => Object.hash(runtimeType, listenNativeStream);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationParserStartedImplCopyWith<_$NotificationParserStartedImpl>
      get copyWith => __$$NotificationParserStartedImplCopyWithImpl<
          _$NotificationParserStartedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return started(listenNativeStream);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return started?.call(listenNativeStream);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(listenNativeStream);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return started(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return started?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (started != null) {
      return started(this);
    }
    return orElse();
  }
}

abstract class NotificationParserStarted implements NotificationParserEvent {
  const factory NotificationParserStarted({final bool listenNativeStream}) =
      _$NotificationParserStartedImpl;

  bool get listenNativeStream;
  @JsonKey(ignore: true)
  _$$NotificationParserStartedImplCopyWith<_$NotificationParserStartedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationParserNotificationReceivedImplCopyWith<$Res> {
  factory _$$NotificationParserNotificationReceivedImplCopyWith(
          _$NotificationParserNotificationReceivedImpl value,
          $Res Function(_$NotificationParserNotificationReceivedImpl) then) =
      __$$NotificationParserNotificationReceivedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({BankNotificationEvent event});

  $BankNotificationEventCopyWith<$Res> get event;
}

/// @nodoc
class __$$NotificationParserNotificationReceivedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserNotificationReceivedImpl>
    implements _$$NotificationParserNotificationReceivedImplCopyWith<$Res> {
  __$$NotificationParserNotificationReceivedImplCopyWithImpl(
      _$NotificationParserNotificationReceivedImpl _value,
      $Res Function(_$NotificationParserNotificationReceivedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? event = null,
  }) {
    return _then(_$NotificationParserNotificationReceivedImpl(
      null == event
          ? _value.event
          : event // ignore: cast_nullable_to_non_nullable
              as BankNotificationEvent,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $BankNotificationEventCopyWith<$Res> get event {
    return $BankNotificationEventCopyWith<$Res>(_value.event, (value) {
      return _then(_value.copyWith(event: value));
    });
  }
}

/// @nodoc

class _$NotificationParserNotificationReceivedImpl
    implements NotificationParserNotificationReceived {
  const _$NotificationParserNotificationReceivedImpl(this.event);

  @override
  final BankNotificationEvent event;

  @override
  String toString() {
    return 'NotificationParserEvent.notificationReceived(event: $event)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserNotificationReceivedImpl &&
            (identical(other.event, event) || other.event == event));
  }

  @override
  int get hashCode => Object.hash(runtimeType, event);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationParserNotificationReceivedImplCopyWith<
          _$NotificationParserNotificationReceivedImpl>
      get copyWith =>
          __$$NotificationParserNotificationReceivedImplCopyWithImpl<
              _$NotificationParserNotificationReceivedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return notificationReceived(event);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return notificationReceived?.call(event);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (notificationReceived != null) {
      return notificationReceived(event);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return notificationReceived(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return notificationReceived?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (notificationReceived != null) {
      return notificationReceived(this);
    }
    return orElse();
  }
}

abstract class NotificationParserNotificationReceived
    implements NotificationParserEvent {
  const factory NotificationParserNotificationReceived(
          final BankNotificationEvent event) =
      _$NotificationParserNotificationReceivedImpl;

  BankNotificationEvent get event;
  @JsonKey(ignore: true)
  _$$NotificationParserNotificationReceivedImplCopyWith<
          _$NotificationParserNotificationReceivedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationParserDraftsUpdatedImplCopyWith<$Res> {
  factory _$$NotificationParserDraftsUpdatedImplCopyWith(
          _$NotificationParserDraftsUpdatedImpl value,
          $Res Function(_$NotificationParserDraftsUpdatedImpl) then) =
      __$$NotificationParserDraftsUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<DraftTransactionEntity> drafts});
}

/// @nodoc
class __$$NotificationParserDraftsUpdatedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserDraftsUpdatedImpl>
    implements _$$NotificationParserDraftsUpdatedImplCopyWith<$Res> {
  __$$NotificationParserDraftsUpdatedImplCopyWithImpl(
      _$NotificationParserDraftsUpdatedImpl _value,
      $Res Function(_$NotificationParserDraftsUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? drafts = null,
  }) {
    return _then(_$NotificationParserDraftsUpdatedImpl(
      null == drafts
          ? _value._drafts
          : drafts // ignore: cast_nullable_to_non_nullable
              as List<DraftTransactionEntity>,
    ));
  }
}

/// @nodoc

class _$NotificationParserDraftsUpdatedImpl
    implements NotificationParserDraftsUpdated {
  const _$NotificationParserDraftsUpdatedImpl(
      final List<DraftTransactionEntity> drafts)
      : _drafts = drafts;

  final List<DraftTransactionEntity> _drafts;
  @override
  List<DraftTransactionEntity> get drafts {
    if (_drafts is EqualUnmodifiableListView) return _drafts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_drafts);
  }

  @override
  String toString() {
    return 'NotificationParserEvent.draftsUpdated(drafts: $drafts)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserDraftsUpdatedImpl &&
            const DeepCollectionEquality().equals(other._drafts, _drafts));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_drafts));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationParserDraftsUpdatedImplCopyWith<
          _$NotificationParserDraftsUpdatedImpl>
      get copyWith => __$$NotificationParserDraftsUpdatedImplCopyWithImpl<
          _$NotificationParserDraftsUpdatedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return draftsUpdated(drafts);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return draftsUpdated?.call(drafts);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (draftsUpdated != null) {
      return draftsUpdated(drafts);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return draftsUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return draftsUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (draftsUpdated != null) {
      return draftsUpdated(this);
    }
    return orElse();
  }
}

abstract class NotificationParserDraftsUpdated
    implements NotificationParserEvent {
  const factory NotificationParserDraftsUpdated(
          final List<DraftTransactionEntity> drafts) =
      _$NotificationParserDraftsUpdatedImpl;

  List<DraftTransactionEntity> get drafts;
  @JsonKey(ignore: true)
  _$$NotificationParserDraftsUpdatedImplCopyWith<
          _$NotificationParserDraftsUpdatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationParserQuickApproveRequestedImplCopyWith<$Res> {
  factory _$$NotificationParserQuickApproveRequestedImplCopyWith(
          _$NotificationParserQuickApproveRequestedImpl value,
          $Res Function(_$NotificationParserQuickApproveRequestedImpl) then) =
      __$$NotificationParserQuickApproveRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String draftId, String accountId, String? categoryId});
}

/// @nodoc
class __$$NotificationParserQuickApproveRequestedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserQuickApproveRequestedImpl>
    implements _$$NotificationParserQuickApproveRequestedImplCopyWith<$Res> {
  __$$NotificationParserQuickApproveRequestedImplCopyWithImpl(
      _$NotificationParserQuickApproveRequestedImpl _value,
      $Res Function(_$NotificationParserQuickApproveRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? draftId = null,
    Object? accountId = null,
    Object? categoryId = freezed,
  }) {
    return _then(_$NotificationParserQuickApproveRequestedImpl(
      draftId: null == draftId
          ? _value.draftId
          : draftId // ignore: cast_nullable_to_non_nullable
              as String,
      accountId: null == accountId
          ? _value.accountId
          : accountId // ignore: cast_nullable_to_non_nullable
              as String,
      categoryId: freezed == categoryId
          ? _value.categoryId
          : categoryId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$NotificationParserQuickApproveRequestedImpl
    implements NotificationParserQuickApproveRequested {
  const _$NotificationParserQuickApproveRequestedImpl(
      {required this.draftId, required this.accountId, this.categoryId});

  @override
  final String draftId;
  @override
  final String accountId;
  @override
  final String? categoryId;

  @override
  String toString() {
    return 'NotificationParserEvent.quickApproveRequested(draftId: $draftId, accountId: $accountId, categoryId: $categoryId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserQuickApproveRequestedImpl &&
            (identical(other.draftId, draftId) || other.draftId == draftId) &&
            (identical(other.accountId, accountId) ||
                other.accountId == accountId) &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, draftId, accountId, categoryId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationParserQuickApproveRequestedImplCopyWith<
          _$NotificationParserQuickApproveRequestedImpl>
      get copyWith =>
          __$$NotificationParserQuickApproveRequestedImplCopyWithImpl<
              _$NotificationParserQuickApproveRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return quickApproveRequested(draftId, accountId, categoryId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return quickApproveRequested?.call(draftId, accountId, categoryId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (quickApproveRequested != null) {
      return quickApproveRequested(draftId, accountId, categoryId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return quickApproveRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return quickApproveRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (quickApproveRequested != null) {
      return quickApproveRequested(this);
    }
    return orElse();
  }
}

abstract class NotificationParserQuickApproveRequested
    implements NotificationParserEvent {
  const factory NotificationParserQuickApproveRequested(
          {required final String draftId,
          required final String accountId,
          final String? categoryId}) =
      _$NotificationParserQuickApproveRequestedImpl;

  String get draftId;
  String get accountId;
  String? get categoryId;
  @JsonKey(ignore: true)
  _$$NotificationParserQuickApproveRequestedImplCopyWith<
          _$NotificationParserQuickApproveRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationParserDismissRequestedImplCopyWith<$Res> {
  factory _$$NotificationParserDismissRequestedImplCopyWith(
          _$NotificationParserDismissRequestedImpl value,
          $Res Function(_$NotificationParserDismissRequestedImpl) then) =
      __$$NotificationParserDismissRequestedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String draftId});
}

/// @nodoc
class __$$NotificationParserDismissRequestedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserDismissRequestedImpl>
    implements _$$NotificationParserDismissRequestedImplCopyWith<$Res> {
  __$$NotificationParserDismissRequestedImplCopyWithImpl(
      _$NotificationParserDismissRequestedImpl _value,
      $Res Function(_$NotificationParserDismissRequestedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? draftId = null,
  }) {
    return _then(_$NotificationParserDismissRequestedImpl(
      null == draftId
          ? _value.draftId
          : draftId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$NotificationParserDismissRequestedImpl
    implements NotificationParserDismissRequested {
  const _$NotificationParserDismissRequestedImpl(this.draftId);

  @override
  final String draftId;

  @override
  String toString() {
    return 'NotificationParserEvent.dismissRequested(draftId: $draftId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserDismissRequestedImpl &&
            (identical(other.draftId, draftId) || other.draftId == draftId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, draftId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationParserDismissRequestedImplCopyWith<
          _$NotificationParserDismissRequestedImpl>
      get copyWith => __$$NotificationParserDismissRequestedImplCopyWithImpl<
          _$NotificationParserDismissRequestedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return dismissRequested(draftId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return dismissRequested?.call(draftId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (dismissRequested != null) {
      return dismissRequested(draftId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return dismissRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return dismissRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (dismissRequested != null) {
      return dismissRequested(this);
    }
    return orElse();
  }
}

abstract class NotificationParserDismissRequested
    implements NotificationParserEvent {
  const factory NotificationParserDismissRequested(final String draftId) =
      _$NotificationParserDismissRequestedImpl;

  String get draftId;
  @JsonKey(ignore: true)
  _$$NotificationParserDismissRequestedImplCopyWith<
          _$NotificationParserDismissRequestedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationParserRefreshPermissionRequestedImplCopyWith<
    $Res> {
  factory _$$NotificationParserRefreshPermissionRequestedImplCopyWith(
          _$NotificationParserRefreshPermissionRequestedImpl value,
          $Res Function(_$NotificationParserRefreshPermissionRequestedImpl)
              then) =
      __$$NotificationParserRefreshPermissionRequestedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$NotificationParserRefreshPermissionRequestedImplCopyWithImpl<$Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserRefreshPermissionRequestedImpl>
    implements
        _$$NotificationParserRefreshPermissionRequestedImplCopyWith<$Res> {
  __$$NotificationParserRefreshPermissionRequestedImplCopyWithImpl(
      _$NotificationParserRefreshPermissionRequestedImpl _value,
      $Res Function(_$NotificationParserRefreshPermissionRequestedImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$NotificationParserRefreshPermissionRequestedImpl
    implements NotificationParserRefreshPermissionRequested {
  const _$NotificationParserRefreshPermissionRequestedImpl();

  @override
  String toString() {
    return 'NotificationParserEvent.refreshPermissionRequested()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserRefreshPermissionRequestedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return refreshPermissionRequested();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return refreshPermissionRequested?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (refreshPermissionRequested != null) {
      return refreshPermissionRequested();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return refreshPermissionRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return refreshPermissionRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (refreshPermissionRequested != null) {
      return refreshPermissionRequested(this);
    }
    return orElse();
  }
}

abstract class NotificationParserRefreshPermissionRequested
    implements NotificationParserEvent {
  const factory NotificationParserRefreshPermissionRequested() =
      _$NotificationParserRefreshPermissionRequestedImpl;
}

/// @nodoc
abstract class _$$NotificationParserOpenPermissionSettingsRequestedImplCopyWith<
    $Res> {
  factory _$$NotificationParserOpenPermissionSettingsRequestedImplCopyWith(
          _$NotificationParserOpenPermissionSettingsRequestedImpl value,
          $Res Function(_$NotificationParserOpenPermissionSettingsRequestedImpl)
              then) =
      __$$NotificationParserOpenPermissionSettingsRequestedImplCopyWithImpl<
          $Res>;
}

/// @nodoc
class __$$NotificationParserOpenPermissionSettingsRequestedImplCopyWithImpl<
        $Res>
    extends _$NotificationParserEventCopyWithImpl<$Res,
        _$NotificationParserOpenPermissionSettingsRequestedImpl>
    implements
        _$$NotificationParserOpenPermissionSettingsRequestedImplCopyWith<$Res> {
  __$$NotificationParserOpenPermissionSettingsRequestedImplCopyWithImpl(
      _$NotificationParserOpenPermissionSettingsRequestedImpl _value,
      $Res Function(_$NotificationParserOpenPermissionSettingsRequestedImpl)
          _then)
      : super(_value, _then);
}

/// @nodoc

class _$NotificationParserOpenPermissionSettingsRequestedImpl
    implements NotificationParserOpenPermissionSettingsRequested {
  const _$NotificationParserOpenPermissionSettingsRequestedImpl();

  @override
  String toString() {
    return 'NotificationParserEvent.openPermissionSettingsRequested()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationParserOpenPermissionSettingsRequestedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(bool listenNativeStream) started,
    required TResult Function(BankNotificationEvent event) notificationReceived,
    required TResult Function(List<DraftTransactionEntity> drafts)
        draftsUpdated,
    required TResult Function(
            String draftId, String accountId, String? categoryId)
        quickApproveRequested,
    required TResult Function(String draftId) dismissRequested,
    required TResult Function() refreshPermissionRequested,
    required TResult Function() openPermissionSettingsRequested,
  }) {
    return openPermissionSettingsRequested();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(bool listenNativeStream)? started,
    TResult? Function(BankNotificationEvent event)? notificationReceived,
    TResult? Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult? Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult? Function(String draftId)? dismissRequested,
    TResult? Function()? refreshPermissionRequested,
    TResult? Function()? openPermissionSettingsRequested,
  }) {
    return openPermissionSettingsRequested?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(bool listenNativeStream)? started,
    TResult Function(BankNotificationEvent event)? notificationReceived,
    TResult Function(List<DraftTransactionEntity> drafts)? draftsUpdated,
    TResult Function(String draftId, String accountId, String? categoryId)?
        quickApproveRequested,
    TResult Function(String draftId)? dismissRequested,
    TResult Function()? refreshPermissionRequested,
    TResult Function()? openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (openPermissionSettingsRequested != null) {
      return openPermissionSettingsRequested();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NotificationParserStarted value) started,
    required TResult Function(NotificationParserNotificationReceived value)
        notificationReceived,
    required TResult Function(NotificationParserDraftsUpdated value)
        draftsUpdated,
    required TResult Function(NotificationParserQuickApproveRequested value)
        quickApproveRequested,
    required TResult Function(NotificationParserDismissRequested value)
        dismissRequested,
    required TResult Function(
            NotificationParserRefreshPermissionRequested value)
        refreshPermissionRequested,
    required TResult Function(
            NotificationParserOpenPermissionSettingsRequested value)
        openPermissionSettingsRequested,
  }) {
    return openPermissionSettingsRequested(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NotificationParserStarted value)? started,
    TResult? Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult? Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult? Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult? Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult? Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult? Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
  }) {
    return openPermissionSettingsRequested?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NotificationParserStarted value)? started,
    TResult Function(NotificationParserNotificationReceived value)?
        notificationReceived,
    TResult Function(NotificationParserDraftsUpdated value)? draftsUpdated,
    TResult Function(NotificationParserQuickApproveRequested value)?
        quickApproveRequested,
    TResult Function(NotificationParserDismissRequested value)?
        dismissRequested,
    TResult Function(NotificationParserRefreshPermissionRequested value)?
        refreshPermissionRequested,
    TResult Function(NotificationParserOpenPermissionSettingsRequested value)?
        openPermissionSettingsRequested,
    required TResult orElse(),
  }) {
    if (openPermissionSettingsRequested != null) {
      return openPermissionSettingsRequested(this);
    }
    return orElse();
  }
}

abstract class NotificationParserOpenPermissionSettingsRequested
    implements NotificationParserEvent {
  const factory NotificationParserOpenPermissionSettingsRequested() =
      _$NotificationParserOpenPermissionSettingsRequestedImpl;
}
