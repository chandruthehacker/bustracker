// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehicleEntity _$VehicleEntityFromJson(Map<String, dynamic> json) =>
    _VehicleEntity(
      vehicleId: json['vehicleId'] as String,
      busName: json['busName'] as String,
      busNumber: json['busNumber'] as String,
      busType: json['busType'] as String,
      seatCapacity: (json['seatCapacity'] as num).toInt(),
      driverId: json['driverId'] as String,
      isActive: json['isActive'] as bool? ?? true,
      location: json['location'] == null
          ? null
          : LocationPoint.fromJson(json['location'] as Map<String, dynamic>),
      geohash: json['geohash'] as String?,
      currentTripId: json['currentTripId'] as String?,
      currentRouteId: json['currentRouteId'] as String?,
      state: json['state'] as String?,
      district: json['district'] as String?,
      city: json['city'] as String?,
    );

Map<String, dynamic> _$VehicleEntityToJson(_VehicleEntity instance) =>
    <String, dynamic>{
      'vehicleId': instance.vehicleId,
      'busName': instance.busName,
      'busNumber': instance.busNumber,
      'busType': instance.busType,
      'seatCapacity': instance.seatCapacity,
      'driverId': instance.driverId,
      'isActive': instance.isActive,
      'location': instance.location,
      'geohash': instance.geohash,
      'currentTripId': instance.currentTripId,
      'currentRouteId': instance.currentRouteId,
      'state': instance.state,
      'district': instance.district,
      'city': instance.city,
    };
