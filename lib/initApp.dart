import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/utils/helpers/cloud_helper_functions.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';

Future<void> initApp() async {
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
}
