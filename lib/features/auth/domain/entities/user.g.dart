// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserEntity _$UserEntityFromJson(Map<String, dynamic> json) => _UserEntity(
  uid: json['uid'] as String,
  email: json['email'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  displayName: json['displayName'] as String?,
  photoUrl: json['photoUrl'] as String?,
  isActive: json['isActive'] as bool? ?? true,
  isBanned: json['isBanned'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
  vehicleId: json['vehicleId'] as String?,
  licenseNumber: json['licenseNumber'] as String?,
  approvalStatus: json['approvalStatus'] as String? ?? 'pending',
  mobileNumber: json['mobileNumber'] as String?,
  age: (json['age'] as num?)?.toInt(),
);

Map<String, dynamic> _$UserEntityToJson(_UserEntity instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'role': _$UserRoleEnumMap[instance.role]!,
      'displayName': instance.displayName,
      'photoUrl': instance.photoUrl,
      'isActive': instance.isActive,
      'isBanned': instance.isBanned,
      'createdAt': instance.createdAt.toIso8601String(),
      'vehicleId': instance.vehicleId,
      'licenseNumber': instance.licenseNumber,
      'approvalStatus': instance.approvalStatus,
      'mobileNumber': instance.mobileNumber,
      'age': instance.age,
    };

const _$UserRoleEnumMap = {
  UserRole.passenger: 'passenger',
  UserRole.driver: 'driver',
  UserRole.admin: 'admin',
};
