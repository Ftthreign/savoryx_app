import 'package:injectable/injectable.dart';
import 'package:savoryx/core/database/app_database.dart';
import 'package:savoryx/core/database/daos/behavioral_dao.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';
import 'package:savoryx/features/behavioral/domain/repositories/behavioral_repository.dart';

/// Concrete offline-first Drift implementation of [BehavioralRepository].
@LazySingleton(as: BehavioralRepository)
class BehavioralRepositoryImpl implements BehavioralRepository {
  const BehavioralRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<CostPerUseItemEntity>> watchCostPerUseItems() {
    return _db.behavioralDao
        .watchActiveCostPerUseItems()
        .map((rows) => rows.map(_mapItem).toList(growable: false));
  }

  @override
  Future<CostPerUseItemEntity> addCostPerUseItem({
    required String itemName,
    required int purchasePriceMinorUnits,
    required DateTime purchasedAt,
    String? transactionId,
    int initialUsageCount = 1,
  }) async {
    final row = await _db.behavioralDao.insertCostPerUseItem(
      itemName: itemName,
      purchasePrice: BigInt.from(purchasePriceMinorUnits),
      purchasedAt: purchasedAt,
      transactionId: transactionId,
      initialUsageCount: initialUsageCount,
    );
    return _mapItem(row);
  }

  @override
  Future<CostPerUseItemEntity> logItemUsage(String itemId) async {
    final row = await _db.behavioralDao.incrementUsageCount(itemId);
    return _mapItem(row);
  }

  @override
  Future<void> deleteCostPerUseItem(String itemId) {
    return _db.behavioralDao.softDeleteCostPerUseItem(itemId);
  }

  @override
  Stream<List<DueRegretTransactionEntity>> watchDueRegretTransactions({
    DateTime? referenceUtc,
  }) {
    return _db.behavioralDao
        .watchDueRegretTransactions(referenceUtc: referenceUtc)
        .map((rows) => rows.map(_mapDueRow).toList(growable: false));
  }

  @override
  Stream<List<RegretAuditRecordEntity>> watchCompletedRegretAudits() {
    return _db.behavioralDao
        .watchCompletedRegretAudits()
        .map((rows) => rows.map(_mapAudit).toList(growable: false));
  }

  @override
  Future<RegretAuditRecordEntity> submitRegretVerdict({
    required String transactionId,
    required RegretVerdict verdict,
    String? reflectionNote,
  }) async {
    final row = await _db.behavioralDao.submitRegretVerdict(
      transactionId: transactionId,
      verdict: verdict.toDbString(),
      reflectionNote: reflectionNote,
    );
    return _mapAudit(row);
  }

  static CostPerUseItemEntity _mapItem(LocalCostPerUseItem row) {
    return CostPerUseItemEntity(
      id: row.id,
      transactionId: row.transactionId,
      itemName: row.itemName,
      purchasePriceMinorUnits: row.purchasePrice.toInt(),
      usageCount: row.usageCount,
      purchasedAt: row.purchasedAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  static DueRegretTransactionEntity _mapDueRow(DueRegretTransactionRow row) {
    return DueRegretTransactionEntity(
      transactionId: row.transactionId,
      amountMinorUnits: row.amount.toInt(),
      currency: row.currency,
      categoryName: row.categoryName,
      note: row.note,
      transactionTime: row.transactionTime,
    );
  }

  static RegretAuditRecordEntity _mapAudit(LocalRegretAudit row) {
    return RegretAuditRecordEntity(
      id: row.id,
      transactionId: row.transactionId,
      verdict: RegretVerdict.fromDbString(row.verdict),
      reflectionNote: row.reflectionNote,
      auditedAt: row.auditedAt,
    );
  }
}
