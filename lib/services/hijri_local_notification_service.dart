import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:hijri/hijri_calendar.dart';
import 'package:permission_handler/permission_handler.dart';

import '../utils/helpers/app_translation.dart';
import '../utils/helpers/user_preference.dart';

class HijriNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // Initialize the notification service
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/launcher_icon');

    // Enhanced iOS settings for background notifications
    const DarwinInitializationSettings iosSettings =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );

    // Request permissions
    await _requestPermissions();

    // Create notification channel for Android
    await _createNotificationChannel();

    // Request iOS-specific permissions
    await _requestIOSPermissions();
  }

  static Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // For Android 13+ (API 33+)
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  // Add iOS-specific permission request
  static Future<void> _requestIOSPermissions() async {
    final bool? result = await _notifications
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
      critical: true,
    );

    print('iOS Notification Permission: $result');
  }

  static Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'daily_hijri_channel',
      'Daily Hijri Calendar',
      description: 'Daily Hijri calendar notifications at 7 AM',
      importance: Importance.high,
      playSound: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  // Schedule daily notification at 7 AM
  static Future<void> scheduleDailyNotification() async {
    // Cancel any existing notifications first
    await _notifications.cancelAll();

    // Get the next 7 AM
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      now.hour, // 7 AM
      now.minute + 1,
      0,
    );

    // If 7 AM has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Get Hijri date for the scheduled date
    final hijriDate = HijriCalendar.fromDate(scheduledDate);
    final notification = _buildNotificationContent(hijriDate);

    await _notifications.zonedSchedule(
      0, // Notification ID
      notification['title']!,
      notification['body']!,
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_hijri_channel',
          'Daily Hijri Calendar',
          channelDescription: 'Daily Hijri calendar notifications at 7 AM',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: 'default',
          badgeNumber: 1,
          threadIdentifier: 'daily_hijri',
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,

      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );
  }

  // Build notification content based on Hijri date
  static Map<String, String> _buildNotificationContent(
      HijriCalendar hijriDate) {
    final dayOfWeek = DateTime(
      hijriDate.hYear,
      hijriDate.hMonth,
      hijriDate.hDay,
    ).weekday;

    final isFriday = dayOfWeek == DateTime.friday;
    final hijriMonthName = hijriDate.getLongMonthName();
    final hijriDay = hijriDate.hDay;
    final hijriYear = hijriDate.hYear;

    final language = UserPreferencesUtils.getLanguage ?? 'English';
    final localeString = getLocaleString(language);

    // Get translations directly from AppTranslation
    final translations =
        AppTranslation().keys[localeString] ?? AppTranslation().keys['en_US']!;

    if (isFriday) {
      String title = translations['jummahNotificationTitle'] ??
          '🕌 It\'s Jummah — @day @month @year AH.';
      String body = translations['jummahNotificationBody'] ??
          'May your Friday be filled with blessings and barakah.';

      // Replace placeholders
      title = title
          .replaceAll('@day', hijriDay.toString())
          .replaceAll('@month', hijriMonthName)
          .replaceAll('@year', hijriYear.toString());

      return {
        'title': title,
        'body': body,
      };
    } else {
      String title = translations['dailyNotificationTitle'] ??
          '🌙 Today is @day @month @year AH.';
      String body = translations['dailyNotificationBody'] ??
          'May your day begin with peace and barakah.';

      // Replace placeholders
      title = title
          .replaceAll('@day', hijriDay.toString())
          .replaceAll('@month', hijriMonthName)
          .replaceAll('@year', hijriYear.toString());

      return {
        'title': title,
        'body': body,
      };
    }
  }

  // Show immediate notification (for testing)
  static Future<void> showTestNotification() async {
    final hijriDate = HijriCalendar.now();
    final notification = _buildNotificationContent(hijriDate);

    await _notifications.show(
      999, // Test notification ID
      notification['title']!,
      notification['body']!,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_hijri_channel',
          'Daily Hijri Calendar',
          channelDescription: 'Daily Hijri calendar notifications at 7 AM',
          importance: Importance.high,
          icon: '@mipmap/launcher_icon',
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Check if notifications are scheduled
  static Future<bool> areNotificationsScheduled() async {
    final pendingNotifications =
    await _notifications.pendingNotificationRequests();
    return pendingNotifications.isNotEmpty;
  }
}

String getLocaleString(String language) {
  switch (language) {
    case 'Malaysian':
      return 'ms_MY';
    case 'Indonesian':
      return 'id_ID';
    default:
      return 'en_US';
  }
}