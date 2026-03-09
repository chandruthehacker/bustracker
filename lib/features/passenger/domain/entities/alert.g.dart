// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AlertEntity _$AlertEntityFromJson(Map<String, dynamic> json) => _AlertEntity(
  alertId: json['alertId'] as String,
  vehicleId: json['vehicleId'] as String,
  busName: json['busName'] as String,
  radiusKm: (json['radiusKm'] as num).toDouble(),
  isActive: json['isActive'] as bool? ?? true,
  createdAt: DateTime.parse(json['createdAt'] as String),
  lastTriggeredAt: json['lastTriggeredAt'] == null
      ? null
      : DateTime.parse(json['lastTriggeredAt'] as String),
);

Map<String, dynamic> _$AlertEntityToJson(_AlertEntity instance) =>
    <String, dynamic>{
      'alertId': instance.alertId,
      'vehicleId': instance.vehicleId,
      'busName': instance.busName,
      'radiusKm': instance.radiusKm,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastTriggeredAt': instance.lastTriggeredAt?.toIso8601String(),
    };
