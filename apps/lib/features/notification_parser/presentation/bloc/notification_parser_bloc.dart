import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/domain/entities/bank_notification_event.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/notification_listener_gateway.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_event.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_state.dart';

/// Orchestrates offline bank/QRIS notification parsing, local draft inbox watching,
/// permission checks, and one-tap Quick Approve actions.
@injectable
class NotificationParserBloc
    extends Bloc<NotificationParserEvent, NotificationParserState> {
  NotificationParserBloc({
    required WatchPendingDraftsUseCase watchPendingDraftsUseCase,
    required SaveParsedDraftUseCase saveParsedDraftUseCase,
    required ApproveDraftTransactionUseCase approveDraftTransactionUseCase,
    required DismissDraftTransactionUseCase dismissDraftTransactionUseCase,
    required NotificationListenerGateway channelBridge,
  })  : _watchPendingDraftsUseCase = watchPendingDraftsUseCase,
        _saveParsedDraftUseCase = saveParsedDraftUseCase,
        _approveDraftTransactionUseCase = approveDraftTransactionUseCase,
        _dismissDraftTransactionUseCase = dismissDraftTransactionUseCase,
        _channelBridge = channelBridge,
        super(const NotificationParserState.initial()) {
    on<NotificationParserStarted>(_onStarted);
    on<NotificationParserNotificationReceived>(_onNotificationReceived);
    on<NotificationParserDraftsUpdated>(_onDraftsUpdated);
    on<NotificationParserQuickApproveRequested>(_onQuickApproveRequested);
    on<NotificationParserDismissRequested>(_onDismissRequested);
    on<NotificationParserRefreshPermissionRequested>(
      _onRefreshPermissionRequested,
    );
    on<NotificationParserOpenPermissionSettingsRequested>(
      _onOpenPermissionSettingsRequested,
    );
  }

  final WatchPendingDraftsUseCase _watchPendingDraftsUseCase;
  final SaveParsedDraftUseCase _saveParsedDraftUseCase;
  final ApproveDraftTransactionUseCase _approveDraftTransactionUseCase;
  final DismissDraftTransactionUseCase _dismissDraftTransactionUseCase;
  final NotificationListenerGateway _channelBridge;

  StreamSubscription<List<DraftTransactionEntity>>? _draftsSub;
  StreamSubscription<BankNotificationEvent>? _nativeNotifSub;

  List<DraftTransactionEntity> _latestDrafts = const <DraftTransactionEntity>[];
  bool _hasPermission = false;
  bool _listenNativeStreamRequested = false;

  Future<void> _onStarted(
    NotificationParserStarted event,
    Emitter<NotificationParserState> emit,
  ) async {
    emit(NotificationParserState.loading(drafts: _latestDrafts));
    _listenNativeStreamRequested = event.listenNativeStream;

    await _draftsSub?.cancel();
    _draftsSub = _watchPendingDraftsUseCase().listen(
      (drafts) => add(NotificationParserEvent.draftsUpdated(drafts)),
      onError: (Object error) => addError(error),
    );

    _hasPermission = await _channelBridge.isNotificationPermissionGranted();
    await _syncNativeStreamSubscription();

    emit(
      NotificationParserState.loaded(
        drafts: _latestDrafts,
        hasNotificationPermission: _hasPermission,
      ),
    );
  }

  Future<void> _syncNativeStreamSubscription() async {
    if (_listenNativeStreamRequested && _hasPermission) {
      if (_nativeNotifSub != null) {
        return;
      }
      _nativeNotifSub = _channelBridge.watchNotifications().listen(
        (rawEvent) =>
            add(NotificationParserEvent.notificationReceived(rawEvent)),
        onError: (Object error) => addError(error),
      );
    } else {
      await _nativeNotifSub?.cancel();
      _nativeNotifSub = null;
    }
  }

  Future<void> _onNotificationReceived(
    NotificationParserNotificationReceived event,
    Emitter<NotificationParserState> emit,
  ) async {
    final parsed = BankRegexParser.parse(
      packageName: event.event.packageName,
      title: event.event.title,
      text: event.event.text,
      occurredAt: event.event.occurredAt,
    );
    if (parsed == null) {
      return;
    }

    try {
      await _saveParsedDraftUseCase(parsed);
    } on ValidationException catch (e) {
      emit(_buildFailure(e.message));
    } on DatabaseException catch (e) {
      emit(_buildFailure(e.message));
    }
  }

  void _onDraftsUpdated(
    NotificationParserDraftsUpdated event,
    Emitter<NotificationParserState> emit,
  ) {
    _latestDrafts = List<DraftTransactionEntity>.unmodifiable(
      event.drafts.where((d) => d.isPending),
    );
    emit(
      NotificationParserState.loaded(
        drafts: _latestDrafts,
        hasNotificationPermission: _hasPermission,
      ),
    );
  }

  Future<void> _onQuickApproveRequested(
    NotificationParserQuickApproveRequested event,
    Emitter<NotificationParserState> emit,
  ) async {
    emit(
      NotificationParserState.loaded(
        drafts: _latestDrafts,
        hasNotificationPermission: _hasPermission,
        isSubmitting: true,
      ),
    );

    try {
      final createdTxId = await _approveDraftTransactionUseCase(
        draftId: event.draftId,
        accountId: event.accountId,
        categoryId: event.categoryId,
      );
      _latestDrafts = List<DraftTransactionEntity>.unmodifiable(
        _latestDrafts.where((d) => d.id != event.draftId),
      );
      emit(
        NotificationParserState.loaded(
          drafts: _latestDrafts,
          hasNotificationPermission: _hasPermission,
          lastApprovedTxId: createdTxId,
          statusMessage: 'Transaksi QRIS berhasil disimpan.',
        ),
      );
    } on ValidationException catch (e) {
      emit(_buildFailure(e.message));
    } on DatabaseException catch (e) {
      emit(_buildFailure(e.message));
    } catch (e) {
      emit(_buildFailure('Gagal menyimpan draf transaksi: $e'));
    }
  }

  Future<void> _onDismissRequested(
    NotificationParserDismissRequested event,
    Emitter<NotificationParserState> emit,
  ) async {
    try {
      await _dismissDraftTransactionUseCase(event.draftId);
      _latestDrafts = List<DraftTransactionEntity>.unmodifiable(
        _latestDrafts.where((d) => d.id != event.draftId),
      );
      emit(
        NotificationParserState.loaded(
          drafts: _latestDrafts,
          hasNotificationPermission: _hasPermission,
          statusMessage: 'Draf notifikasi diabaikan.',
        ),
      );
    } on DatabaseException catch (e) {
      emit(_buildFailure(e.message));
    } catch (e) {
      emit(_buildFailure('Gagal mengabaikan draf: $e'));
    }
  }

  Future<void> _onRefreshPermissionRequested(
    NotificationParserRefreshPermissionRequested event,
    Emitter<NotificationParserState> emit,
  ) async {
    _hasPermission = await _channelBridge.isNotificationPermissionGranted();
    await _syncNativeStreamSubscription();
    emit(
      NotificationParserState.loaded(
        drafts: _latestDrafts,
        hasNotificationPermission: _hasPermission,
      ),
    );
  }

  Future<void> _onOpenPermissionSettingsRequested(
    NotificationParserOpenPermissionSettingsRequested event,
    Emitter<NotificationParserState> emit,
  ) async {
    await _channelBridge.openNotificationSettings();
  }

  NotificationParserState _buildFailure(String message) {
    return NotificationParserState.failure(
      message: message,
      drafts: _latestDrafts,
      hasNotificationPermission: _hasPermission,
    );
  }

  @override
  Future<void> close() async {
    await _draftsSub?.cancel();
    await _nativeNotifSub?.cancel();
    return super.close();
  }
}
