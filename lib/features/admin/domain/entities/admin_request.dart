import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_request.freezed.dart';
part 'admin_request.g.dart';

/// Represents a driver registration/approval request sitting in the adminQueue
@freezed
abstract class AdminRequest with _$AdminRequest {
  const factory AdminRequest({
    required String requestId,
    required String driverUid,
    required String driverEmail,
    String? driverName,
    String? licenseNumber,

    // Vehicle info submitted with the request
    String? busName,
    String? busNumber,
    String? busType,
    int? seatCapacity,

    @Default('pending') String status, // pending | approved | rejected
    required DateTime requestedAt,
    DateTime? reviewedAt,
    String? reviewedBy,
    String? rejectionReason,
  }) = _AdminRequest;

  factory AdminRequest.fromJson(Map<String, dynamic> json) =>
      _$AdminRequestFromJson(json);
}
