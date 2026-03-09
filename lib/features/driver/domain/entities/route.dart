import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/utils/location_point.dart';

part 'route.freezed.dart';
part 'route.g.dart';

@freezed
abstract class RouteEntity with _$RouteEntity {
  const factory RouteEntity({
    required String routeId,
    required String vehicleId,
    required String driverId,
    required String name,
    required LocationPoint startLocation,
    required List<LocationPoint> stops,
    required LocationPoint endLocation,
    required String encodedPolyline,
    required int distanceMeters,
    required int durationSeconds,
  }) = _RouteEntity;

  factory RouteEntity.fromJson(Map<String, dynamic> json) =>
      _$RouteEntityFromJson(json);
}
