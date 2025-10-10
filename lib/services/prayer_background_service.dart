// file: lib/services/prayer_background_service.dart
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../utils/helpers/user_preference.dart';
import '../models/prayers/prayerTimingsResponse.dart';
import 'notification_service.dart';

class PrayerBackgroundService {
  static final PrayerBackgroundService _instance =
      PrayerBackgroundService._internal();
  factory PrayerBackgroundService() => _instance;
  PrayerBackgroundService._internal();

  final Dio _dio = Dio();
  final _storage = GetStorage();

  static const String _cacheKey = 'cached_prayer_times_2weeks';
  static const String _lastCacheUpdateKey = 'last_cache_update';

  /// Cache 2 weeks of prayer times and schedule all notifications
  Future<void> cacheTwoWeeksPrayerTimes({
    required double lat,
    required double lng,
  }) async {
    try {
      log("📅 Starting to cache 2 weeks of prayer times...");

      final now = DateTime.now();
      final List<Map<String, dynamic>> cachedData = [];

      // Get user preferences
      final schoolOfPractise = UserPreferencesUtils.schoolOfPractise ?? '1';
      final conventionId = UserPreferencesUtils.conventionId ?? '1';
      final adjustments = _getPrayerTimeAdjustments();

      // Cancel all existing notifications first
      await NotificationService.instance.cancelAllNotifications();
      log("🗑️ Cleared all existing notifications");

      // Fetch prayer times for 14 days
      for (int dayOffset = 0; dayOffset < 14; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        final timestamp = targetDate.millisecondsSinceEpoch ~/ 1000;

        final url = 'http://api.aladhan.com/v1/timings/$timestamp?'
            'latitude=$lat&'
            'longitude=$lng&'
            'method=$conventionId&'
            'asr=$schoolOfPractise&'
            'school=$schoolOfPractise&'
            'tune=0,${adjustments[0]},${adjustments[1]},${adjustments[2]},${adjustments[3]},${adjustments[4]},0,${adjustments[5]},0';

        try {
          final response = await _dio.get(url);

          if (response.statusCode == 200) {
            final data = PrayerTimingsResponse.fromJson(response.data);
            final timings = data.data.timings;

            // Store prayer times for this day
            final dayData = {
              'date': targetDate.toIso8601String(),
              'fajr': timings.fajr,
              'sunrise': timings.sunrise,
              'dhuhr': timings.dhuhr,
              'asr': timings.asr,
              'maghrib': timings.maghrib,
              'isha': timings.isha,
            };

            cachedData.add(dayData);

            // Schedule notifications for this day
            await _scheduleNotificationsForDay(targetDate, timings, dayOffset);

            log("✅ Day $dayOffset cached and scheduled: ${DateFormat('yyyy-MM-dd').format(targetDate)}");
          }
        } catch (e) {
          log("❌ Error fetching day $dayOffset: $e");
        }

        // Small delay to avoid rate limiting
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Save cached data
      await _storage.write(_cacheKey, cachedData);
      await _storage.write(
          _lastCacheUpdateKey, DateTime.now().toIso8601String());

      log("✅ Successfully cached ${cachedData.length} days of prayer times");
      log("✅ All notifications scheduled for 2 weeks");
    } catch (e) {
      log("❌ Error caching 2 weeks of prayer times: $e");
    }
  }

  /// Schedule notifications for a specific day
  Future<void> _scheduleNotificationsForDay(
    DateTime targetDate,
    Timings timings,
    int dayOffset,
  ) async {
    try {
      final prayers = [
        {'name': 'Fajr', 'time': timings.fajr, 'id': dayOffset * 10 + 0},
        // Skip Sunrise as it's not a prayer time
        {'name': 'Dhuhr', 'time': timings.dhuhr, 'id': dayOffset * 10 + 2},
        {'name': 'Asr', 'time': timings.asr, 'id': dayOffset * 10 + 3},
        {'name': 'Maghrib', 'time': timings.maghrib, 'id': dayOffset * 10 + 4},
        {'name': 'Isha', 'time': timings.isha, 'id': dayOffset * 10 + 5},
      ];

      for (var prayer in prayers) {
        final prayerTime = _parseTimeForDate(
          prayer['time'] as String,
          targetDate,
        );

        // Only schedule if prayer time is in the future
        if (prayerTime.isAfter(DateTime.now())) {
          final tzTime = tz.TZDateTime.from(prayerTime, tz.local);

          await NotificationService.instance.scheduleNotification(
            id: prayer['id'] as int,
            title: "Prayer Time - ${prayer['name']}",
            body: "It's time for ${prayer['name']} prayer 🕌",
            scheduledDate: tzTime,
            repeatDaily:
                false, // Don't repeat, we schedule each day individually
          );

          log("📅 Scheduled ${prayer['name']} for ${DateFormat('yyyy-MM-dd HH:mm').format(prayerTime)}");
        }
      }
    } catch (e) {
      log("❌ Error scheduling notifications for day: $e");
    }
  }

  /// Parse time string and combine with target date
  DateTime _parseTimeForDate(String time, DateTime targetDate) {
    try {
      // Remove any timezone info or extra characters
      final cleanTime = time.split(' ')[0];
      final parts = cleanTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      return DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        hour,
        minute,
      );
    } catch (e) {
      log("❌ Error parsing time '$time': $e");
      return targetDate;
    }
  }

  /// Get prayer time adjustments from storage
  List<int> _getPrayerTimeAdjustments() {
    final savedAdjustments = _storage.read('prayer_time_adjustments');

    if (savedAdjustments == null) {
      return [0, 0, 0, 0, 0, 0];
    }

    if (savedAdjustments is List<int>) {
      return _ensureSixValues(savedAdjustments);
    } else if (savedAdjustments is List<dynamic>) {
      try {
        final intList = savedAdjustments
            .map((item) => int.tryParse(item.toString()) ?? 0)
            .toList();
        return _ensureSixValues(intList);
      } catch (e) {
        return [0, 0, 0, 0, 0, 0];
      }
    }

    return [0, 0, 0, 0, 0, 0];
  }

  /// Ensure adjustments list has exactly 6 values
  List<int> _ensureSixValues(List<int> adjustments) {
    if (adjustments.length < 6) {
      return List<int>.from(adjustments)
        ..addAll(List.filled(6 - adjustments.length, 0));
    } else if (adjustments.length > 6) {
      return adjustments.sublist(0, 6);
    }
    return adjustments;
  }

  /// Check if cache needs refresh (older than 7 days or doesn't exist)
  Future<bool> needsCacheRefresh() async {
    try {
      final lastUpdate = _storage.read(_lastCacheUpdateKey);
      if (lastUpdate == null) return true;

      final lastUpdateDate = DateTime.parse(lastUpdate);
      final daysSinceUpdate = DateTime.now().difference(lastUpdateDate).inDays;

      return daysSinceUpdate >= 7;
    } catch (e) {
      return true;
    }
  }

  /// Get cached prayer times for a specific date
  Map<String, dynamic>? getCachedPrayerTimes(DateTime date) {
    try {
      final cachedData = _storage.read(_cacheKey);
      if (cachedData == null) return null;

      final List<Map<String, dynamic>> prayers =
          List<Map<String, dynamic>>.from(
        (cachedData as List).map((item) => Map<String, dynamic>.from(item)),
      );

      final targetDateStr = DateFormat('yyyy-MM-dd').format(date);

      for (var dayData in prayers) {
        final cachedDateStr = DateFormat('yyyy-MM-dd').format(
          DateTime.parse(dayData['date']),
        );

        if (cachedDateStr == targetDateStr) {
          return dayData;
        }
      }

      return null;
    } catch (e) {
      log("❌ Error getting cached prayer times: $e");
      return null;
    }
  }

  /// Ensure week is cached and scheduled (for backward compatibility)
  Future<void> ensureWeekCachedAndScheduled({
    required double lat,
    required double lng,
  }) async {
    // Just call the 2-week caching method
    await cacheTwoWeeksPrayerTimes(lat: lat, lng: lng);
  }

  /// Clear all cached data and notifications
  Future<void> clearCache() async {
    try {
      await _storage.remove(_cacheKey);
      await _storage.remove(_lastCacheUpdateKey);
      await NotificationService.instance.cancelAllNotifications();
      log("✅ Cache and notifications cleared");
    } catch (e) {
      log("❌ Error clearing cache: $e");
    }
  }
}
