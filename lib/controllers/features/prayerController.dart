import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:hive/hive.dart';
import 'package:muslim_calendar/controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../models/prayers/prayerTimingsResponse.dart';
import '../../models/prayers/prayer_times_cache.dart';
import '../../utils/helpers/location_Helper.dart';
import '../../utils/helpers/user_preference.dart';

class PrayerController extends GetxController {
  final RxList<Map<String, dynamic>> prayerTimes = <Map<String, dynamic>>[].obs;
  final RxString nextPrayerInfo = ''.obs;
  final RxString locationName = ''.obs;
  final RxBool isLoading = true.obs;
  final RxInt schoolOfPractise = 1.obs;

  final Dio _dio = Dio();
  final _storage = GetStorage();
  late Box<PrayerTimesCache> _prayerCacheBox;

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
    _prayerCacheBox = Hive.box<PrayerTimesCache>('prayer_times_cache');
    _hijriController = Get.find<HijriAdjustmentController>();

    ever(_hijriController.offsetObs, (_) async {
      print("🔄 Hijri offset changed, clearing cache and refreshing...");
      await _clearCache(); // ✅ works now
      await refreshPrayerTimes();
    });
    remainingTime.value = "Loading prayer times...";
    initPrayerData();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _clearCache() async {
    await _prayerCacheBox.clear();
    print("🗑️ Prayer times cache cleared");
  }

  void _calculateNextPrayer() {
    if (prayerTimes.isEmpty) {
      remainingTime.value = "No prayer times available";
      print("❌ No prayer times available");
      return;
    }

    final now = DateTime.now();
    final selectedDateValue = selectedDate.value;

    print("🕐 Current time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(now)}");
    print(
        "📅 Selected date: ${DateFormat('yyyy-MM-dd').format(selectedDateValue)}");
    print(
        "🔍 Is today? ${DateFormat('yyyy-MM-dd').format(now) == DateFormat('yyyy-MM-dd').format(selectedDateValue)}");

    // If selected date is not today, don't show countdown
    if (DateFormat('yyyy-MM-dd').format(now) !=
        DateFormat('yyyy-MM-dd').format(selectedDateValue)) {
      print("⚠️ Selected date is not today, no countdown");
      remainingTime.value = "View today for countdown";
      nextPrayerName.value = "";
      nextPrayerDateTime.value = null;
      _timer?.cancel();
      return;
    }

    print("📋 Available prayers:");

    for (var prayer in prayerTimes) {
      final timeString = prayer['time'] as String;
      print("  ${prayer['name']}: $timeString");

      try {
        final prayerTime = _parseTime(timeString);
        print("    Parsed to: ${DateFormat('HH:mm:ss').format(prayerTime)}");
        print("    Is after now? ${prayerTime.isAfter(now)}");

        if (prayerTime.isAfter(now)) {
          nextPrayerName.value = prayer['name'] as String;
          nextPrayerDateTime.value = prayerTime;
          nextPrayerInfo.value = "Next: ${prayer['name']} at ${prayer['time']}";
          remainingTime.value =
              getRemainingTime(prayerTime, prayer['name'] as String);

          print("✅ Next prayer set: ${prayer['name']} at $timeString");
          print("✅ Remaining time: ${remainingTime.value}");

          _startCountdown();
          return;
        }
      } catch (e) {
        print("❌ Error parsing ${prayer['name']} time '$timeString': $e");
      }
    }

    print("⚠️ No more prayers today");
    nextPrayerInfo.value = "No more prayers today";
    remainingTime.value = "No more prayers today";
    nextPrayerName.value = "";
    nextPrayerDateTime.value = null;
    _timer?.cancel();
  }

  // Refresh prayer times when adjustments change - NO NEED TO CLEAR CACHE
  Future<void> refreshPrayerTimes() async {
    final lat = UserPreferencesUtils.latitude;
    final lng = UserPreferencesUtils.longitude;

    if (lat != null && lng != null) {
      print("🔄 Prayer time adjustments changed, refreshing display...");
      selectedDate.value = DateTime.now();
      await fetchPrayerTimes(lat, lng);
    }
  }

  List<int> get _prayerTimeAdjustments {
    final savedAdjustments = _storage.read('prayer_time_adjustments');

    if (savedAdjustments == null) {
      return [0, 0, 0, 0, 0, 0];
    }

    if (savedAdjustments is List<int>) {
      return _handleAdjustmentsLength(savedAdjustments);
    } else if (savedAdjustments is List<dynamic>) {
      try {
        final intList = savedAdjustments
            .map((item) => int.tryParse(item.toString()) ?? 0)
            .toList();
        return _handleAdjustmentsLength(intList);
      } catch (e) {
        print("Error converting dynamic list to int list: $e");
        return [0, 0, 0, 0, 0, 0];
      }
    } else {
      print(
          "Unexpected data type in prayer_time_adjustments: ${savedAdjustments.runtimeType}");
      return [0, 0, 0, 0, 0, 0];
    }
  }

  List<int> _handleAdjustmentsLength(List<int> adjustments) {
    if (adjustments.length == 5) {
      final updatedAdjustments = List<int>.from(adjustments)..add(0);
      _storage.write('prayer_time_adjustments', updatedAdjustments);
      return updatedAdjustments;
    } else if (adjustments.length < 6) {
      final paddedAdjustments = List<int>.from(adjustments);
      while (paddedAdjustments.length < 6) {
        paddedAdjustments.add(0);
      }
      _storage.write('prayer_time_adjustments', paddedAdjustments);
      return paddedAdjustments;
    } else if (adjustments.length > 6) {
      final trimmedAdjustments = adjustments.sublist(0, 6);
      _storage.write('prayer_time_adjustments', trimmedAdjustments);
      return trimmedAdjustments;
    }

    return adjustments;
  }

  String _cleanDiacritics(String text) {
    const diacriticMap = {
      'ā': 'a',
      'Ā': 'A',
      'ī': 'i',
      'Ī': 'I',
      'ū': 'u',
      'Ū': 'U',
      'ḍ': 'd',
      'Ḍ': 'D',
      'ḥ': 'h',
      'Ḥ': 'H',
      'ṣ': 's',
      'Ṣ': 'S',
      'ṭ': 't',
      'Ṭ': 'T',
      'ẓ': 'z',
      'Ẓ': 'Z',
      'ʿ': '\'',
      'ʾ': '\'',
      'ḫ': 'kh',
      'Ḫ': 'Kh',
      'ġ': 'gh',
      'Ġ': 'Gh',
      'š': 'sh',
      'Š': 'Sh',
      'č': 'ch',
      'Č': 'Ch',
      'ẗ': 't',
      'ẖ': 'h',
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'ã': 'a',
      'å': 'a',
      'ă': 'a',
      'ą': 'a',
      'Á': 'A',
      'À': 'A',
      'Â': 'A',
      'Ä': 'A',
      'Ã': 'A',
      'Å': 'A',
      'Ă': 'A',
      'Ą': 'A',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'ē': 'e',
      'ĕ': 'e',
      'ė': 'e',
      'ę': 'e',
      'ě': 'e',
      'É': 'E',
      'È': 'E',
      'Ê': 'E',
      'Ë': 'E',
      'Ē': 'E',
      'Ĕ': 'E',
      'Ė': 'E',
      'Ę': 'E',
      'Ě': 'E',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ĩ': 'i',
      'ĭ': 'i',
      'İ': 'I',
      'Í': 'I',
      'Ì': 'I',
      'Î': 'I',
      'Ï': 'I',
      'Ĩ': 'I',
      'Ĭ': 'I',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'ö': 'o',
      'õ': 'o',
      'ō': 'o',
      'ŏ': 'o',
      'ő': 'o',
      'Ó': 'O',
      'Ò': 'O',
      'Ô': 'O',
      'Ö': 'O',
      'Õ': 'O',
      'Ō': 'O',
      'Ŏ': 'O',
      'Ő': 'O',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ũ': 'u',
      'ŭ': 'u',
      'ů': 'u',
      'ű': 'u',
      'Ú': 'U',
      'Ù': 'U',
      'Û': 'U',
      'Ü': 'U',
      'Ũ': 'U',
      'Ŭ': 'U',
      'Ů': 'U',
      'Ű': 'U',
      'ç': 'c',
      'ć': 'c',
      'ĉ': 'c',
      'ċ': 'c',
      'Ç': 'C',
      'Ć': 'C',
      'Ĉ': 'C',
      'Ċ': 'C',
      'ñ': 'n',
      'ń': 'n',
      'ņ': 'n',
      'ň': 'n',
      'Ñ': 'N',
      'Ń': 'N',
      'Ņ': 'N',
      'Ň': 'N',
      'ř': 'r',
      'ŗ': 'r',
      'ŕ': 'r',
      'Ř': 'R',
      'Ŗ': 'R',
      'Ŕ': 'R',
      'ś': 's',
      'ŝ': 's',
      'ş': 's',
      'Ś': 'S',
      'Ŝ': 'S',
      'Ş': 'S',
      'ý': 'y',
      'ÿ': 'y',
      'ŷ': 'y',
      'Ý': 'Y',
      'Ÿ': 'Y',
      'Ŷ': 'Y',
      'ż': 'z',
      'ź': 'z',
      'ž': 'z',
      'Ż': 'Z',
      'Ź': 'Z',
      'Ž': 'Z',
    };

    return text.split('').map((char) => diacriticMap[char] ?? char).join();
  }

  Future<void> initPrayerData() async {
    try {
      isLoading.value = true;
      print("🔄 initPrayerData() started");

      print("📍 Attempting to fetch fresh location data...");
      final position = await LocationService.getCurrentPosition();

      if (position == null) {
        print("❌ Failed to get current position.");
        if (UserPreferencesUtils.hasStoredLocation) {
          final lat = UserPreferencesUtils.latitude;
          final lng = UserPreferencesUtils.longitude;
          final city = UserPreferencesUtils.city;
          if (lat != null && lng != null) {
            print("⚠️ Fresh location failed, using stored data as a fallback.");
            locationName.value = city ?? "Unknown";
            await fetchPrayerTimes(lat, lng);
          }
        } else {
          print(
              "❌ No stored location found either. Cannot proceed with prayer times.");
        }
        isLoading.value = false;
        return;
      }

      print(
          "📍 Fresh position obtained - Lat: ${position.latitude}, Lng: ${position.longitude}");

      print("🏙️ Fetching city and country from fresh coordinates...");
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        final cityName =
            place.locality ?? place.subAdministrativeArea ?? "Unknown City";
        final countryName = place.country ?? "Unknown Country";

        await UserPreferencesUtils.storeLocationData(
          latitude: position.latitude,
          longitude: position.longitude,
          cityName: cityName,
          countryName: countryName,
        );

        locationName.value = cityName;
        print("✅ City and Country obtained: $cityName, $countryName");
        print("🕌 Fetching prayer times with fresh location...");
        await fetchPrayerTimes(position.latitude, position.longitude);
        print("✅ Prayer times fetched successfully from fresh location");
      } else {
        print("❌ No placemark data found for coordinates.");
        locationName.value = "Unknown";
        await fetchPrayerTimes(position.latitude, position.longitude);
      }
    } catch (e) {
      print("❌ Init Error: $e");
      if (UserPreferencesUtils.hasStoredLocation) {
        final lat = UserPreferencesUtils.latitude;
        final lng = UserPreferencesUtils.longitude;
        if (lat != null && lng != null) {
          print("⚠️ An error occurred, using stored data as fallback.");
          locationName.value = UserPreferencesUtils.city ?? "Unknown";
          await fetchPrayerTimes(lat, lng);
        }
      }
    } finally {
      isLoading.value = false;
      print("🏁 initPrayerData() completed");
    }
  }

  void updateSchoolAndRefresh(int value) async {
    schoolOfPractise.value = value;
    UserPreferencesUtils.storePractice(value.toString());
    _clearCache();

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

  bool _isCacheValid(
      PrayerTimesCache cache, DateTime date, double lat, double lng) {
    final now = DateTime.now();
    final currentMonth = DateFormat('yyyy-MM').format(now);
    final cacheMonth = cache.monthKey;

    if (currentMonth != cacheMonth) {
      print("❌ Cache invalid: Different month ($cacheMonth vs $currentMonth)");
      return false;
    }

    if ((cache.latitude - lat).abs() > 0.001 ||
        (cache.longitude - lng).abs() > 0.001) {
      print("❌ Cache invalid: Location changed");
      return false;
    }

    final storedConventionId = UserPreferencesUtils.conventionId;
    final conventionId =
        storedConventionId != null && storedConventionId.isNotEmpty
            ? int.parse(storedConventionId)
            : 1;

    if (cache.conventionId != conventionId ||
        cache.schoolOfPractise != schoolOfPractise.value) {
      print("❌ Cache invalid: Settings changed");
      return false;
    }

    print("✅ Cache is valid for current month");
    return true;
  }

  // CRITICAL: Fetch BASE times WITHOUT adjustments
  Future<void> _fetchMonthPrayerTimes(
      double lat, double lng, DateTime date) async {
    try {
      final monthKey = DateFormat('yyyy-MM').format(date);
      final dailyTimesMap = <String, DayPrayerTimes>{};
      print("🌙 Fetching entire month using calendar endpoint: $monthKey");

      final localSchoolOfPractise = UserPreferencesUtils.schoolOfPractise;
      if (localSchoolOfPractise != null && localSchoolOfPractise.isNotEmpty) {
        schoolOfPractise.value = int.parse(localSchoolOfPractise);
      }

      final hijriOffset = UserPreferencesUtils.hijriOffset ?? 0;
      final storedConventionId = UserPreferencesUtils.conventionId;
      final conventionId =
          storedConventionId != null && storedConventionId.isNotEmpty
              ? int.parse(storedConventionId)
              : 1;

      final url = 'https://api.aladhan.com/v1/calendar?'
          'latitude=$lat&'
          'longitude=$lng&'
          'method=$conventionId&'
          'school=${schoolOfPractise.value}&'
          'month=${date.month}&'
          'year=${date.year}&'
          'tune=0,0,0,0,0,0,0,0,0';

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;

        for (final dayData in data) {
          final timings = dayData['timings'];
          final hijri = dayData['date']['hijri'];
          final gregorian = dayData['date']['gregorian'];

          // Clean the time strings before storing
          String _cleanTimeString(String time) {
            // Remove timezone info like (IST), (PST), etc.
            String cleaned = time.split(' ').first;
            // Remove any parentheses that might remain
            cleaned = cleaned.replaceAll(RegExp(r'[()]'), '');
            print("🧹 Cleaned time: '$time' -> '$cleaned'");
            return cleaned;
          }

          final hijriDay = int.tryParse(hijri['day']) ?? 1;
          final adjustedHijriDay = hijriDay + hijriOffset;
          final adjustedHijriDate = DateTime(
            int.tryParse(hijri['year']) ?? date.year,
            int.tryParse(hijri['month']['number'].toString()) ?? date.month,
            adjustedHijriDay.clamp(1, 30),
          );

          final dateKey = DateFormat('yyyy-MM-dd').format(
            DateTime(
              int.tryParse(gregorian['year']) ?? date.year,
              int.tryParse(gregorian['month']['number'].toString()) ??
                  date.month,
              int.tryParse(gregorian['day']) ?? 1,
            ),
          );

          dailyTimesMap[dateKey] = DayPrayerTimes(
            fajr: _cleanTimeString(timings['Fajr']),
            sunrise: _cleanTimeString(timings['Sunrise']),
            dhuhr: _cleanTimeString(timings['Dhuhr']),
            asr: _cleanTimeString(timings['Asr']),
            maghrib: _cleanTimeString(timings['Maghrib']),
            isha: _cleanTimeString(timings['Isha']),
            hijriDay: adjustedHijriDate.day.toString(),
            hijriMonth: hijri['month']['en'],
            hijriYear: hijri['year'],
            gregorianDay: gregorian['day'],
            gregorianMonth: gregorian['month']['en'],
            gregorianYear: gregorian['year'],
          );
        }

        final cache = PrayerTimesCache(
          monthKey: monthKey,
          dailyTimes: dailyTimesMap,
          fetchedAt: DateTime.now(),
          latitude: lat,
          longitude: lng,
          conventionId: conventionId,
          schoolOfPractise: schoolOfPractise.value,
        );

        await _prayerCacheBox.put(monthKey, cache);
        print("💾 Saved BASE prayer times for month $monthKey to cache");
      } else {
        print("❌ Failed to fetch month data: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Error fetching month prayer times (calendar): $e");
    }
  }

  Future<void> fetchPrayerTimes(double lat, double lng,
      {DateTime? date}) async {
    try {
      final targetDate = date ?? DateTime.now();
      final now = DateTime.now();
      final monthKey = DateFormat('yyyy-MM').format(targetDate);
      final dateKey = DateFormat('yyyy-MM-dd').format(targetDate);

      print("🔍 Fetching prayer times for: $dateKey");

      final isCurrentMonth =
          targetDate.month == now.month && targetDate.year == now.year;

      if (isCurrentMonth) {
        print("📅 Current month detected");

        final cache = _prayerCacheBox.get(monthKey);

        if (cache != null && _isCacheValid(cache, targetDate, lat, lng)) {
          print("💾 Loading from cache for current month");

          if (cache.dailyTimes.containsKey(dateKey)) {
            _loadPrayerTimesFromCache(cache, dateKey);
            return;
          } else {
            print("⚠️ Day not found in cache, refetching month");
            await _fetchMonthPrayerTimes(lat, lng, targetDate);
            final updatedCache = _prayerCacheBox.get(monthKey);
            if (updatedCache != null &&
                updatedCache.dailyTimes.containsKey(dateKey)) {
              _loadPrayerTimesFromCache(updatedCache, dateKey);
              return;
            }
          }
        } else {
          print("🌐 No valid cache, fetching entire month");
          await _fetchMonthPrayerTimes(lat, lng, targetDate);
          final updatedCache = _prayerCacheBox.get(monthKey);
          if (updatedCache != null &&
              updatedCache.dailyTimes.containsKey(dateKey)) {
            _loadPrayerTimesFromCache(updatedCache, dateKey);
            return;
          }
        }
      } else {
        print("📅 Different month detected, fetching single day");
        await _fetchSingleDayPrayerTimes(lat, lng, targetDate);
      }
    } catch (e) {
      print("❌ Fetch Prayer Times Error: $e");
    }
  }

  // Fetch single day WITHOUT adjustments
  Future<void> _fetchSingleDayPrayerTimes(
      double lat, double lng, DateTime date) async {
    try {
      final localSchoolOfPractise = UserPreferencesUtils.schoolOfPractise;
      if (localSchoolOfPractise != null && localSchoolOfPractise.isNotEmpty) {
        schoolOfPractise.value = int.parse(localSchoolOfPractise);
      }

      final hijriOffset = _hijriController.offset;
      final now = date.add(Duration(days: hijriOffset));
      final timestamp = now.millisecondsSinceEpoch ~/ 1000;

      final storedConventionId = UserPreferencesUtils.conventionId;
      final conventionId =
          storedConventionId != null && storedConventionId.isNotEmpty
              ? int.parse(storedConventionId)
              : 1;

      // Fetch BASE times without adjustments
      final url = 'http://api.aladhan.com/v1/timings/$timestamp?'
          'latitude=$lat&'
          'longitude=$lng&'
          'method=$conventionId&'
          'asr=$schoolOfPractise&'
          'school=$schoolOfPractise&'
          'tune=0,0,0,0,0,0,0,0,0'; // All zeros

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final data = PrayerTimingsResponse.fromJson(response.data);

        _processPrayerTimesResponse(data);
      }
    } catch (e) {
      print("❌ Error fetching single day prayer times: $e");
    }
  }

  // Apply adjustments when loading from cache
  void _loadPrayerTimesFromCache(PrayerTimesCache cache, String dateKey) {
    final dayData = cache.dailyTimes[dateKey];
    if (dayData == null) return;

    print("✅ Loaded prayer times from cache for $dateKey");

    hijriDate.value = _cleanDiacritics(
        "${dayData.hijriDay} ${dayData.hijriMonth}, ${dayData.hijriYear} AH");
    gregorianDate.value =
        "${dayData.gregorianDay} ${dayData.gregorianMonth}, ${dayData.gregorianYear}";

    // Get current adjustments
    final adjustments = _prayerTimeAdjustments;

    // Apply adjustments to base times
    final adjustedTimes = dayData.getAdjustedTimes(adjustments);

    String _format(String time) {
      try {
        final parsed = _parseTime(time);
        final formatted = DateFormat('hh:mm a').format(parsed);
        print("📝 Formatted time: '$time' -> '$formatted'");
        return formatted;
      } catch (e) {
        print("❌ Error formatting time '$time': $e");
        return time; // Return original if parsing fails
      }
    }

    final times = [
      {
        'icon': 'assets/icons/prayerIcons/fajr.svg',
        'name': 'Fajr',
        'time': _format(adjustedTimes['fajr']!),
        'adjusted': adjustments[0] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/sunrise.svg',
        'name': 'Sunrise',
        'time': _format(adjustedTimes['sunrise']!),
        'adjusted': adjustments[1] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/zuhur.svg',
        'name': 'Dhuhr',
        'time': _format(adjustedTimes['dhuhr']!),
        'adjusted': adjustments[2] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/asar.svg',
        'name': 'Asr',
        'time': _format(adjustedTimes['asr']!),
        'adjusted': adjustments[3] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/maghrib.svg',
        'name': 'Maghrib',
        'time': _format(adjustedTimes['maghrib']!),
        'adjusted': adjustments[4] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/isha.svg',
        'name': 'Isha',
        'time': _format(adjustedTimes['isha']!),
        'adjusted': adjustments[5] != 0,
      },
    ];

    prayerTimes.assignAll(times);

    print("📋 Prayer times loaded: ${times.length} prayers");

    // Calculate next prayer and start countdown
    _calculateNextPrayer();
  }

  // Apply adjustments when processing API response
  void _processPrayerTimesResponse(PrayerTimingsResponse data) {
    hijriDate.value = _cleanDiacritics(
        "${data.data.date.hijri.day} ${data.data.date.hijri.month.en}, ${data.data.date.hijri.year} AH");
    gregorianDate.value =
        "${data.data.date.gregorian.day} ${data.data.date.gregorian.month.en}, ${data.data.date.gregorian.year}";

    final timings = data.data.timings;
    String _cleanTimeString(String time) {
      // Remove timezone info like (IST), (PST), etc.
      String cleaned = time.split(' ').first;
      // Remove any parentheses that might remain
      cleaned = cleaned.replaceAll(RegExp(r'[()]'), '');
      print("🧹 Cleaned time: '$time' -> '$cleaned'");
      return cleaned;
    }

    // Get adjustments and apply them
    final adjustments = _prayerTimeAdjustments;

    // Create a temporary DayPrayerTimes to use its adjustment logic
    final tempDay = DayPrayerTimes(
      fajr: _cleanTimeString(timings.fajr),
      sunrise: _cleanTimeString(timings.sunrise),
      dhuhr: _cleanTimeString(timings.dhuhr),
      asr: _cleanTimeString(timings.asr),
      maghrib: _cleanTimeString(timings.maghrib),
      isha: _cleanTimeString(timings.isha),
      hijriDay: data.data.date.hijri.day,
      hijriMonth: data.data.date.hijri.month.en,
      hijriYear: data.data.date.hijri.year,
      gregorianDay: data.data.date.gregorian.day,
      gregorianMonth: data.data.date.gregorian.month.en,
      gregorianYear: data.data.date.gregorian.year,
    );

    final adjustedTimes = tempDay.getAdjustedTimes(adjustments);

    String _format(String time) {
      try {
        final parsed = _parseTime(time);
        final formatted = DateFormat('hh:mm a').format(parsed);
        print("📝 Formatted time: '$time' -> '$formatted'");
        return formatted;
      } catch (e) {
        print("❌ Error formatting time '$time': $e");
        return time; // Return original if parsing fails
      }
    }

    final times = [
      {
        'icon': 'assets/icons/prayerIcons/fajr.svg',
        'name': 'Fajr',
        'time': _format(adjustedTimes['fajr']!),
        'adjusted': adjustments[0] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/sunrise.svg',
        'name': 'Sunrise',
        'time': _format(adjustedTimes['sunrise']!),
        'adjusted': adjustments[1] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/zuhur.svg',
        'name': 'Dhuhr',
        'time': _format(adjustedTimes['dhuhr']!),
        'adjusted': adjustments[2] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/asar.svg',
        'name': 'Asr',
        'time': _format(adjustedTimes['asr']!),
        'adjusted': adjustments[3] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/maghrib.svg',
        'name': 'Maghrib',
        'time': _format(adjustedTimes['maghrib']!),
        'adjusted': adjustments[4] != 0,
      },
      {
        'icon': 'assets/icons/prayerIcons/isha.svg',
        'name': 'Isha',
        'time': _format(adjustedTimes['isha']!),
        'adjusted': adjustments[5] != 0,
      },
    ];

    prayerTimes.assignAll(times);

    print("📋 Prayer times processed: ${times.length} prayers");

    // Calculate next prayer and start countdown
    _calculateNextPrayer();
  }

  DateTime _parseTime(String time) {
    // Use selectedDate instead of DateTime.now() to ensure correct date context
    final baseDate = selectedDate.value;

    try {
      time = time.trim();

      print(
          "🔍 Parsing time: '$time' for date ${DateFormat('yyyy-MM-dd').format(baseDate)}");

      if (time.toUpperCase().contains("AM") ||
          time.toUpperCase().contains("PM")) {
        try {
          final parsed = DateFormat('h:mm a').parse(time.toUpperCase());
          final result = DateTime(baseDate.year, baseDate.month, baseDate.day,
              parsed.hour, parsed.minute);
          print(
              "  ✅ Parsed AM/PM format: ${DateFormat('yyyy-MM-dd HH:mm').format(result)}");
          return result;
        } catch (e) {
          try {
            final parsed = DateFormat('hh:mm a').parse(time.toUpperCase());
            final result = DateTime(baseDate.year, baseDate.month, baseDate.day,
                parsed.hour, parsed.minute);
            print(
                "  ✅ Parsed AM/PM format (hh): ${DateFormat('yyyy-MM-dd HH:mm').format(result)}");
            return result;
          } catch (e2) {
            print("  ❌ Failed to parse AM/PM format: $e2");
            throw e2;
          }
        }
      } else {
        final parts = time.split(':');
        if (parts.length != 2) {
          throw FormatException("Invalid time format: $time");
        }

        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
          throw FormatException("Invalid hour/minute values: $hour:$minute");
        }

        final result =
            DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
        print(
            "  ✅ Parsed 24h format: ${DateFormat('yyyy-MM-dd HH:mm').format(result)}");
        return result;
      }
    } catch (e) {
      print("❌ Failed to parse time '$time': $e");
      rethrow;
    }
  }

  /// ✅ Start a timer to update remaining time every second (live countdown)
  void _startCountdown() {
    _timer?.cancel();

    if (nextPrayerDateTime.value == null || nextPrayerName.value.isEmpty) {
      print("⚠️ Cannot start countdown - no next prayer set");
      return;
    }

    print("⏰ Starting countdown timer for ${nextPrayerName.value}");

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (nextPrayerDateTime.value != null && nextPrayerName.value.isNotEmpty) {
        final newRemainingTime =
            getRemainingTime(nextPrayerDateTime.value!, nextPrayerName.value);

        if (remainingTime.value != newRemainingTime) {
          remainingTime.value = newRemainingTime;
        }

        // If prayer time has passed, recalculate next prayer
        if (DateTime.now().isAfter(nextPrayerDateTime.value!)) {
          print("⏰ Prayer time passed, recalculating next prayer");
          _calculateNextPrayer();
        }
      }
    });
  }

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
