// prayer_times_cache.dart
import 'package:hive/hive.dart';

part 'prayer_times_cache.g.dart';

@HiveType(typeId: 0)
class PrayerTimesCache extends HiveObject {
  @HiveField(0)
  final String monthKey;

  @HiveField(1)
  final Map<String, DayPrayerTimes> dailyTimes;

  @HiveField(2)
  final DateTime fetchedAt;

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  final int conventionId;

  @HiveField(6)
  final int schoolOfPractise;

  PrayerTimesCache({
    required this.monthKey,
    required this.dailyTimes,
    required this.fetchedAt,
    required this.latitude,
    required this.longitude,
    required this.conventionId,
    required this.schoolOfPractise,
  });
}

@HiveType(typeId: 1)
class DayPrayerTimes extends HiveObject {
  // Store times WITHOUT adjustments (base times from API)
  @HiveField(0)
  final String fajr;

  @HiveField(1)
  final String sunrise;

  @HiveField(2)
  final String dhuhr;

  @HiveField(3)
  final String asr;

  @HiveField(4)
  final String maghrib;

  @HiveField(5)
  final String isha;

  @HiveField(6)
  final String hijriDay;

  @HiveField(7)
  final String hijriMonth;

  @HiveField(8)
  final String hijriYear;

  @HiveField(9)
  final String gregorianDay;

  @HiveField(10)
  final String gregorianMonth;

  @HiveField(11)
  final String gregorianYear;

  DayPrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.gregorianDay,
    required this.gregorianMonth,
    required this.gregorianYear,
  });

  // Helper method to get adjusted times
  Map<String, String> getAdjustedTimes(List<int> adjustments) {
    return {
      'fajr': _adjustTime(fajr, adjustments[0]),
      'sunrise': _adjustTime(sunrise, adjustments[1]),
      'dhuhr': _adjustTime(dhuhr, adjustments[2]),
      'asr': _adjustTime(asr, adjustments[3]),
      'maghrib': _adjustTime(maghrib, adjustments[4]),
      'isha': _adjustTime(isha, adjustments[5]),
    };
  }

  String _adjustTime(String time, int minutes) {
    if (minutes == 0) return time;

    // Parse time (format: "HH:mm" or "HH:mm (TIMEZONE)")
    final timeOnly = time.split(' ').first;
    final parts = timeOnly.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Create DateTime for today with the prayer time
    final now = DateTime.now();
    var prayerTime = DateTime(now.year, now.month, now.day, hour, minute);

    // Add adjustment
    prayerTime = prayerTime.add(Duration(minutes: minutes));

    // Return in same format
    return '${prayerTime.hour.toString().padLeft(2, '0')}:${prayerTime.minute.toString().padLeft(2, '0')}';
  }
}
