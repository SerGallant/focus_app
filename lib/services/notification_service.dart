import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    // Web doesn't support flutter_local_notifications; skip cleanly.
    if (kIsWeb) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );
    final initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _plugin.initialize(initSettings);

    // Android 13+ runtime permission (no dart:io — use defaultTargetPlatform).
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidSpecific = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidSpecific?.requestNotificationsPermission();
    }

    _initialized = true;
  }

  Future<void> showSessionComplete({
    required String roomTitle,
    required int tokens,
  }) async {
    // On web (or if init didn't run), just do nothing.
    if (kIsWeb || !_initialized) return;

    const android = AndroidNotificationDetails(
      'focus', 'Focus',
      channelDescription: 'Focus session notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails();
    const details = NotificationDetails(android: android, iOS: ios);

    await _plugin.show(
      0,
      'Session complete',
      'Nice work in $roomTitle! +$tokens tokens earned.',
      details,
    );
  }
}
