/// App-wide constants — radius defaults, intervals, limits
class AppConstants {
  AppConstants._();

  // ── GPS & Tracking ──
  static const double defaultSearchRadiusKm = 5.0;
  static const double minSearchRadiusKm = 1.0;
  static const double maxSearchRadiusKm = 50.0;

  /// Minimum distance (meters) from route start for driver to begin trip
  static const double tripStartProximityMeters = 200.0;

  /// GPS update interval during active trip (milliseconds)
  static const int gpsUpdateIntervalMs = 3000;

  /// Firestore geohash update throttle (seconds) — don't update geohash every GPS tick
  static const int geohashUpdateThrottleSec = 30;

  /// Maximum nearby buses to display on map at once
  static const int maxVisibleMarkers = 50;

  // ── Alert System ──
  static const double defaultAlertRadiusKm = 2.0;
  static const double minAlertRadiusKm = 0.5;
  static const double maxAlertRadiusKm = 50.0;

  // ── Pagination ──
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // ── Bus Types ──
  static const List<String> busTypes = [
    'government',
    'tourist',
    'private',
    'school',
    'college',
    'staff',
    'others',
  ];

  /// Display-friendly bus type labels
  static const Map<String, String> busTypeLabels = {
    'government': 'Government Public Transport',
    'tourist': 'Tourist Bus',
    'private': 'Private Transport',
    'school': 'School Bus',
    'college': 'College Bus',
    'staff': 'Staff Bus',
    'others': 'Others',
  };

  // ── Government bus name options (for dropdown) ──
  static const List<String> governmentBusNames = [
    'KSRTC',
    'BMTC',
    'MTC',
    'APSRTC',
    'TSRTC',
    'MSRTC',
    'GSRTC',
    'UPSRTC',
    'RSRTC',
    'DTC',
    'PRTC',
    'HRTC',
    'OSRTC',
    'WBTC',
    'ASTC',
    'SETC',
    'Others',
  ];

  // ── Approval Statuses ──
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  // ── Trip Statuses ──
  static const String tripActive = 'active';
  static const String tripPaused = 'paused';
  static const String tripCompleted = 'completed';

  // ── Demo Credentials ──
  static const String demoPassengerEmail = 'passenger@bustracker.com';
  static const String demoDriverEmail = 'driver@bustracker.com';
  static const String demoAdminEmail = 'admin@bustracker.com';
  static const String demoPassword = 'demo123!';

  // ── Auto Trip Completion ──
  /// Distance (meters) from route end to auto-complete a trip
  static const double tripEndProximityMeters = 200.0;

  // ── Indian States for Location Hierarchy ──
  static const List<String> indianStates = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Delhi',
    'Jammu & Kashmir',
    'Ladakh',
    'Puducherry',
    'Chandigarh',
  ];

  /// Alert trigger types
  static const String alertTriggerDistance = 'distance';
  static const String alertTriggerTime = 'time';
}
