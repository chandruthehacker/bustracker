import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert.freezed.dart';
part 'alert.g.dart';

/// Proximity alert set by a passenger.
///
/// "Notify me when bus X is within Y km"
@freezed
abstract class AlertEntity with _$AlertEntity {
  const factory AlertEntity({
    required String alertId,
    required String vehicleId,
    required String busName,
    required double radiusKm,
    @Default(true) bool isActive,
    required DateTime createdAt,
    DateTime? lastTriggeredAt,
  }) = _AlertEntity;

  factory AlertEntity.fromJson(Map<String, dynamic> json) =>
      _$AlertEntityFromJson(json);
}
