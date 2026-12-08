import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:savoryx/core/utils/bank_regex_parser.dart';
import 'package:savoryx/features/notification_parser/domain/entities/bank_notification_event.dart';
import 'package:savoryx/features/notification_parser/domain/entities/draft_transaction_entity.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/draft_transaction_repository.dart';
import 'package:savoryx/features/notification_parser/domain/repositories/notification_listener_gateway.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/approve_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/dismiss_draft_transaction_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/save_parsed_draft_usecase.dart';
import 'package:savoryx/features/notification_parser/domain/usecases/watch_pending_drafts_usecase.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_bloc.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_event.dart';
import 'package:savoryx/features/notification_parser/presentation/bloc/notification_parser_state.dart';

class _FakeDraftRepository implements DraftTransactionRepository {
  final StreamController<List<DraftTransactionEntity>> _controller =
      StreamController<List<DraftTransactionEntity>>.broadcast();
  final List<DraftTransactionEntity> _store = <DraftTransactionEntity>[];

  int saveCalls = 0;
  int approveCalls = 0;
  int dismissCalls = 0;
  bool throwOnApprove = false;

  void seed(List<DraftTransactionEntity> items) {
    _store
      ..clear()
      ..addAll(items);
    _controller.add(List<DraftTransactionEntity>.unmodifiable(_store));
  }

  @override
  Stream<List<DraftTransactionEntity>> watchPendingDrafts() =>
      _controller.stream;

  @override
  Future<DraftTransactionEntity?> saveParsedDraft(
    ParsedBankNotification parsed,
  ) async {
    saveCalls++;
    final now = DateTime.utc(2026, 12, 8, 12, 0, 0);
    final created = DraftTransactionEntity(
      id: 'draft-$saveCalls',
      amountMinorUnits: parsed.amountMinorUnits,
      merchant: parsed.merchantName,
      sourceBank: parsed.sourceBankLabel,
      sourcePackage: parsed.sourcePackage,
      transactionType: parsed.transactionType,
      rawText: parsed.rawText,
      suggestedCategoryId: 'cat-coffee',
      status: DraftStatus.pending,
      occurredAt: parsed.occurredAt,
      createdAt: now,
      updatedAt: now,
    );
    _store.insert(0, created);
    _controller.add(List<DraftTransactionEntity>.unmodifiable(_store));
    return created;
  }

  @override
  Future<String> approveDraft({
    required String draftId,
    required String accountId,
    String? categoryId,
  }) async {
    approveCalls++;
    if (throwOnApprove) {
      throw const DatabaseException('DB locked');
    }
    _store.removeWhere((d) => d.id == draftId);
    _controller.add(List<DraftTransactionEntity>.unmodifiable(_store));
    return 'tx-created-$approveCalls';
  }

  @override
  Future<void> dismissDraft(String draftId) async {
    dismissCalls++;
    _store.removeWhere((d) => d.id == draftId);
    _controller.add(List<DraftTransactionEntity>.unmodifiable(_store));
  }

  Future<void> dispose() => _controller.close();
}

class _FakeChannelBridge implements NotificationListenerGateway {
  final StreamController<BankNotificationEvent> _eventsController =
      StreamController<BankNotificationEvent>.broadcast();

  bool permissionGranted = true;
  int openSettingsCalls = 0;

  void emitEvent(BankNotificationEvent event) {
    _eventsController.add(event);
  }

  @override
  Future<bool> isNotificationPermissionGranted() async => permissionGranted;

  @override
  Future<bool> openNotificationSettings() async {
    openSettingsCalls++;
    return true;
  }

  @override
  Stream<BankNotificationEvent> watchNotifications() =>
      _eventsController.stream;

  Future<void> dispose() => _eventsController.close();
}

void main() {
  group('NotificationParserBloc Tests (Task #99)', () {
    late _FakeDraftRepository repo;
    late _FakeChannelBridge bridge;

    setUp(() {
      repo = _FakeDraftRepository();
      bridge = _FakeChannelBridge();
    });

    tearDown(() async {
      await repo.dispose();
      await bridge.dispose();
    });

    NotificationParserBloc buildBloc() {
      return NotificationParserBloc(
        watchPendingDraftsUseCase: WatchPendingDraftsUseCase(repo),
        saveParsedDraftUseCase: SaveParsedDraftUseCase(repo),
        approveDraftTransactionUseCase: ApproveDraftTransactionUseCase(repo),
        dismissDraftTransactionUseCase: DismissDraftTransactionUseCase(repo),
        channelBridge: bridge,
      );
    }

    blocTest<NotificationParserBloc, NotificationParserState>(
      'emits loaded state with permission and parses incoming QRIS notification into drafts',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NotificationParserEvent.started(listenNativeStream: true));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bridge.emitEvent(
          BankNotificationEvent(
            packageName: 'com.bca',
            title: 'BCA mobile',
            text: 'Pembayaran QRIS sebesar Rp 25.000 di Kopi Kenangan',
            postTimeMs: DateTime.utc(2026, 12, 8, 12, 30).millisecondsSinceEpoch,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (bloc) {
        expect(repo.saveCalls, equals(1));
        final loaded = bloc.state as NotificationParserLoaded;
        expect(loaded.hasNotificationPermission, isTrue);
        expect(loaded.drafts, hasLength(1));
        expect(loaded.drafts.first.merchant, equals('Kopi Kenangan'));
        expect(loaded.drafts.first.amountMinorUnits, equals(25000));
      },
    );

    blocTest<NotificationParserBloc, NotificationParserState>(
      'ignores OTP or promo push notifications without creating drafts',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NotificationParserEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(
          NotificationParserEvent.notificationReceived(
            BankNotificationEvent(
              packageName: 'com.bca',
              title: 'Kode OTP Rahasia',
              text: 'Jangan berikan kode OTP 123456 untuk transaksi Rp 50.000',
              postTimeMs:
                  DateTime.utc(2026, 12, 8, 12, 35).millisecondsSinceEpoch,
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (bloc) {
        expect(repo.saveCalls, equals(0));
        final loaded = bloc.state as NotificationParserLoaded;
        expect(loaded.drafts, isEmpty);
      },
    );

    blocTest<NotificationParserBloc, NotificationParserState>(
      'approves pending draft atomically and clears it from state',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NotificationParserEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        final now = DateTime.utc(2026, 12, 8, 13, 0);
        repo.seed(<DraftTransactionEntity>[
          DraftTransactionEntity(
            id: 'draft-abc',
            amountMinorUnits: 42000,
            merchant: 'Fore Coffee',
            sourceBank: 'Mandiri Livin',
            sourcePackage: 'id.bmri.livin',
            transactionType: ParsedBankTxType.expense,
            rawText: 'Berhasil bayar QRIS Rp 42.000 di Fore Coffee',
            suggestedCategoryId: 'cat-coffee',
            status: DraftStatus.pending,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(
          const NotificationParserEvent.quickApproveRequested(
            draftId: 'draft-abc',
            accountId: 'acc-mandiri',
            categoryId: 'cat-coffee',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (bloc) {
        expect(repo.approveCalls, equals(1));
        final loaded = bloc.state as NotificationParserLoaded;
        expect(loaded.drafts, isEmpty);
      },
    );

    blocTest<NotificationParserBloc, NotificationParserState>(
      'emits failure preserving drafts if approve fails and dismisses cleanly',
      build: buildBloc,
      act: (bloc) async {
        repo.throwOnApprove = true;
        bloc.add(const NotificationParserEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        final now = DateTime.utc(2026, 12, 8, 13, 10);
        repo.seed(<DraftTransactionEntity>[
          DraftTransactionEntity(
            id: 'draft-xyz',
            amountMinorUnits: 18000,
            merchant: 'Alfamart',
            sourceBank: 'GoPay',
            sourcePackage: 'com.gojek.app',
            transactionType: ParsedBankTxType.expense,
            rawText: 'Bayar Rp18.000 di Alfamart',
            status: DraftStatus.pending,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(
          const NotificationParserEvent.quickApproveRequested(
            draftId: 'draft-xyz',
            accountId: 'acc-gopay',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (bloc) {
        expect(bloc.state, isA<NotificationParserFailure>());
        final failure = bloc.state as NotificationParserFailure;
        expect(failure.drafts, hasLength(1));
        expect(failure.message, contains('DB locked'));
      },
    );

    blocTest<NotificationParserBloc, NotificationParserState>(
      'dismisses pending draft and delegates permission settings navigation',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const NotificationParserEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        final now = DateTime.utc(2026, 12, 8, 13, 20);
        repo.seed(<DraftTransactionEntity>[
          DraftTransactionEntity(
            id: 'draft-dismiss-1',
            amountMinorUnits: 50000,
            merchant: 'Tokopedia',
            sourceBank: 'OVO',
            sourcePackage: 'ovo.id',
            transactionType: ParsedBankTxType.expense,
            rawText: 'Pembayaran Rp50.000 di Tokopedia',
            status: DraftStatus.pending,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        bloc.add(const NotificationParserEvent.dismissRequested('draft-dismiss-1'));
        bloc.add(const NotificationParserEvent.openPermissionSettingsRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (bloc) {
        expect(repo.dismissCalls, equals(1));
        expect(bridge.openSettingsCalls, equals(1));
        final loaded = bloc.state as NotificationParserLoaded;
        expect(loaded.drafts, isEmpty);
      },
    );
  });
}
