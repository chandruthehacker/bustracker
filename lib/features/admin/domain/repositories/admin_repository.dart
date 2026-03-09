import 'package:bustracker/features/admin/domain/entities/admin_request.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';

/// Abstract contract for admin operations
abstract class AdminRepository {
  // ── Approval Queue ──
  Stream<List<AdminRequest>> watchPendingRequests();
  Future<void> approveDriver(String requestId, String driverUid, String reviewerUid);
  Future<void> rejectDriver(String requestId, String driverUid, String reviewerUid, String reason);

  // ── User Management ──
  Stream<List<UserEntity>> watchAllDrivers();
  Stream<List<UserEntity>> watchAllPassengers();
  Future<void> suspendUser(String uid);
  Future<void> unsuspendUser(String uid);
  Future<void> banUser(String uid);
  Future<void> unbanUser(String uid);

  // ── Vehicle Monitoring ──
  Stream<List<VehicleEntity>> watchAllVehicles();

  // ── Dashboard Stats ──
  Future<Map<String, int>> getDashboardStats();

  // ── Repair ──
  Future<int> repairApprovalStatuses();
}
