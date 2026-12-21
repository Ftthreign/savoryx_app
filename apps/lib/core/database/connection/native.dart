import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:savoryx/core/security/sqlcipher_key_manager.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/open.dart';

QueryExecutor connect({
  String dbName = 'savoryx.sqlite',
  DeviceCredentialsStorage? credentialsStorage,
  SqlCipherKeyManager? keyManager,
}) {
  return LazyDatabase(() async {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, dbName));
    final String keyHex = keyManager != null
        ? await keyManager.getOrCreateKeyHex()
        : credentialsStorage != null
            ? await credentialsStorage.getOrCreateDatabaseKeyHex()
            : await SqlCipherKeyManager().getOrCreateKeyHex();

    final List<String> pragmaStatements =
        SqlCipherKeyManager.buildPragmaStatements(keyHex);

    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        for (final String statement in pragmaStatements) {
          rawDb.execute(statement);
        }
      },
    );
  });
}
