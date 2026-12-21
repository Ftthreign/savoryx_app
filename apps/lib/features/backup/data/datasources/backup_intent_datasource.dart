import 'dart:async';

import 'package:flutter/services.dart';
import 'package:savoryx/features/backup/domain/repositories/backup_repository.dart';

/// Platform [BackupIntentGateway] bridging Android's `com.savoryx/backup_intent`
/// MethodChannel for `.svrxbk` deep file association (`ACTION_VIEW`).
class BackupIntentDataSource implements BackupIntentGateway {
  BackupIntentDataSource({
    MethodChannel channel = const MethodChannel(channelName),
  }) : _channel = channel {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  static const String channelName = 'com.savoryx/backup_intent';

  final MethodChannel _channel;
  final StreamController<String> _incomingPathsController =
      StreamController<String>.broadcast();

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onBackupFileOpened') {
      final path = call.arguments;
      if (path is String && path.trim().isNotEmpty) {
        if (!_incomingPathsController.isClosed) {
          _incomingPathsController.add(path.trim());
        }
      }
    }
  }

  @override
  Future<String?> consumeInitialBackupFilePath() async {
    try {
      final path =
          await _channel.invokeMethod<String>('consumeInitialBackupFilePath');
      if (path == null || path.trim().isEmpty) {
        return null;
      }
      return path.trim();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<String> watchIncomingBackupFilePaths() =>
      _incomingPathsController.stream;

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _incomingPathsController.close();
  }
}
