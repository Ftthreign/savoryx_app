import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/analytics/domain/entities/analytics_entity.dart';

part 'analytics_event.freezed.dart';

@freezed
sealed class AnalyticsEvent with _$AnalyticsEvent {
  const factory AnalyticsEvent.started({
    @Default(AnalyticsPeriod.currentMonth) AnalyticsPeriod period,
  }) = AnalyticsStarted;

  const factory AnalyticsEvent.periodChanged(
    AnalyticsPeriod period,
  ) = AnalyticsPeriodChanged;

  const factory AnalyticsEvent.segmentToggled(
    int? index,
  ) = AnalyticsSegmentToggled;

  const factory AnalyticsEvent.summaryUpdated(
    AnalyticsSummaryEntity summary,
  ) = AnalyticsSummaryUpdated;
}
