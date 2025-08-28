import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/utils/helpers/cloud_helper_functions.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';

Future<void> initApp() async {
  final deviceId = await TDeviceUtils.getDeviceId();
  final fcmToken = await TCloudHelperFunctions.getFcmToken();

  await UserPreferencesUtils.saveDeviceId(deviceId);
  await UserPreferencesUtils.saveFcmToken(fcmToken);

  print("✅ Device ID saved: $deviceId");
  print("✅ FCM Token saved: $fcmToken");
}
