import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:savoryx/features/health_card/domain/entities/executive_health_entity.dart';

part 'health_card_state.freezed.dart';

@freezed
sealed class HealthCardState with _$HealthCardState {
  const HealthCardState._();

  const factory HealthCardState.initial() = HealthCardInitial;

  const factory HealthCardState.loading() = HealthCardLoading;

  const factory HealthCardState.loaded({
    required ExecutiveHealthEntity report,
    @Default(false) bool isPrivacyMasked,
  }) = HealthCardLoaded;

  const factory HealthCardState.failure({
    required String message,
  }) = HealthCardFailure;
}
