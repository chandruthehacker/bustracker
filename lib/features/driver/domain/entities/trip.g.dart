// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripEntity _$TripEntityFromJson(Map<String, dynamic> json) => _TripEntity(
  tripId: json['tripId'] as String,
  routeId: json['routeId'] as String,
  vehicleId: json['vehicleId'] as String,
  driverId: json['driverId'] as String,
  status: json['status'] as String,
  startedAt: DateTime.parse(json['startedAt'] as String),
  pausedAt: json['pausedAt'] == null
      ? null
      : DateTime.parse(json['pausedAt'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
);

Map<String, dynamic> _$TripEntityToJson(_TripEntity instance) =>
    <String, dynamic>{
      'tripId': instance.tripId,
      'routeId': instance.routeId,
      'vehicleId': instance.vehicleId,
      'driverId': instance.driverId,
      'status': instance.status,
      'startedAt': instance.startedAt.toIso8601String(),
      'pausedAt': instance.pausedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
    };
