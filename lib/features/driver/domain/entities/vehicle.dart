import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/utils/location_point.dart';

part 'vehicle.freezed.dart';
part 'vehicle.g.dart';

@freezed
abstract class VehicleEntity with _$VehicleEntity {
  const factory VehicleEntity({
    required String vehicleId,
    required String busName,
    required String busNumber,
    required String busType,
    required int seatCapacity,
    required String driverId,
    @Default(true) bool isActive,
    LocationPoint? location,
    String? geohash,
    String? currentTripId,
    String? currentRouteId,
    // Location hierarchy for search
    String? state,
    String? district,
    String? city,
  }) = _VehicleEntity;

  factory VehicleEntity.fromJson(Map<String, dynamic> json) =>
      _$VehicleEntityFromJson(json);
}
