// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminRequest _$AdminRequestFromJson(Map<String, dynamic> json) =>
    _AdminRequest(
      requestId: json['requestId'] as String,
      driverUid: json['driverUid'] as String,
      driverEmail: json['driverEmail'] as String,
      driverName: json['driverName'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      busName: json['busName'] as String?,
      busNumber: json['busNumber'] as String?,
      busType: json['busType'] as String?,
      seatCapacity: (json['seatCapacity'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'pending',
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      reviewedAt: json['reviewedAt'] == null
          ? null
          : DateTime.parse(json['reviewedAt'] as String),
      reviewedBy: json['reviewedBy'] as String?,
      rejectionReason: json['rejectionReason'] as String?,
    );

Map<String, dynamic> _$AdminRequestToJson(_AdminRequest instance) =>
    <String, dynamic>{
      'requestId': instance.requestId,
      'driverUid': instance.driverUid,
      'driverEmail': instance.driverEmail,
      'driverName': instance.driverName,
      'licenseNumber': instance.licenseNumber,
      'busName': instance.busName,
      'busNumber': instance.busNumber,
      'busType': instance.busType,
      'seatCapacity': instance.seatCapacity,
      'status': instance.status,
      'requestedAt': instance.requestedAt.toIso8601String(),
      'reviewedAt': instance.reviewedAt?.toIso8601String(),
      'reviewedBy': instance.reviewedBy,
      'rejectionReason': instance.rejectionReason,
    };
