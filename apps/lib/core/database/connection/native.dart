import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:savoryx/core/security/device_credentials_storage.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/open.dart';

QueryExecutor connect({
  String dbName = 'savoryx.sqlite',
  DeviceCredentialsStorage? credentialsStorage,
}) {
  return LazyDatabase(() async {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, dbName));
    final keyHex = await (credentialsStorage ?? DeviceCredentialsStorage())
        .getOrCreateDatabaseKeyHex();

    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        rawDb.execute("PRAGMA key = \"x'$keyHex'\";");
        rawDb.execute('PRAGMA cipher_compatibility = 4;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
      },
    );
  });
}
