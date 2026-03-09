import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:bustracker/core/errors/app_exception.dart';

/// Thin wrapper around [Geolocator] for GPS access.
///
/// Provides permission management, current position, and
/// a position stream for real-time tracking.
class LocationService {
  // ── Permission Handling ─────────────────────────────────────

  /// Ensure location services are enabled and permission is granted.
  /// Throws [LocationException] on failure.
  Future<void> ensurePermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException.serviceDisabled();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationException.permissionDenied();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationException.permissionDeniedForever();
    }
  }

  /// Check if location permission is currently granted (non-throwing).
  Future<bool> hasPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;
      final perm = await Geolocator.checkPermission();
      return perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  // ── Current Position ────────────────────────────────────────

  /// Get current GPS position (one-shot).
  Future<Position> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    await ensurePermission();
    return Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(accuracy: accuracy),
    );
  }

  // ── Position Stream (for driver trip tracking) ──────────────

  /// Returns a continuous GPS stream.
  ///
  /// [intervalMs] — desired update interval in milliseconds.
  /// [distanceFilter] — minimum distance (meters) before next update fires.
  Stream<Position> getPositionStream({
    int intervalMs = 3000,
    double distanceFilter = 10.0,
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter.toInt(),
        intervalDuration: Duration(milliseconds: intervalMs),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Bus Tracker',
          notificationText: 'Tracking your trip in the background',
          enableWakeLock: true,
        ),
      ),
    );
  }

  // ── Distance Calculation ────────────────────────────────────

  /// Calculate distance in meters between two coordinates.
  double distanceBetween(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }
}
