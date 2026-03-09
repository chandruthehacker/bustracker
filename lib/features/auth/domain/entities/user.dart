import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

enum UserRole { passenger, driver, admin }

@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String uid,
    required String email,
    required UserRole role,
    String? displayName,
    String? photoUrl,
    @Default(true) bool isActive,
    @Default(false) bool isBanned,
    required DateTime createdAt,

    // Driver specific fields
    String? vehicleId,
    String? licenseNumber,
    @Default('pending') String approvalStatus,

    // Extended profile fields
    String? mobileNumber,
    int? age,
  }) = _UserEntity;

  factory UserEntity.fromJson(Map<String, dynamic> json) =>
      _$UserEntityFromJson(json);
}
