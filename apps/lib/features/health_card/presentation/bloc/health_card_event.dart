import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

part 'health_card_event.freezed.dart';

@freezed
sealed class HealthCardEvent with _$HealthCardEvent {
  const factory HealthCardEvent.started({
    DateTime? referenceDateUtc,
  }) = HealthCardStarted;

  const factory HealthCardEvent.summaryUpdated(
    ExecutiveHealthEntity report,
  ) = HealthCardSummaryUpdated;

  const factory HealthCardEvent.privacyToggled() = HealthCardPrivacyToggled;
}
