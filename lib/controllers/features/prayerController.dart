import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:muslim_calendar/controllers/commonControllers/hijri_adjustment_controller.dart';

import '../../models/prayers/prayerTimingsResponse.dart';
import '../../utils/helpers/location_Helper.dart';
import '../../utils/helpers/user_preference.dart';
import '../../services/notification_service.dart';
import '../../services/prayer_background_service.dart';
import 'package:timezone/timezone.dart' as tz;

class PrayerController extends GetxController {
  final RxList<Map<String, dynamic>> prayerTimes = <Map<String, dynamic>>[].obs;
  final RxString nextPrayerInfo = ''.obs;
  final RxString locationName = ''.obs;
  final RxBool isLoading = true.obs;
  final RxInt schoolOfPractise = 1.obs;

  final Dio _dio = Dio();
  final _storage = GetStorage();

  /// Store next prayer info
  final RxString nextPrayerName = ''.obs;
  final Rxn<DateTime> nextPrayerDateTime = Rxn<DateTime>();
  final RxString remainingTime = ''.obs;

  final RxString hijriDate = ''.obs;
  final RxString gregorianDate = ''.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;

  late final HijriAdjustmentController _hijriController;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    // Initialize the controller here
    _hijriController = Get.find<HijriAdjustmentController>();

    // Listen for changes and refresh prayer times
    ever(_hijriController.offsetObs, (_) {
      log("🔄 Hijri offset changed, refreshing prayer times...");
      refreshPrayerTimes();
    });

    // Continue with your existing initialization logic
    initPrayerData();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _schedulePrayerNotifications() {
    final now = DateTime.now();

    for (int i = 0; i < prayerTimes.length; i++) {
      final prayer = prayerTimes[i];
      final time = _parseTime(prayer['time'] as String);

      // Skip if the prayer time has already passed today
      if (time.isBefore(now)) {
        log("⏭️ Skipping ${prayer['name']} - time already passed");
        continue;
      }

      // Convert DateTime to TZDateTime using the local timezone
      final tzTime = tz.TZDateTime.from(time, tz.local);

      log("📅 Scheduling ${prayer['name']} at $tzTime");

      NotificationService.instance.scheduleNotification(
        id: i,
        title: "Prayer Time - ${prayer['name']}",
        body: "It's time for ${prayer['name']} prayer 🕌",
        scheduledDate: tzTime,
      );
    }
  }

  // Refresh prayer times when adjustments change
  void refreshPrayerTimes() async {
    final lat = UserPreferencesUtils.latitude;
    final lng = UserPreferencesUtils.longitude;

    if (lat != null && lng != null) {
      log("🔄 Prayer time adjustments changed, refreshing prayer times...");
      await fetchPrayerTimes(lat, lng);
    }
  }

  // Get prayer time adjustments from local storage
  List<int> get _prayerTimeAdjustments {
    final savedAdjustments = _storage.read('prayer_time_adjustments');

    if (savedAdjustments == null) {
      return [0, 0, 0, 0, 0, 0];
    }

    // Handle different data types that might be stored
    if (savedAdjustments is List<int>) {
      return _handleAdjustmentsLength(savedAdjustments);
    } else if (savedAdjustments is List<dynamic>) {
      try {
        final intList = savedAdjustments
            .map((item) => int.tryParse(item.toString()) ?? 0)
            .toList();
        return _handleAdjustmentsLength(intList);
      } catch (e) {
        log("Error converting dynamic list to int list: $e");
        return [0, 0, 0, 0, 0, 0];
      }
    } else {
      log("Unexpected data type in prayer_time_adjustments: ${savedAdjustments.runtimeType}");
      return [0, 0, 0, 0, 0, 0];
    }
  }

  // Helper method to handle adjustments length (migration from 5 to 6 prayers)
  List<int> _handleAdjustmentsLength(List<int> adjustments) {
    if (adjustments.length == 5) {
      // Migrate from old format (5 prayers) to new format (6 prayers)
      final updatedAdjustments = List<int>.from(adjustments)
        ..add(0); // Add Isha'a with default 0
      _storage.write('prayer_time_adjustments', updatedAdjustments);
      return updatedAdjustments;
    } else if (adjustments.length < 6) {
      // Pad with zeros if for some reason we have less than 6 values
      final paddedAdjustments = List<int>.from(adjustments);
      while (paddedAdjustments.length < 6) {
        paddedAdjustments.add(0);
      }
      _storage.write('prayer_time_adjustments', paddedAdjustments);
      return paddedAdjustments;
    } else if (adjustments.length > 6) {
      // Trim if we have more than 6 values (shouldn't happen, but just in case)
      final trimmedAdjustments = adjustments.sublist(0, 6);
      _storage.write('prayer_time_adjustments', trimmedAdjustments);
      return trimmedAdjustments;
    }

    // Exactly 6 values, return as is
    return adjustments;
  }

  // // In your prayer screen controller
  // Future<void> initPrayerData() async {
  //   try {
  //     isLoading.value = true;
  //     log("🔄 initPrayerData() started");

  //     // Check if we have stored location data
  //     if (UserPreferencesUtils.hasStoredLocation) {
  //       log("✅ Stored location data found");

  //       // Use stored data
  //       final lat = UserPreferencesUtils.latitude;
  //       final lng = UserPreferencesUtils.longitude;
  //       final city = UserPreferencesUtils.city;

  //       log("📦 Stored data - Lat: $lat, Lng: $lng, City: $city");

  //       if (lat != null && lng != null) {
  //         log("🎯 Using stored location data for prayer times");
  //         locationName.value = city ?? "Unknown";
  //         await fetchPrayerTimes(lat, lng);
  //         log("✅ Prayer times fetched successfully from stored location");
  //         return;
  //       } else {
  //         log("⚠️ Stored location data is incomplete, falling back to fresh fetch");
  //       }
  //     } else {
  //       log("📭 No stored location data found, fetching fresh location");
  //     }

  //     // Fallback: Get fresh location data if stored data is unavailable
  //     log("📍 Fetching fresh location data...");
  //     final position = await LocationService.getCurrentPosition();

  //     if (position == null) {
  //       log("❌ Failed to get current position");
  //       isLoading.value = false;
  //       return;
  //     }

  //     log("📍 Fresh position obtained - Lat: ${position.latitude}, Lng: ${position.longitude}");

  //     log("🏙️ Fetching city name from coordinates...");
  //     final city = await LocationService.getCityFromCoordinates(
  //       position.latitude,
  //       position.longitude,
  //     );

  //     log("✅ City obtained: $city");
  //     locationName.value = city;

  //     log("🕌 Fetching prayer times with fresh location...");
  //     await fetchPrayerTimes(position.latitude, position.longitude);
  //     log("✅ Prayer times fetched successfully from fresh location");
  //   } catch (e) {
  //     log("❌ Init Error: $e");
  //   } finally {
  //     isLoading.value = false;
  //     log("🏁 initPrayerData() completed");
  //   }
  // }

  Future<void> initPrayerData() async {
    try {
      isLoading.value = true;
      log("🔄 initPrayerData() started");

      // ✅ Step 1: ALWAYS fetch fresh location data first.
      log("📍 Attempting to fetch fresh location data...");
      final position = await LocationService.getCurrentPosition();

      if (position == null) {
        log("❌ Failed to get current position.");
        // ✅ Step 2: Fallback to stored location if fresh fetch fails.
        if (UserPreferencesUtils.hasStoredLocation) {
          final lat = UserPreferencesUtils.latitude;
          final lng = UserPreferencesUtils.longitude;
          final city = UserPreferencesUtils.city;
          if (lat != null && lng != null) {
            log("⚠️ Fresh location failed, using stored data as a fallback.");
            locationName.value = city ?? "Unknown";
            await fetchPrayerTimes(lat, lng);
          }
        } else {
          log("❌ No stored location found either. Cannot proceed with prayer times.");
        }
        isLoading.value = false;
        return;
      }

      // ✅ Step 3: If a fresh location is found, use it and update storage.
      log("📍 Fresh position obtained - Lat: ${position.latitude}, Lng: ${position.longitude}");

      log("🏙️ Fetching city and country from fresh coordinates...");
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        final cityName =
            place.locality ?? place.subAdministrativeArea ?? "Unknown City";
        final countryName = place.country ?? "Unknown Country";

        // ✅ Call the new, consolidated storage method here
        await UserPreferencesUtils.storeLocationData(
          latitude: position.latitude,
          longitude: position.longitude,
          cityName: cityName,
          countryName: countryName,
        );

        locationName.value = cityName;
        log("✅ City and Country obtained: $cityName, $countryName");
        log("🕌 Fetching prayer times with fresh location...");
        await fetchPrayerTimes(position.latitude, position.longitude);
        log("✅ Prayer times fetched successfully from fresh location");
        // Prime the weekly cache & schedule (non-blocking)
      } else {
        log("❌ No placemark data found for coordinates.");
        // Fallback to fetching prayer times with just coordinates
        locationName.value = "Unknown";
        await fetchPrayerTimes(position.latitude, position.longitude);
      }
    } catch (e) {
      log("❌ Init Error: $e");
      // Handle error by potentially using stored data if available
      if (UserPreferencesUtils.hasStoredLocation) {
        final lat = UserPreferencesUtils.latitude;
        final lng = UserPreferencesUtils.longitude;
        if (lat != null && lng != null) {
          log("⚠️ An error occurred, using stored data as fallback.");
          locationName.value = UserPreferencesUtils.city ?? "Unknown";
          await fetchPrayerTimes(lat, lng);
        }
      }
    } finally {
      isLoading.value = false;
      log("🏁 initPrayerData() completed");
    }
  }

  void updateSchoolAndRefresh(int value) async {
    schoolOfPractise.value = value;
    UserPreferencesUtils.storePractice(value.toString());

    final lat = UserPreferencesUtils.latitude;
    final lng = UserPreferencesUtils.longitude;

    if (lat != null && lng != null) {
      await fetchPrayerTimes(lat, lng);
    }
  }

  Future<void> changeDate(int offset) async {
    selectedDate.value = selectedDate.value.add(Duration(days: offset));

    final lat = UserPreferencesUtils.latitude;
    final lng = UserPreferencesUtils.longitude;

    if (lat != null && lng != null) {
      await fetchPrayerTimes(lat, lng, date: selectedDate.value);
    }
  }

  Future<void> fetchPrayerTimes(double lat, double lng,
      {DateTime? date}) async {
    try {
      final localSchoolOfPractise = UserPreferencesUtils.schoolOfPractise;

      if (localSchoolOfPractise != null && localSchoolOfPractise.isNotEmpty) {
        schoolOfPractise.value = int.parse(localSchoolOfPractise);
      }

      // Get the Hijri offset from the initialized controller
      final hijriOffset = _hijriController.offset;

      // ... rest of your code
      final now = (date ?? DateTime.now()).add(Duration(days: hijriOffset));
      final timestamp = now.millisecondsSinceEpoch ~/ 1000;

      final adjustments = _prayerTimeAdjustments;

      final storedConventionId = UserPreferencesUtils.conventionId;
      final conventionId =
          storedConventionId != null && storedConventionId.isNotEmpty
              ? int.parse(storedConventionId)
              : 1; // default Karachi

      final url = 'http://api.aladhan.com/v1/timings/$timestamp?'
          'latitude=$lat&'
          'longitude=$lng&'
          'method=$conventionId&' // ✅ Dynamic convention
          'asr=$schoolOfPractise&'
          'school=$schoolOfPractise&'
          'tune=0,${adjustments[0]},${adjustments[1]},${adjustments[2]},${adjustments[3]},${adjustments[4]},0,${adjustments[5]},0';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = PrayerTimingsResponse.fromJson(response.data);

        // ✅ Update dates
        hijriDate.value =
            "${data.data.date.hijri.day} ${data.data.date.hijri.month.en}, ${data.data.date.hijri.year} AH";
        gregorianDate.value =
            "${data.data.date.gregorian.day} ${data.data.date.gregorian.month.en}, ${data.data.date.gregorian.year}";

        final timings = data.data.timings;
        print("Fajr: ${timings.fajr}, Asr: ${timings.asr}");

        String _format(String time) {
          final parsed = _parseTime(time);
          return DateFormat('hh:mm a').format(parsed);
        }

        final adjustments = _prayerTimeAdjustments;

        final times = [
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Fajr',
            'time': _format(timings.fajr),
            'adjusted': adjustments[0] != 0,
          },
          {
            // 'icon': 'assets/icons/alarm_silent.svg',
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Sunrise',
            'time': _format(timings.sunrise),
            'adjusted': adjustments[1] != 0,
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Dhuhr',
            'time': _format(timings.dhuhr),
            'adjusted': adjustments[2] != 0,
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Asr',
            'time': _format(timings.asr),
            'adjusted': adjustments[3] != 0,
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Maghrib',
            'time': _format(timings.maghrib),
            'adjusted': adjustments[4] != 0,
          },
          {
            'icon': 'assets/icons/alarm_alert.svg',
            'name': 'Isha',
            'time': _format(timings.isha),
            'adjusted': adjustments[5] != 0,
          },
        ];

        prayerTimes.assignAll(times);
        _schedulePrayerNotifications();

        // ✅ Find next prayer
        final nowTime = DateTime.now();
        for (var prayer in times) {
          final parsed = _parseTime(prayer['time'] as String);
          if (parsed.isAfter(nowTime)) {
            nextPrayerName.value = prayer['name'] as String;
            nextPrayerDateTime.value = parsed;

            nextPrayerInfo.value =
                "Next: ${prayer['name']} at ${prayer['time']}";
            remainingTime.value =
                getRemainingTime(parsed, prayer['name'] as String);

            _startCountdown();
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
