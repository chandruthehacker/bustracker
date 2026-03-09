import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bustracker/di/service_providers.dart';
import 'package:bustracker/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:bustracker/features/admin/domain/entities/admin_request.dart';
import 'package:bustracker/features/admin/domain/repositories/admin_repository.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';

// ═══════════════════════════════════════════════════════════
// REPOSITORY
// ═══════════════════════════════════════════════════════════

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
    realtimeDbService: ref.watch(realtimeDbServiceProvider),
  );
});

// ═══════════════════════════════════════════════════════════
// PENDING APPROVAL REQUESTS
// ═══════════════════════════════════════════════════════════

final pendingRequestsProvider = StreamProvider<List<AdminRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(adminRepositoryProvider).watchPendingRequests();
});

// ═══════════════════════════════════════════════════════════
// ALL DRIVERS
// ═══════════════════════════════════════════════════════════

final allDriversProvider = StreamProvider<List<UserEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(adminRepositoryProvider).watchAllDrivers();
});

// ═══════════════════════════════════════════════════════════
// ALL PASSENGERS
// ═══════════════════════════════════════════════════════════

final allPassengersProvider = StreamProvider<List<UserEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(adminRepositoryProvider).watchAllPassengers();
});

// ═══════════════════════════════════════════════════════════
// ALL VEHICLES
// ═══════════════════════════════════════════════════════════

final allVehiclesProvider = StreamProvider<List<VehicleEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(adminRepositoryProvider).watchAllVehicles();
});

// ═══════════════════════════════════════════════════════════
// DASHBOARD STATS
// ═══════════════════════════════════════════════════════════

final dashboardStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(adminRepositoryProvider);
  // Repair any mismatched approval statuses from prior bugs
  await repo.repairApprovalStatuses();
  return repo.getDashboardStats();
});
