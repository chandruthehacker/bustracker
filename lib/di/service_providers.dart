import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bustracker/services/location_service.dart';
import 'package:bustracker/services/firestore_service.dart';
import 'package:bustracker/services/realtime_db_service.dart';
import 'package:bustracker/services/notification_service.dart';

/// ── Service Providers ────────────────────────────────────────────────────
///
/// Single source of truth for all service instances.
/// Override these in tests with mock implementations.

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final realtimeDbServiceProvider = Provider<RealtimeDbService>((ref) {
  return RealtimeDbService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
