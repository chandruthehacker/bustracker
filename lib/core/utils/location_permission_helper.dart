import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bustracker/core/theme/app_theme.dart';

/// Reusable location permission helper.
///
/// Call [checkAndRequestLocationPermission] before any map or GPS usage.
/// Call [requestLocationOnLogin] silently on login screens.
class LocationPermissionHelper {
  LocationPermissionHelper._();

  /// Silently request location permission (used on login).
  /// Does NOT show a dialog — just requests if not granted yet.
  static Future<bool> requestLocationOnLogin() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {
      return false;
    }
  }

  /// Check + request location permission with UI prompts.
  ///
  /// Returns `true` if permission is granted and services are enabled.
  /// Shows appropriate dialogs when permission is denied or services are off.
  static Future<bool> checkAndRequestLocationPermission(
      BuildContext context) async {
    // 1. Check if location services are enabled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!context.mounted) return false;
      final openSettings = await _showLocationDialog(
        context,
        title: 'Location Services Disabled',
        message:
            'Location services are turned off. Please enable them in your device settings to use map features.',
        actionLabel: 'Open Settings',
        icon: Icons.location_off,
      );
      if (openSettings == true) {
        await Geolocator.openLocationSettings();
      }
      return false;
    }

    // 2. Check current permission status
    var permission = await Geolocator.checkPermission();

    // 3. If denied, request
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // 4. Still denied — show dialog
    if (permission == LocationPermission.denied) {
      if (!context.mounted) return false;
      await _showLocationDialog(
        context,
        title: 'Location Permission Required',
        message:
            'BusTracker needs location access to show your position on the map and provide navigation features.',
        actionLabel: 'Try Again',
        icon: Icons.location_disabled,
      );
      return false;
    }

    // 5. Permanently denied — direct to app settings
    if (permission == LocationPermission.deniedForever) {
      if (!context.mounted) return false;
      final openSettings = await _showLocationDialog(
        context,
        title: 'Location Permission Denied',
        message:
            'Location permission has been permanently denied. Please enable it in app settings to use map features.',
        actionLabel: 'Open App Settings',
        icon: Icons.location_disabled,
      );
      if (openSettings == true) {
        await Geolocator.openAppSettings();
      }
      return false;
    }

    return true;
  }

  /// Shows a styled location permission dialog.
  static Future<bool?> _showLocationDialog(
    BuildContext context, {
    required String title,
    required String message,
    required String actionLabel,
    required IconData icon,
  }) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
              color: primaryColor.withValues(alpha: 0.2)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.warningOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  Icon(icon, color: AppTheme.warningOrange, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              backgroundColor: primaryColor.withValues(alpha: 0.15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(actionLabel,
                style: TextStyle(color: primaryColor)),
          ),
        ],
      ),
    );
  }
}
