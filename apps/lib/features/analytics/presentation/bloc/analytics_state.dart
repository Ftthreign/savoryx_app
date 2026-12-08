import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';

part 'analytics_state.freezed.dart';

@freezed
sealed class AnalyticsState with _$AnalyticsState {
  const AnalyticsState._();

  const factory AnalyticsState.initial() = AnalyticsInitial;

  const factory AnalyticsState.loading({
    @Default(AnalyticsPeriod.currentMonth) AnalyticsPeriod period,
  }) = AnalyticsLoading;

  const factory AnalyticsState.loaded({
    required AnalyticsPeriod period,
    required List<AnalyticsCategorySliceEntity> slices,
    required FinancialVelocityEntity velocity,
    required int totalExpenseMinorUnits,
    int? selectedSegmentIndex,
  }) = AnalyticsLoaded;

  const factory AnalyticsState.failure({
    required String message,
    @Default(AnalyticsPeriod.currentMonth) AnalyticsPeriod period,
  }) = AnalyticsFailure;
}
