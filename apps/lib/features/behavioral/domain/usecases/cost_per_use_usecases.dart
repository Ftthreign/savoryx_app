import 'package:injectable/injectable.dart';
import 'package:savoryx/features/behavioral/domain/entities/cost_per_use_item_entity.dart';
import 'package:savoryx/features/behavioral/domain/repositories/behavioral_repository.dart';

/// Single-responsibility use case streaming active Cost-per-Use items.
@lazySingleton
class WatchCostPerUseItemsUseCase {
  const WatchCostPerUseItemsUseCase(this._repository);

  final BehavioralRepository _repository;

  Stream<List<CostPerUseItemEntity>> call() =>
      _repository.watchCostPerUseItems();
}

/// Single-responsibility use case adding a high-value item to Cost-per-Use tracking.
@lazySingleton
class AddCostPerUseItemUseCase {
  const AddCostPerUseItemUseCase(this._repository);

  final BehavioralRepository _repository;

  Future<CostPerUseItemEntity> call({
    required String itemName,
    required int purchasePriceMinorUnits,
    required DateTime purchasedAt,
    String? transactionId,
    int initialUsageCount = 1,
  }) {
    if (itemName.trim().isEmpty) {
      throw ArgumentError('Item name cannot be empty.');
    }
    if (purchasePriceMinorUnits <= 0) {
      throw ArgumentError('Purchase price must be positive.');
    }
    return _repository.addCostPerUseItem(
      itemName: itemName.trim(),
      purchasePriceMinorUnits: purchasePriceMinorUnits,
      purchasedAt: purchasedAt,
      transactionId: transactionId,
      initialUsageCount: initialUsageCount,
    );
  }
}

/// Single-responsibility use case incrementing usage count of a tracked item by 1.
@lazySingleton
class LogItemUsageUseCase {
  const LogItemUsageUseCase(this._repository);

  final BehavioralRepository _repository;

  Future<CostPerUseItemEntity> call(String itemId) {
    if (itemId.trim().isEmpty) {
      throw ArgumentError('Item ID cannot be empty.');
    }
    return _repository.logItemUsage(itemId);
  }
}
