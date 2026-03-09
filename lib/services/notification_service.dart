import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service for push notifications (FCM) and local notifications.
///
/// Handles:
/// 1. FCM token management (for server-side push)
/// 2. Foreground notification display (local notifications)
/// 3. Proximity alert notifications
class NotificationService {
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  NotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin();

  // ── Android notification channel ──
  static const AndroidNotificationChannel _busAlertChannel =
      AndroidNotificationChannel(
    'bus_alerts',
    'Bus Alerts',
    description: 'Proximity alerts when buses are nearby',
    importance: Importance.high,
  );

  static const AndroidNotificationChannel _tripChannel =
      AndroidNotificationChannel(
    'trip_updates',
    'Trip Updates',
    description: 'Updates about active trips',
    importance: Importance.defaultImportance,
  );

  static const AndroidNotificationChannel _loginChannel =
      AndroidNotificationChannel(
    'login_alerts',
    'Login Alerts',
    description: 'Notifications when you log in',
    importance: Importance.high,
  );

  // ── Initialize ──────────────────────────────────────────────

  /// Call once at app startup to set up notification channels and permissions.
  Future<void> initialize() async {
    try {
      // Request permission (iOS + Android 13+)
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Initialize local notifications
      const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initSettings =
          InitializationSettings(android: androidInit, iOS: iosInit);

      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create Android notification channels
      if (Platform.isAndroid) {
        final androidPlugin =
            _localNotifications.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(_busAlertChannel);
        await androidPlugin?.createNotificationChannel(_tripChannel);
        await androidPlugin?.createNotificationChannel(_loginChannel);
      }

      // Listen for foreground FCM messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    } catch (e) {
      // Notification setup is non-critical; log but don't crash
      debugPrint('NotificationService.initialize failed: $e');
    }
  }

  // ── FCM Token ───────────────────────────────────────────────

  /// Get the current FCM token (save to Firestore user doc for server push).
  Future<String?> getToken() => _messaging.getToken();

  /// Stream of token refreshes.
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  // ── Show Local Notification ─────────────────────────────────

  /// Display a proximity alert notification.
  Future<void> showBusAlert({
    required String title,
    required String body,
    String? payload,
  }) {
    return _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _busAlertChannel.id,
          _busAlertChannel.name,
          channelDescription: _busAlertChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  /// Display a trip update notification (for driver).
  Future<void> showTripNotification({
    required String title,
    required String body,
  }) {
    return _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _tripChannel.id,
          _tripChannel.name,
          channelDescription: _tripChannel.description,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@drawable/ic_notification',
        ),
      ),
    );
  }

  /// Display a login confirmation notification.
  Future<void> showLoginNotification({
    required String title,
    required String body,
  }) {
    return _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _loginChannel.id,
          _loginChannel.name,
          channelDescription: _loginChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // ── Handlers ────────────────────────────────────────────────

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    showBusAlert(
      title: notification.title ?? 'Bus Tracker',
      body: notification.body ?? '',
      payload: message.data['vehicleId'],
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Future: navigate to specific bus tracking page
    // The payload contains the vehicleId
  }
}
