import 'dart:async';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/utils/chart_angle_calculator.dart';
import 'package:savoryx/core/utils/financial_math.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';

/// Offline-first analytics aggregator reading directly from Drift SQLite tables
/// (`LocalTransactions`, `LocalCategories`, `LocalBudgets`) using pure integer math.
abstract class AnalyticsLocalDataSource {
  Stream<AnalyticsSummaryEntity> watchAnalyticsSummary(AnalyticsPeriod period);

  Future<FinancialVelocityEntity> getFinancialVelocity(AnalyticsPeriod period);
}

@LazySingleton(as: AnalyticsLocalDataSource)
class AnalyticsLocalDataSourceImpl implements AnalyticsLocalDataSource {
  const AnalyticsLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  static const String _uncategorizedId = 'uncategorized';
  static const String _uncategorizedName = 'Lainnya';
  static const String _uncategorizedColor = '#8DB355';

  @override
  Stream<AnalyticsSummaryEntity> watchAnalyticsSummary(
    AnalyticsPeriod period,
  ) {
    return Stream<AnalyticsSummaryEntity>.multi(
      (MultiStreamController<AnalyticsSummaryEntity> controller) {
        bool isClosed = false;

        Future<void> pushLatest() async {
          if (isClosed) {
            return;
          }
          try {
            final summary = await computeSummary(period);
            if (!isClosed) {
              controller.add(summary);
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
                _db.localTransactions,
                _db.localCategories,
                _db.localBudgets,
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
  Future<FinancialVelocityEntity> getFinancialVelocity(
    AnalyticsPeriod period,
  ) async {
    final summary = await computeSummary(period);
    return summary.velocity;
  }

  Future<AnalyticsSummaryEntity> computeSummary(
    AnalyticsPeriod period, {
    DateTime? nowOverride,
  }) async {
    final now = (nowOverride ?? DateTime.now()).toUtc();
    final periodStart = _resolveStartUtc(period, now);
    final currentPeriodKey =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';

    final txQuery = _db.select(_db.localTransactions)
      ..where((t) {
        Expression<bool> predicate = t.deletedAt.isNull();
        if (periodStart != null) {
          predicate = predicate &
              t.transactionTime.isBiggerOrEqualValue(periodStart);
        }
        return predicate;
      });

    final (transactions, categories, budgets) = await (
      txQuery.get(),
      (_db.select(_db.localCategories)..where((t) => t.deletedAt.isNull())).get(),
      (_db.select(_db.localBudgets)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.isActive.equals(true) &
                  t.period.equals(currentPeriodKey),
            ))
          .get(),
    ).wait;

    final categoryById = <String, LocalCategory>{
      for (final cat in categories) cat.id: cat,
    };

    BigInt totalExpense = BigInt.zero;
    BigInt totalIncome = BigInt.zero;
    final categoryTotals = <String, BigInt>{};
    final categoryCounts = <String, int>{};

    for (final tx in transactions) {
      final txType = tx.type.toUpperCase();
      final amount = tx.baseAmount > BigInt.zero ? tx.baseAmount : tx.amount;
      if (txType == 'INCOME') {
        totalIncome += amount;
        continue;
      }
      if (txType != 'EXPENSE') {
        continue;
      }

      totalExpense += amount;
      final resolvedCategory =
          tx.categoryId != null ? categoryById[tx.categoryId] : null;
      final groupKey = resolvedCategory?.id ?? _uncategorizedId;
      categoryTotals[groupKey] = (categoryTotals[groupKey] ?? BigInt.zero) + amount;
      categoryCounts[groupKey] = (categoryCounts[groupKey] ?? 0) + 1;
    }

    final slices = <AnalyticsCategorySliceEntity>[];
    for (final entry in categoryTotals.entries) {
      final cat = categoryById[entry.key];
      final minorUnits = entry.value.isValidInt ? entry.value.toInt() : 0;
      if (minorUnits <= 0) {
        continue;
      }
      slices.add(
        AnalyticsCategorySliceEntity(
          categoryId: entry.key,
          categoryName: cat?.name ?? _uncategorizedName,
          colorHex: cat?.color ?? _uncategorizedColor,
          amountMinorUnits: minorUnits,
          transactionCount: categoryCounts[entry.key] ?? 0,
        ),
      );
    }

    slices.sort(
      (a, b) => b.amountMinorUnits.compareTo(a.amountMinorUnits),
    );

    BigInt totalBudget = BigInt.zero;
    for (final budget in budgets) {
      totalBudget += budget.allocatedAmount + budget.rolloverAmount;
    }

    final expenseInt = totalExpense.isValidInt ? totalExpense.toInt() : 0;
    final incomeInt = totalIncome.isValidInt ? totalIncome.toInt() : 0;
    final budgetInt = totalBudget.isValidInt ? totalBudget.toInt() : 0;

    final hasBudgetBaseline = budgetInt > 0;
    final int velocityBasisPoints;
    if (hasBudgetBaseline) {
      velocityBasisPoints = ChartAngleCalculator.velocityBasisPointsFromAmounts(
        spentMinorUnits: expenseInt,
        limitMinorUnits: budgetInt,
      );
    } else if (incomeInt > 0) {
      velocityBasisPoints = ChartAngleCalculator.velocityBasisPointsFromAmounts(
        spentMinorUnits: expenseInt,
        limitMinorUnits: incomeInt,
      );
    } else if (expenseInt > 0) {
      velocityBasisPoints = FinancialMath.basisPointsScale;
    } else {
      velocityBasisPoints = 0;
    }

    final int savingsRateBasisPoints;
    if (incomeInt > 0 && incomeInt > expenseInt) {
      final savedMinor = incomeInt - expenseInt;
      savingsRateBasisPoints = ((savedMinor * FinancialMath.basisPointsScale) ~/
              incomeInt)
          .clamp(0, FinancialMath.basisPointsScale);
    } else {
      savingsRateBasisPoints = 0;
    }

    return AnalyticsSummaryEntity(
      period: period,
      slices: List<AnalyticsCategorySliceEntity>.unmodifiable(slices),
      totalExpenseMinorUnits: expenseInt,
      velocity: FinancialVelocityEntity(
        totalExpenseMinorUnits: expenseInt,
        totalIncomeMinorUnits: incomeInt,
        totalBudgetMinorUnits: budgetInt,
        velocityBasisPoints: velocityBasisPoints,
        savingsRateBasisPoints: savingsRateBasisPoints,
        hasBudgetBaseline: hasBudgetBaseline,
      ),
    );
  }

  static DateTime? _resolveStartUtc(AnalyticsPeriod period, DateTime nowUtc) {
    return switch (period) {
      AnalyticsPeriod.currentMonth => DateTime.utc(nowUtc.year, nowUtc.month, 1),
      AnalyticsPeriod.last30Days => nowUtc.subtract(const Duration(days: 30)),
      AnalyticsPeriod.allTime => null,
    };
  }
}
