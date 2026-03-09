import 'dart:math';

/// Geo-location utility functions.
///
/// Provides geohash encoding, Haversine distance calculation,
/// and helper methods for geo-based queries.
class GeoUtils {
  GeoUtils._();

  static const double _earthRadiusKm = 6371.0;

  // ── Haversine Distance (km) ──────────────────────────────────

  /// Calculate the distance between two points in **kilometers**
  /// using the Haversine formula.
  static double haversineDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  /// Calculate distance in **meters**.
  static double haversineDistanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return haversineDistanceKm(lat1, lon1, lat2, lon2) * 1000;
  }

  static double _toRad(double deg) => deg * pi / 180.0;

  // ── Geohash Encoding ─────────────────────────────────────────

  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Encode a latitude/longitude pair into a geohash string.
  ///
  /// Default [precision] is 9 which gives ~5m accuracy.
  /// Use precision 7 (~150m) or 5 (~5km) for coarser queries.
  static String encodeGeohash(
    double latitude,
    double longitude, {
    int precision = 9,
  }) {
    double latMin = -90.0, latMax = 90.0;
    double lonMin = -180.0, lonMax = 180.0;

    final buffer = StringBuffer();
    bool isLon = true;
    int bit = 0;
    int ch = 0;

    while (buffer.length < precision) {
      final mid = isLon ? (lonMin + lonMax) / 2 : (latMin + latMax) / 2;

      if (isLon) {
        if (longitude >= mid) {
          ch |= (1 << (4 - bit));
          lonMin = mid;
        } else {
          lonMax = mid;
        }
      } else {
        if (latitude >= mid) {
          ch |= (1 << (4 - bit));
          latMin = mid;
        } else {
          latMax = mid;
        }
      }

      isLon = !isLon;
      bit++;

      if (bit == 5) {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }

    return buffer.toString();
  }

  /// Check if a coordinate pair is within a radius (km) of a center point.
  static bool isWithinRadius(
    double centerLat,
    double centerLon,
    double pointLat,
    double pointLon,
    double radiusKm,
  ) {
    return haversineDistanceKm(centerLat, centerLon, pointLat, pointLon) <=
        radiusKm;
  }

  /// Format distance for display.
  /// Returns "500 m" for < 1km, "2.3 km" for >= 1km.
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1.0) {
      return '${(distanceKm * 1000).round()} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  /// Estimate travel time string from distance (km) and average speed (km/h).
  static String estimateEta(double distanceKm, {double avgSpeedKmh = 30.0}) {
    final minutes = (distanceKm / avgSpeedKmh * 60).round();
    if (minutes < 1) return 'Arriving';
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}h ${mins}m';
  }
}
