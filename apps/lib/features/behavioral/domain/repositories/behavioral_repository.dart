import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/entities/regret_audit_entity.dart';

/// Pure domain contract for Cost-per-Use tracking and 14-Day Regret Audit persistence.
abstract class BehavioralRepository {
  Stream<List<CostPerUseItemEntity>> watchCostPerUseItems();

  Future<CostPerUseItemEntity> addCostPerUseItem({
    required String itemName,
    required int purchasePriceMinorUnits,
    required DateTime purchasedAt,
    String? transactionId,
    int initialUsageCount = 1,
  });

  Future<CostPerUseItemEntity> logItemUsage(String itemId);

  Future<void> deleteCostPerUseItem(String itemId);

  Stream<List<DueRegretTransactionEntity>> watchDueRegretTransactions({
    DateTime? referenceUtc,
  });

  Stream<List<RegretAuditRecordEntity>> watchCompletedRegretAudits();

  Future<RegretAuditRecordEntity> submitRegretVerdict({
    required String transactionId,
    required RegretVerdict verdict,
    String? reflectionNote,
  });
}
