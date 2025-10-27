
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class HijriNotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {

    tz.initializeTimeZones();


    await Permission.notification.request();


    const androidSettings = AndroidInitializationSettings('@mipmap/launcher_icon');


    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);


    await scheduleDailyNotification();
  }


  static Future<void> scheduleDailyNotification() async {

    await _notifications.cancelAll();


    final now = DateTime.now();


    var scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      7, // 7 AM
      0, // 0 minutes
      0, // 0 seconds
    );


    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }


    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);


    final content = _getNotificationContent();


    const androidDetails = AndroidNotificationDetails(
      'daily_hijri_channel',
      'Daily Hijri Calendar',
      channelDescription: 'Daily Hijri date notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );


    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );


    await _notifications.zonedSchedule(
      0, // notification id
      content['title']!,
      content['body']!,
      tzScheduledDate,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,

      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily at same time
    );
  }


  static Map<String, String> _getNotificationContent() {
    final now = DateTime.now();
    final hijriDate = HijriCalendar.now();


    final isFriday = now.weekday == DateTime.friday;

    String title;
    String body;

    if (isFriday) {
      title = "🕌 It's Jummah";
      body = "🕌 It's Jummah — ${hijriDate.hDay} ${hijriDate.getLongMonthName()} ${hijriDate.hYear} AH.\nMay your Friday be filled with blessings and barakah.";
    } else {
      title = "DAILY";
      body = "🌙 Today is ${hijriDate.hDay} ${hijriDate.getLongMonthName()} ${hijriDate.hYear} AH.\nMay your day begin with peace and barakah.";
    }

    return {
      'title': title,
      'body': body,
    };
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Show immediate test notification
  static Future<void> showTestNotification() async {
    final content = _getNotificationContent();

    const androidDetails = AndroidNotificationDetails(
      'daily_hijri_channel',
      'Daily Hijri Calendar',
      channelDescription: 'Daily Hijri date notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999,
      content['title']!,
      content['body']!,
      platformDetails,
    );
  }
}

