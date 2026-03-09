import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip.freezed.dart';
part 'trip.g.dart';

@freezed
abstract class TripEntity with _$TripEntity {
  const factory TripEntity({
    required String tripId,
    required String routeId,
    required String vehicleId,
    required String driverId,
    required String status,
    required DateTime startedAt,
    DateTime? pausedAt,
    DateTime? completedAt,
  }) = _TripEntity;

  factory TripEntity.fromJson(Map<String, dynamic> json) =>
      _$TripEntityFromJson(json);
}
