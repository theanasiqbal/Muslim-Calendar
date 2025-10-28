import 'package:flutter/material.dart';
import 'package:muslim_calendar/controllers/onBoardingControllers/language_controller.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:get/get.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/utils/helpers/cloud_helper_functions.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import 'package:muslim_calendar/utils/helpers/method_helper.dart';
import 'controllers/commonControllers/CalendarDisplayServiceController.dart';
import 'controllers/commonControllers/search_controller.dart';
import 'controllers/view_controller/ViewTypeController.dart';
import 'controllers/commonControllers/hijri_adjustment_controller.dart';
import 'controllers/commonControllers/islamic_events_package_controller.dart';
import 'controllers/features/calenderController.dart';
import 'controllers/features/event_controller/eventController.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/prayers/prayer_times_cache.dart';

Future<Locale> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(LanguageController(), permanent: true);
  Get.put(EventController(), permanent: true);
  Get.put(ViewTypeController());
  Get.put(IslamicEventsController(), permanent: true);
  Get.put(EventController(), permanent: true);
  Get.put(HijriAdjustmentController(), permanent: true);
  Get.put(HijriCalendarController(), permanent: true);
  Get.put(CalendarDisplayService(), permanent: true);
  Get.put(SearchControllerForEvents(), permanent: true);
  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  Hive.registerAdapter(PrayerTimesCacheAdapter());
  Hive.registerAdapter(DayPrayerTimesAdapter());

  // Open boxes
  await Hive.openBox<PrayerTimesCache>('prayer_times_cache');
  final latitude = UserPreferencesUtils.latitude;
  final longitude = UserPreferencesUtils.longitude;
  var conventionId = UserPreferencesUtils.conventionId;
  final savedLanguage = UserPreferencesUtils.getLanguage;
  Locale startLocale;
  switch (savedLanguage) {
    case 'Malaysian':
      startLocale = const Locale('ms', 'MY');
      break;
    case 'Indonesian':
      startLocale = const Locale('id', 'ID');
      break;
    case 'French':
      startLocale = const Locale('fr', 'FR');
      break;
    case 'Russian':
      startLocale = const Locale('ru', 'RU');
      break;
    default:
      startLocale = const Locale('en', 'US');
  }

  // ✅ Initialize timezone data
  tz.initializeTimeZones();
  print("✅ Timezone data initialized");

  // ✅ Save device info
  final deviceId = await TDeviceUtils.getDeviceId();
  final fcmToken = await TCloudHelperFunctions.getFcmToken();
  final appVersion = await TDeviceUtils.getAppVersion();
  final osVersion = await TDeviceUtils.getOsVersion();

  await UserPreferencesUtils.saveDeviceId(deviceId);
  await UserPreferencesUtils.saveFcmToken(fcmToken);
  await UserPreferencesUtils.saveAppVersion(appVersion);
  await UserPreferencesUtils.saveOsVersion(osVersion);

  print("✅ Device ID saved: $deviceId");
  print("✅ FCM Token saved: $fcmToken");
  print("✅ App Version saved: $appVersion");
  print("✅ OS Version saved: $osVersion");

  // ✅ Set conventionId if missing and coordinates are available
  if ((conventionId == null || conventionId.isEmpty) &&
      latitude != null &&
      longitude != null) {
    final methodService = MethodService();
    try {
      conventionId =
          await methodService.getNearestMethodId(latitude, longitude);
      await UserPreferencesUtils.storeConventionId(conventionId);
      print("✅ Convention ID updated: $conventionId");
    } catch (e) {
      print("⚠️ Failed to get nearest convention: $e");
    }
  }
  print("✅ App initialization complete");
  return startLocale;
}
