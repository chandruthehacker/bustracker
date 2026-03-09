import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:bustracker/core/constants/firebase_constants.dart';
import 'package:bustracker/features/admin/domain/entities/admin_request.dart';
import 'package:bustracker/features/admin/domain/repositories/admin_repository.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/services/firestore_service.dart';
import 'package:bustracker/services/realtime_db_service.dart';

class AdminRepositoryImpl implements AdminRepository {
  final FirestoreService _firestoreService;
  final RealtimeDbService _realtimeDbService;

  AdminRepositoryImpl({
    required FirestoreService firestoreService,
    required RealtimeDbService realtimeDbService,
  })  : _firestoreService = firestoreService,
        _realtimeDbService = realtimeDbService;

  // ═══════════════════════════════════════════════════════════
  // APPROVAL QUEUE
  // ═══════════════════════════════════════════════════════════

  @override
  Stream<List<AdminRequest>> watchPendingRequests() {
    return _firestoreService
        .collectionStream(
          FirebaseConstants.adminQueueCollection,
          filters: [
            QueryFilter(field: FirebaseConstants.fieldStatus, isEqualTo: 'pending'),
          ],
          orderBy: 'requestedAt',
          descending: true,
        )
        .map((snap) => snap.docs
            .map((doc) => _adminRequestFromDoc(doc))
            .toList());
  }

  @override
  Future<void> approveDriver(
      String requestId, String driverUid, String reviewerUid) async {
    // 1. Update admin queue doc
    await _firestoreService.updateDocument(
      FirebaseConstants.adminQueueCollection,
      requestId,
      {
        FirebaseConstants.fieldStatus: 'approved',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': reviewerUid,
      },
    );

    // 2. Update the driver's user doc
    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      driverUid,
      {
        FirebaseConstants.fieldApprovalStatus: 'approved',
        FirebaseConstants.fieldIsActive: true,
      },
    );
  }

  @override
  Future<void> rejectDriver(
      String requestId, String driverUid, String reviewerUid, String reason) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.adminQueueCollection,
      requestId,
      {
        FirebaseConstants.fieldStatus: 'rejected',
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': reviewerUid,
        'rejectionReason': reason,
      },
    );

    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      driverUid,
      {
        FirebaseConstants.fieldApprovalStatus: 'rejected',
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // REPAIR: Sync mismatched approval statuses
  // ═══════════════════════════════════════════════════════════

  /// Finds adminQueue entries marked approved/rejected whose corresponding
  /// user doc still has a different approvalStatus, and syncs them.
  @override
  Future<int> repairApprovalStatuses() async {
    int repaired = 0;
    try {
      final db = FirebaseFirestore.instance;

      // ── Part 1: Sync user docs to match approved/rejected queue decisions ──
      final queueSnap = await db
          .collection(FirebaseConstants.adminQueueCollection)
          .where(FirebaseConstants.fieldStatus, whereIn: ['approved', 'rejected'])
          .get();

      for (final qDoc in queueSnap.docs) {
        final data = qDoc.data();
        final driverUid = data['driverId'] as String? ?? '';
        final queueStatus = data['status'] as String? ?? '';
        if (driverUid.isEmpty) continue;

        final userDoc = await db
            .collection(FirebaseConstants.usersCollection)
            .doc(driverUid)
            .get();

        if (userDoc.exists) {
          final userData = userDoc.data() ?? {};
          final userApproval = userData[FirebaseConstants.fieldApprovalStatus] as String? ?? 'pending';

          if (userApproval != queueStatus) {
            final updates = <String, dynamic>{
              FirebaseConstants.fieldApprovalStatus: queueStatus,
            };
            if (queueStatus == 'approved') {
              updates[FirebaseConstants.fieldIsActive] = true;
            }
            await db
                .collection(FirebaseConstants.usersCollection)
                .doc(driverUid)
                .update(updates);
            repaired++;
          }
        }
      }

      // ── Part 2: Recreate missing adminQueue entries for orphaned pending users ──
      // Find drivers whose user doc says 'pending' but have no matching
      // pending adminQueue entry (queue entry was deleted or never created).
      final pendingUsersSnap = await db
          .collection(FirebaseConstants.usersCollection)
          .where(FirebaseConstants.fieldRole, isEqualTo: 'driver')
          .where(FirebaseConstants.fieldApprovalStatus, isEqualTo: 'pending')
          .get();

      // Collect all driverIds that already have a pending queue entry
      final pendingQueueSnap = await db
          .collection(FirebaseConstants.adminQueueCollection)
          .where(FirebaseConstants.fieldStatus, isEqualTo: 'pending')
          .get();
      final queuedDriverIds = pendingQueueSnap.docs
          .map((d) => d.data()['driverId'] as String? ?? '')
          .toSet();

      for (final userDoc in pendingUsersSnap.docs) {
        final uid = userDoc.id;
        if (queuedDriverIds.contains(uid)) continue; // already queued

        final userData = userDoc.data();
        // Fetch vehicle info if available
        final vehicleId = userData[FirebaseConstants.fieldVehicleId] as String? ?? '';
        Map<String, dynamic> vehicleData = {};
        if (vehicleId.isNotEmpty) {
          final vDoc = await db
              .collection(FirebaseConstants.vehiclesCollection)
              .doc(vehicleId)
              .get();
          if (vDoc.exists) vehicleData = vDoc.data() ?? {};
        }

        // Recreate the adminQueue entry
        await db.collection(FirebaseConstants.adminQueueCollection).add({
          'driverId': uid,
          'driverName': userData['displayName'] as String? ?? '',
          'email': userData[FirebaseConstants.fieldEmail] as String? ?? '',
          'licenseNumber': userData['licenseNumber'] as String? ?? '',
          'vehicleId': vehicleId,
          'busName': vehicleData['busName'] as String? ?? '',
          'busNumber': vehicleData['busNumber'] as String? ?? '',
          'busType': vehicleData['busType'] as String? ?? '',
          'seatCapacity': vehicleData['seatCapacity'] as num? ?? 0,
          'status': 'pending',
          'requestedAt': userData[FirebaseConstants.fieldCreatedAt] ?? FieldValue.serverTimestamp(),
        });
        repaired++;
      }
    } catch (_) {
      // Best-effort repair
    }
    return repaired;
  }

  // ═══════════════════════════════════════════════════════════
  // USER MANAGEMENT
  // ═══════════════════════════════════════════════════════════

  @override
  Stream<List<UserEntity>> watchAllDrivers() {
    return _firestoreService
        .collectionStream(
          FirebaseConstants.usersCollection,
          filters: [
            QueryFilter(field: FirebaseConstants.fieldRole, isEqualTo: 'driver'),
          ],
        )
        .map((snap) => snap.docs
            .map((doc) => _userFromDoc(doc))
            .toList());
  }

  @override
  Stream<List<UserEntity>> watchAllPassengers() {
    return _firestoreService
        .collectionStream(
          FirebaseConstants.usersCollection,
          filters: [
            QueryFilter(field: FirebaseConstants.fieldRole, isEqualTo: 'passenger'),
          ],
        )
        .map((snap) => snap.docs
            .map((doc) => _userFromDoc(doc))
            .toList());
  }

  @override
  Future<void> suspendUser(String uid) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      uid,
      {FirebaseConstants.fieldIsActive: false},
    );
  }

  @override
  Future<void> unsuspendUser(String uid) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      uid,
      {FirebaseConstants.fieldIsActive: true},
    );
  }

  @override
  Future<void> banUser(String uid) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      uid,
      {
        FirebaseConstants.fieldIsBanned: true,
        FirebaseConstants.fieldIsActive: false,
      },
    );
    // Also remove any live location data
    _realtimeDbService.removeLiveLocation(uid);
  }

  @override
  Future<void> unbanUser(String uid) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.usersCollection,
      uid,
      {
        FirebaseConstants.fieldIsBanned: false,
        FirebaseConstants.fieldIsActive: true,
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // VEHICLE MONITORING
  // ═══════════════════════════════════════════════════════════

  @override
  Stream<List<VehicleEntity>> watchAllVehicles() {
    return _firestoreService
        .collectionStream(FirebaseConstants.vehiclesCollection)
        .map((snap) => snap.docs
            .map((doc) => VehicleEntity.fromJson({...doc.data(), 'vehicleId': doc.id}))
            .toList());
  }

  // ═══════════════════════════════════════════════════════════
  // DASHBOARD STATISTICS
  // ═══════════════════════════════════════════════════════════

  @override
  Future<Map<String, int>> getDashboardStats() async {
    final usersSnap = await FirebaseFirestore.instance
        .collection(FirebaseConstants.usersCollection)
        .get();

    final vehiclesSnap = await FirebaseFirestore.instance
        .collection(FirebaseConstants.vehiclesCollection)
        .get();

    final pendingSnap = await FirebaseFirestore.instance
        .collection(FirebaseConstants.adminQueueCollection)
        .where(FirebaseConstants.fieldStatus, isEqualTo: 'pending')
        .get();

    final activeTripsSnap = await FirebaseFirestore.instance
        .collection(FirebaseConstants.tripsCollection)
        .where(FirebaseConstants.fieldStatus, isEqualTo: 'active')
        .get();

    int drivers = 0;
    int passengers = 0;
    int bannedUsers = 0;

    for (final doc in usersSnap.docs) {
      final data = doc.data();
      final role = data[FirebaseConstants.fieldRole] as String? ?? '';
      if (role == 'driver') drivers++;
      if (role == 'passenger') passengers++;
      if (data[FirebaseConstants.fieldIsBanned] == true) bannedUsers++;
    }

    return {
      'totalUsers': usersSnap.size,
      'drivers': drivers,
      'passengers': passengers,
      'totalVehicles': vehiclesSnap.size,
      'pendingApprovals': pendingSnap.size,
      'activeTrips': activeTripsSnap.size,
      'bannedUsers': bannedUsers,
    };
  }

  // ─── Mappers ──────────────────────────────────────────────

  AdminRequest _adminRequestFromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return AdminRequest(
      requestId: doc.id,
      driverUid: d['driverId'] as String? ?? '',
      driverEmail: d['email'] as String? ?? '',
      driverName: d['driverName'] as String?,
      licenseNumber: d['licenseNumber'] as String?,
      busName: d['busName'] as String?,
      busNumber: d['busNumber'] as String?,
      busType: d['busType'] as String?,
      seatCapacity: (d['seatCapacity'] as num?)?.toInt(),
      status: d['status'] as String? ?? 'pending',
      requestedAt: (d['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewedAt: (d['reviewedAt'] as Timestamp?)?.toDate(),
      reviewedBy: d['reviewedBy'] as String?,
      rejectionReason: d['rejectionReason'] as String?,
    );
  }

  UserEntity _userFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return UserEntity(
      uid: doc.id,
      email: d[FirebaseConstants.fieldEmail] as String? ?? '',
      role: _parseRole(d[FirebaseConstants.fieldRole] as String? ?? 'passenger'),
      displayName: d['displayName'] as String?,
      photoUrl: d['photoUrl'] as String?,
      isActive: d[FirebaseConstants.fieldIsActive] as bool? ?? true,
      isBanned: d[FirebaseConstants.fieldIsBanned] as bool? ?? false,
      createdAt: (d[FirebaseConstants.fieldCreatedAt] as Timestamp?)?.toDate() ??
          DateTime.now(),
      vehicleId: d[FirebaseConstants.fieldVehicleId] as String?,
      licenseNumber: d['licenseNumber'] as String?,
      approvalStatus: d[FirebaseConstants.fieldApprovalStatus] as String? ?? 'pending',
    );
  }

  UserRole _parseRole(String role) {
    switch (role) {
      case 'driver':
        return UserRole.driver;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.passenger;
    }
  }
}
