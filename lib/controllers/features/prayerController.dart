import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:developer';

import '../../models/prayers/prayerTimingsResponse.dart';
import '../../utils/helpers/location_Helper.dart';

class PrayerController extends GetxController {
  final RxList<Map<String, String>> prayerTimes = <Map<String, String>>[].obs;
  final RxString nextPrayerInfo = ''.obs;
  final RxString locationName = ''.obs;
  final RxBool isLoading = true.obs;

  final Dio _dio = Dio();

  /// Store next prayer info
  final RxString nextPrayerName = ''.obs;
  final Rxn<DateTime> nextPrayerDateTime = Rxn<DateTime>();
  final RxString remainingTime = ''.obs;

  Timer? _timer; // ✅ for auto update

  @override
  void onInit() {
    super.onInit();
    initPrayerData();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> initPrayerData() async {
    try {
      isLoading.value = true;

      final position = await LocationService.getCurrentPosition();
      if (position == null) {
        isLoading.value = false;
        return;
      }

      final city = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      locationName.value = city;

      await fetchPrayerTimes(position.latitude, position.longitude);
    } catch (e) {
      log("Init Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPrayerTimes(double lat, double lng) async {
    try {
      final now = DateTime.now();
      final date =
          "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
      final url =
          "https://api.aladhan.com/v1/timings/$date?latitude=$lat&longitude=$lng&method=1&school=1";

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = PrayerTimingsResponse.fromJson(response.data);
        final timings = data.data.timings;

        String _format(String time) {
          final parsed = _parseTime(time);
          return DateFormat('hh:mm a').format(parsed);
        }

        final times = [
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Fajr',
            'time': _format(timings.fajr)
          },
          {
            'icon': 'assets/icons/alarm_silent.svg',
            'name': 'Sunrise',
            'time': _format(timings.sunrise)
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Dhuhr',
            'time': _format(timings.dhuhr)
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Asr',
            'time': _format(timings.asr)
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Maghrib',
            'time': _format(timings.maghrib)
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Isha',
            'time': _format(timings.isha)
          },
        ];

        prayerTimes.assignAll(times);

        // ✅ Find next prayer
        final nowTime = DateTime.now();
        for (var prayer in times) {
          final parsed = _parseTime(prayer['time']!);
          if (parsed.isAfter(nowTime)) {
            nextPrayerName.value = prayer['name']!;
            nextPrayerDateTime.value = parsed;

            nextPrayerInfo.value =
                "Next: ${prayer['name']} at ${prayer['time']}";
            remainingTime.value = getRemainingTime(parsed, prayer['name']!);

            _startCountdown(); // ✅ Start auto-update timer
            return;
          }
        }

        nextPrayerInfo.value = "No more prayers today";
        remainingTime.value = "";
      }
    } catch (e) {
      log("Fetch Prayer Times Error: $e");
    }
  }

  DateTime _parseTime(String time) {
    final now = DateTime.now();
    if (time.contains("AM") || time.contains("PM")) {
      final parsed = DateFormat('hh:mm a').parse(time);
      return DateTime(now.year, now.month, now.day, parsed.hour, parsed.minute);
    } else {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return DateTime(now.year, now.month, now.day, hour, minute);
    }
  }

  /// ✅ Start a timer to update remaining time every second (live countdown)
  void _startCountdown() {
    _timer?.cancel(); // cancel old timer if exists
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (nextPrayerDateTime.value != null && nextPrayerName.value.isNotEmpty) {
        remainingTime.value =
            getRemainingTime(nextPrayerDateTime.value!, nextPrayerName.value);
      }
    });
  }

  /// ✅ Update remaining time to include seconds
  String getRemainingTime(DateTime nextPrayerTime, String prayerName) {
    final now = DateTime.now();
    final difference = nextPrayerTime.difference(now);

    if (difference.isNegative) {
      return "$prayerName time passed";
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;
    final seconds = difference.inSeconds % 60;

    if (hours > 0) {
      return "$hours Hr${hours > 1 ? "s" : ""} "
          "${minutes > 0 ? "$minutes Min " : ""}"
          "${seconds > 0 ? "$seconds Sec " : ""}to $prayerName";
    } else if (minutes > 0) {
      return "$minutes Min "
          "${seconds > 0 ? "$seconds Sec " : ""}to $prayerName";
    } else {
      return "$seconds Sec to $prayerName";
    }
  }
}
