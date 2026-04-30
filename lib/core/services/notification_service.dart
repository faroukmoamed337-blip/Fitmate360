import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';

final _log = Logger();

/// Top-level handler for background FCM messages (must be top-level function).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  _log.d('Background FCM: ${message.messageId}');
}

/// Abstracts Firebase Cloud Messaging + local notifications.
///
/// Call [init] once in [main] AFTER Firebase.initializeApp().
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  // ── Android channel ───────────────────────────────────────────────────────────
  static const _androidChannel = AndroidNotificationChannel(
    'fitmate360_channel',
    'FitMate360 Notifications',
    description: 'Workout reminders and fitness updates',
    importance: Importance.high,
  );

  // ── Init ──────────────────────────────────────────────────────────────────────
  Future<void> init() async {
    // 1. Request permissions
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Create Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // 3. Initialize local notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // 4. Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 5. Foreground message handler
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // 6. Opened-from-notification handler
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // 7. Get & log FCM token
    final token = await _fcm.getToken();
    _log.i('FCM Token: $token');
  }

  // ── Handlers ──────────────────────────────────────────────────────────────────
  Future<void> _onForegroundMessage(RemoteMessage message) async {
    _log.d('Foreground FCM: ${message.data}');
    await showLocalNotification(
      id: message.hashCode,
      title: message.notification?.title ?? 'FitMate360',
      body: message.notification?.body ?? '',
    );
  }

  void _onMessageOpenedApp(RemoteMessage message) {
    _log.d('Opened from notification: ${message.data}');
    // Navigate based on message.data['route'] if needed
  }

  void _onNotificationTap(NotificationResponse response) {
    _log.d('Local notification tapped: ${response.payload}');
    // Handle deep-link navigation
  }

  // ── Public API ────────────────────────────────────────────────────────────────
  /// Show a local notification immediately.
  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await _localNotifications.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: payload,
    );
  }

  /// Schedule a local notification at a specific time.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      // Use TZDateTime in production for timezone handling
      _toTZDateTime(scheduledDate),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Cancel a scheduled notification by ID.
  Future<void> cancelNotification(int id) =>
      _localNotifications.cancel(id);

  /// Cancel all notifications.
  Future<void> cancelAll() => _localNotifications.cancelAll();

  /// Get the current FCM device token.
  Future<String?> getToken() => _fcm.getToken();

  // ── Helpers ───────────────────────────────────────────────────────────────────
  dynamic _toTZDateTime(DateTime dt) {
    // In a real app, use timezone package:
    // return tz.TZDateTime.from(dt, tz.local);
    return dt;
  }
}
