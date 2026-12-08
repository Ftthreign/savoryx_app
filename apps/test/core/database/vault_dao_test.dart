import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/error/exceptions.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('VaultDao In-Memory Drift Tests (Task #61)', () {
    late AppDatabase db;
    const uuid = Uuid();
    late String accountId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      accountId = uuid.v7();

      await db.accountDao.insertAccount(
        LocalAccountsCompanion.insert(
          id: accountId,
          name: 'BCA Main',
          type: 'BANK',
          balance: Value(BigInt.from(100000000)), // Rp 1.000.000,00
          createdAt: now,
          updatedAt: now,
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('createVault, watchVaultsByAccount, and foreign key enforcement', () async {
      final now = DateTime.now().toUtc();
      final vaultId = uuid.v7();

      final created = await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: vaultId,
          accountId: accountId,
          name: 'Emergency Fund',
          targetAmount: Value(BigInt.from(500000000)),
          currentBalance: Value(BigInt.from(25000000)),
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(created.name, equals('Emergency Fund'));
      expect(created.currentBalance, equals(BigInt.from(25000000)));

      final activeList = await db.vaultDao.watchVaultsByAccount(accountId).first;
      expect(activeList.length, equals(1));
      expect(activeList.first.id, equals(vaultId));

      final total = await db.vaultDao.getAccountTotalVaultsBalance(accountId);
      expect(total, equals(BigInt.from(25000000)));

      // Missing parent account violates parent existence / FK check
      expect(
        () => db.vaultDao.createVault(
          LocalVaultsCompanion.insert(
            id: uuid.v7(),
            accountId: uuid.v7(),
            name: 'Orphan Vault',
            createdAt: now,
            updatedAt: now,
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('allocateToVault enforces SUM(currentBalance) <= account.balance', () async {
      final now = DateTime.now().toUtc();
      final v1Id = uuid.v7();
      final v2Id = uuid.v7();

      await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: v1Id,
          accountId: accountId,
          name: 'Tax Reserve',
          currentBalance: Value(BigInt.from(60000000)),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: v2Id,
          accountId: accountId,
          name: 'Vacation',
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Valid allocation within remaining 40,000,000
      final updated = await db.vaultDao.allocateToVault(
        v2Id,
        BigInt.from(30000000),
      );
      expect(updated.currentBalance, equals(BigInt.from(30000000)));

      // Over-allocation (60M + 30M + 20M = 110M > 100M) must throw ValidationException
      await expectLater(
        () => db.vaultDao.allocateToVault(v2Id, BigInt.from(20000000)),
        throwsA(isA<ValidationException>()),
      );

      final totalAfter = await db.vaultDao.getAccountTotalVaultsBalance(accountId);
      expect(totalAfter, equals(BigInt.from(90000000)));
    });

    test('withdrawFromVault checks lock state and sufficient balance', () async {
      final now = DateTime.now().toUtc();
      final lockedId = uuid.v7();
      final unlockedId = uuid.v7();

      await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: lockedId,
          accountId: accountId,
          name: 'Locked Vault',
          currentBalance: Value(BigInt.from(10000000)),
          isLocked: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.vaultDao.createVault(
        LocalVaultsCompanion.insert(
          id: unlockedId,
          accountId: accountId,
          name: 'Flexible Vault',
          currentBalance: Value(BigInt.from(10000000)),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await expectLater(
        () => db.vaultDao.withdrawFromVault(lockedId, BigInt.from(5000000)),
        throwsA(isA<ValidationException>()),
      );

      await expectLater(
        () => db.vaultDao.withdrawFromVault(unlockedId, BigInt.from(15000000)),
        throwsA(isA<ValidationException>()),
      );

      final afterWithdraw = await db.vaultDao.withdrawFromVault(
        unlockedId,
        BigInt.from(10000000),
      );
      expect(afterWithdraw.currentBalance, equals(BigInt.zero));

      await db.vaultDao.softDeleteVault(unlockedId);
      final remaining = await db.vaultDao.getVaultsByAccount(accountId);
      expect(remaining.any((v) => v.id == unlockedId), isFalse);
    });
  });
}
