import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/core/utils/cost_per_use_calculator.dart';

part 'cost_per_use_item_entity.freezed.dart';

/// Pure domain entity tracking a high-value item and its real Cost-per-Use.
@freezed
class CostPerUseItemEntity with _$CostPerUseItemEntity {
  const CostPerUseItemEntity._();

  const factory CostPerUseItemEntity({
    required String id,
    String? transactionId,
    required String itemName,
    required int purchasePriceMinorUnits,
    required int usageCount,
    required DateTime purchasedAt,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CostPerUseItemEntity;

  int get costPerUseMinorUnits => CostPerUseCalculator.costPerUseMinorUnits(
        purchasePriceMinorUnits: purchasePriceMinorUnits,
        usageCount: usageCount,
      );

  int costPerDayOwnedMinorUnits({DateTime? referenceUtc}) =>
      CostPerUseCalculator.costPerDayOwnedMinorUnits(
        purchasePriceMinorUnits: purchasePriceMinorUnits,
        purchasedAtUtc: purchasedAt,
        referenceUtc: referenceUtc,
      );
}
