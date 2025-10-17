import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/utils/helpers/cloud_helper_functions.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import 'package:muslim_calendar/services/notification_service.dart';
import 'package:muslim_calendar/utils/helpers/method_helper.dart';

Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  final latitude = UserPreferencesUtils.latitude;
  final longitude = UserPreferencesUtils.longitude;
  var conventionId = UserPreferencesUtils.conventionId;

  // ✅ Initialize timezone data
  tz.initializeTimeZones();
  print("✅ Timezone data initialized");

  // ✅ Initialize local notifications WITHOUT requesting permissions
  // Permissions will be requested AFTER location permission in onboarding
  await NotificationService.instance.init(requestPermissionsOnInit: false);
  print("✅ Notification service initialized (without permissions)");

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

  // ✅ Check if user has completed onboarding and refresh cache if needed
  // This will only run for returning users who already granted permissions
  // await AppInitializationHelper.initialize();
  print("✅ App initialization complete");
}
