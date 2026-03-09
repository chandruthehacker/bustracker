/// Firebase collection names & RTDB paths — single source of truth
class FirebaseConstants {
  FirebaseConstants._();

  // ── Firestore Collections ──
  static const String usersCollection = 'users';
  static const String vehiclesCollection = 'vehicles';
  static const String routesCollection = 'routes';
  static const String tripsCollection = 'trips';
  static const String adminQueueCollection = 'adminQueue';

  // ── Firestore Subcollections ──
  static const String alertsSubcollection = 'alerts';

  // ── Realtime Database Paths ──
  static const String liveLocationsPath = 'liveLocations';

  // ── Firestore Field Names ──
  static const String fieldUid = 'uid';
  static const String fieldEmail = 'email';
  static const String fieldRole = 'role';
  static const String fieldIsActive = 'isActive';
  static const String fieldIsBanned = 'isBanned';
  static const String fieldDriverId = 'driverId';
  static const String fieldVehicleId = 'vehicleId';
  static const String fieldGeohash = 'geohash';
  static const String fieldStatus = 'status';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldApprovalStatus = 'approvalStatus';
  static const String fieldCurrentTripId = 'currentTripId';
  static const String fieldCurrentRouteId = 'currentRouteId';
  static const String fieldBusType = 'busType';
  static const String fieldBusName = 'busName';
  static const String fieldBusNumber = 'busNumber';
  static const String fieldFcmToken = 'fcmToken';
}
