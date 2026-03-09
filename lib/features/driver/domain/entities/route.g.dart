// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RouteEntity _$RouteEntityFromJson(Map<String, dynamic> json) => _RouteEntity(
  routeId: json['routeId'] as String,
  vehicleId: json['vehicleId'] as String,
  driverId: json['driverId'] as String,
  name: json['name'] as String,
  startLocation: LocationPoint.fromJson(
    json['startLocation'] as Map<String, dynamic>,
  ),
  stops: (json['stops'] as List<dynamic>)
      .map((e) => LocationPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
  endLocation: LocationPoint.fromJson(
    json['endLocation'] as Map<String, dynamic>,
  ),
  encodedPolyline: json['encodedPolyline'] as String,
  distanceMeters: (json['distanceMeters'] as num).toInt(),
  durationSeconds: (json['durationSeconds'] as num).toInt(),
);

Map<String, dynamic> _$RouteEntityToJson(_RouteEntity instance) =>
    <String, dynamic>{
      'routeId': instance.routeId,
      'vehicleId': instance.vehicleId,
      'driverId': instance.driverId,
      'name': instance.name,
      'startLocation': instance.startLocation,
      'stops': instance.stops,
      'endLocation': instance.endLocation,
      'encodedPolyline': instance.encodedPolyline,
      'distanceMeters': instance.distanceMeters,
      'durationSeconds': instance.durationSeconds,
    };
