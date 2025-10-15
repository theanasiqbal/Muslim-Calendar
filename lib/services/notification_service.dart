// file: lib/services/notification_service.dart
import 'dart:io';
import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  NotificationService._privateConstructor();
  static final NotificationService instance =
      NotificationService._privateConstructor();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// If [requestPermissionsOnInit] is false, the init will NOT prompt the user for permissions.
  /// This is necessary for background/headless initialization.
  Future<void> init({bool requestPermissionsOnInit = true}) async {
    // Initialize timezones (safe to call multiple times)
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    final iosInit = DarwinInitializationSettings(
      requestSoundPermission: requestPermissionsOnInit,
      requestBadgePermission: requestPermissionsOnInit,
      requestAlertPermission: requestPermissionsOnInit,
    );

    final settings = InitializationSettings(android: androidInit, iOS: iosInit);

    await flutterLocalNotificationsPlugin.initialize(settings);

    // Only request OS permissions when running in foreground / first run
    if (requestPermissionsOnInit) {
      await _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    try {
      if (Platform.isIOS) {
        await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }

      if (Platform.isAndroid) {
        if (await Permission.notification.isDenied) {
          final status = await Permission.notification.request();
          log("📢 Notification permission status: $status");
        }

        if (await Permission.scheduleExactAlarm.isDenied) {
          final status = await Permission.scheduleExactAlarm.request();
          log("⏰ Exact alarm permission status: $status");
        }
      }
    } catch (e) {
      log("⚠️ _requestPermissions error: $e");
    }
  }

  /// Schedule a notification at a specific time
  /// [repeatDaily] - if true, repeats daily at the same time
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    bool repeatDaily = false,
  }) async {
    try {
      log("📅 Scheduling notification #$id for $scheduledDate (repeat: $repeatDaily)");
      log("📋 Title: $title, Body: $body");

      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_channel',
            'Prayer Notifications',
            channelDescription: 'Notifications for daily prayer times',
            importance: Importance.max,
            priority: Priority.high,
            icon: 'ic_notification',
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        // Only repeat daily if explicitly requested
        matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
      );

      log("✅ Notification #$id scheduled successfully");
    } catch (e) {
      log("❌ Error scheduling notification #$id: $e");
    }
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
    log("🗑️ Notification #$id cancelled");
  }

  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
    log("🗑️ All notifications cancelled");
  }

  Future<void> createNotificationChannel() async {
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'prayer_channel',
        'Prayer Notifications',
        description: 'Notifications for daily prayer times',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
      log("✅ Notification channel created");
    }
  }

  Future<void> showTestNotification() async {
    await flutterLocalNotificationsPlugin.show(
      999,
      'Test Notification',
      'If you see this, notifications are working!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'prayer_channel',
          'Prayer Notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
    log("✅ Test notification sent");
  }

  /// Get list of pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      final pending =
          await flutterLocalNotificationsPlugin.pendingNotificationRequests();
      log("📋 Pending notifications: ${pending.length}");
      return pending;
    } catch (e) {
      log("❌ Error getting pending notifications: $e");
      return [];
    }
  }

  /// Check notification permissions
  Future<bool> areNotificationsEnabled() async {
    try {
      if (Platform.isAndroid) {
        return await Permission.notification.isGranted;
      } else if (Platform.isIOS) {
        final result = await flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
        return result ?? false;
      }
      return false;
    } catch (e) {
      log("❌ Error checking notification permissions: $e");
      return false;
    }
  }
}
