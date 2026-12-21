import 'dart:async';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

/// Offline-first datasource aggregating Drift SQLite tables (`LocalAccounts`,
/// `LocalTransactions`, `LocalCategories`, `LocalVaults`) into [HealthRawInputs].
abstract class HealthCardLocalDataSource {
  Stream<HealthRawInputs> watchMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  });

  Future<HealthRawInputs> getMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  });
}

@LazySingleton(as: HealthCardLocalDataSource)
class HealthCardLocalDataSourceImpl implements HealthCardLocalDataSource {
  const HealthCardLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  static const Set<String> _liquidAccountTypes = <String>{
    'CASH',
    'BANK',
    'E_WALLET',
  };

  static const List<String> _fixedCategoryKeywords = <String>[
    'tagihan',
    'utilitas',
    'listrik',
    'air',
    'internet',
    'sewa',
    'kos',
    'kpr',
    'cicilan',
    'asuransi',
    'kesehatan',
    'bpjs',
    'pajak',
  ];

  static const Set<String> _fixedCategoryIcons = <String>{
    'receipt',
    'heart-pulse',
    'shield',
    'home',
  };

  @override
  Stream<HealthRawInputs> watchMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) {
    return Stream<HealthRawInputs>.multi(
      (MultiStreamController<HealthRawInputs> controller) {
        bool isClosed = false;

        Future<void> pushLatest() async {
          if (isClosed) {
            return;
          }
          try {
            final inputs = await getMonthlyHealthInputs(
              referenceDateUtc: referenceDateUtc,
            );
            if (!isClosed) {
              controller.add(inputs);
            }
          } catch (e, st) {
            if (!isClosed) {
              controller.addError(e, st);
            }
          }
        }

        final sub = _db
            .customSelect(
              'SELECT 1',
              readsFrom: <ResultSetImplementation<HasResultSet, Object?>>{
                _db.localAccounts,
                _db.localTransactions,
                _db.localCategories,
                _db.localVaults,
              },
            )
            .watch()
            .listen((_) => unawaited(pushLatest()));

        controller.onCancel = () {
          isClosed = true;
          return sub.cancel();
        };
      },
    );
  }

  @override
  Future<HealthRawInputs> getMonthlyHealthInputs({
    DateTime? referenceDateUtc,
  }) async {
    final DateTime nowUtc = (referenceDateUtc ?? DateTime.now()).toUtc();
    final DateTime monthStart = DateTime.utc(nowUtc.year, nowUtc.month, 1);
    final DateTime nextMonthStart =
        DateTime.utc(nowUtc.year, nowUtc.month + 1, 1);
    final DateTime quarterStart = DateTime.utc(nowUtc.year, nowUtc.month - 2, 1);

    final (accounts, categories, vaults, quarterTransactions) = await (
      (_db.select(_db.localAccounts)..where((t) => t.deletedAt.isNull())).get(),
      (_db.select(_db.localCategories)..where((t) => t.deletedAt.isNull()))
          .get(),
      (_db.select(_db.localVaults)..where((t) => t.deletedAt.isNull())).get(),
      (_db.select(_db.localTransactions)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.transactionTime.isBiggerOrEqualValue(quarterStart) &
                  t.transactionTime.isSmallerThanValue(nextMonthStart),
            ))
          .get(),
    ).wait;

    final Map<String, LocalCategory> categoryById = <String, LocalCategory>{
      for (final cat in categories) cat.id: cat,
    };

    BigInt liquidBalance = BigInt.zero;
    BigInt netWorthCurrent = BigInt.zero;
    for (final account in accounts) {
      netWorthCurrent += account.balance;
      if (_liquidAccountTypes.contains(account.type.toUpperCase())) {
        liquidBalance += account.balance;
      }
    }

    BigInt totalVaultBalance = BigInt.zero;
    for (final vault in vaults) {
      totalVaultBalance += vault.currentBalance;
    }

    BigInt monthlyIncome = BigInt.zero;
    BigInt monthlyExpense = BigInt.zero;
    BigInt needsExpense = BigInt.zero;
    BigInt wantsExpense = BigInt.zero;
    BigInt fixedExpense = BigInt.zero;
    BigInt variableExpense = BigInt.zero;

    BigInt quarterIncome = BigInt.zero;
    BigInt quarterExpense = BigInt.zero;
    BigInt quarterEssentialExpense = BigInt.zero;
    final Set<String> activeEssentialMonths = <String>{};
    int monthlyTxCount = 0;

    for (final tx in quarterTransactions) {
      final String txType = tx.type.toUpperCase();
      final BigInt amount = tx.baseAmount > BigInt.zero ? tx.baseAmount : tx.amount;
      final DateTime txTimeUtc = tx.transactionTime.toUtc();
      final bool isCurrentMonth = !txTimeUtc.isBefore(monthStart) &&
          txTimeUtc.isBefore(nextMonthStart);

      if (txType == 'INCOME') {
        quarterIncome += amount;
        if (isCurrentMonth) {
          monthlyIncome += amount;
          monthlyTxCount++;
        }
        continue;
      }

      if (txType != 'EXPENSE') {
        continue;
      }

      quarterExpense += amount;
      final LocalCategory? cat =
          tx.categoryId != null ? categoryById[tx.categoryId] : null;
      final bool isWants = cat?.isWants ?? false;
      final bool isFixed = _isFixedCategory(cat);

      if (!isWants) {
        quarterEssentialExpense += amount;
        activeEssentialMonths.add(
          '${txTimeUtc.year}-${txTimeUtc.month.toString().padLeft(2, '0')}',
        );
      }

      if (isCurrentMonth) {
        monthlyExpense += amount;
        monthlyTxCount++;
        if (isWants) {
          wantsExpense += amount;
        } else {
          needsExpense += amount;
        }
        if (isFixed) {
          fixedExpense += amount;
        } else {
          variableExpense += amount;
        }
      }
    }

    final BigInt avgEssentialMonthly = activeEssentialMonths.isEmpty
        ? (needsExpense > BigInt.zero ? needsExpense : monthlyExpense)
        : quarterEssentialExpense ~/ BigInt.from(activeEssentialMonths.length);

    final BigInt netWorthPriorQuarter =
        netWorthCurrent - (quarterIncome - quarterExpense);

    final String periodLabel =
        '${nowUtc.year.toString().padLeft(4, '0')}-${nowUtc.month.toString().padLeft(2, '0')}';

    return HealthRawInputs(
      periodLabel: periodLabel,
      totalIncomeMinorUnits: _toSafeInt(monthlyIncome),
      totalExpenseMinorUnits: _toSafeInt(monthlyExpense),
      needsExpenseMinorUnits: _toSafeInt(needsExpense),
      wantsExpenseMinorUnits: _toSafeInt(wantsExpense),
      fixedExpenseMinorUnits: _toSafeInt(fixedExpense),
      variableExpenseMinorUnits: _toSafeInt(variableExpense),
      liquidBalanceMinorUnits: _toSafeInt(liquidBalance),
      totalVaultBalanceMinorUnits: _toSafeInt(totalVaultBalance),
      netWorthCurrentMinorUnits: _toSafeInt(netWorthCurrent),
      netWorthPriorQuarterMinorUnits: _toSafeInt(netWorthPriorQuarter),
      averageMonthlyEssentialExpenseMinorUnits: _toSafeInt(avgEssentialMonthly),
      transactionCount: monthlyTxCount,
    );
  }

  static bool _isFixedCategory(LocalCategory? category) {
    if (category == null || category.isWants) {
      return false;
    }
    if (_fixedCategoryIcons.contains(category.icon.toLowerCase())) {
      return true;
    }
    final String lowerName = category.name.toLowerCase();
    return _fixedCategoryKeywords.any(lowerName.contains);
  }

  static int _toSafeInt(BigInt value) {
    if (value.isValidInt) {
      return value.toInt();
    }
    return value.isNegative ? -1 << 62 : 1 << 62;
  }
}
