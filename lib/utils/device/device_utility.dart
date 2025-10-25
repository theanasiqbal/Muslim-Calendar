import 'dart:developer';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../local_storage/storage_utility.dart';
import 'package:uuid/uuid.dart';
import '../helpers/user_preference.dart';
import '../../controllers/features/more/moreController.dart';

class TDeviceUtils {
  static final _storage = TLocalStorage();

  static Future<String> getDeviceId() async {
    try {
      final deviceId = UserPreferencesUtils.getDeviceId; // Now this is String?
      print('Get deviceId $deviceId');

      // Check if deviceId is null or empty
      if (deviceId == null || deviceId.isEmpty) {
        // Generate new ID
        final newId = const Uuid().v4();
        await UserPreferencesUtils.saveDeviceId(newId);
        print("🆕 Generated fresh device ID: $newId");
        return newId;
      }

      // Detect old build-style IDs like UP1A.231005.007
      final oldIdPattern =
          RegExp(r'^[A-Z]{2}\d[A-Z]\.\d{6}\.\d{3}(?:\.[A-Z]\d)?$');

      if (oldIdPattern.hasMatch(deviceId)) {
        log("⚠️ Old-format device ID detected: $deviceId");
        print("🚪 Signing out user due to legacy device ID...");
        await UserPreferencesUtils.clearAllData();

        // Generate and save new UUID after logout clears prefs
        final newId = const Uuid().v4();
        await UserPreferencesUtils.saveDeviceId(newId);
        log("✅ New UUID generated after legacy sign-out: $newId");
        return newId;
      }

      log("✅ Existing valid device ID: $deviceId");
      return deviceId;
    } catch (e) {
      print("❌ Error generating device ID: $e");
      return const Uuid().v4();
    }
  }

  static Future<String> getOsVersion() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;

      final model = androidInfo.model; // e.g. "Pixel 6a"
      final version = androidInfo.version.release; // e.g. "16"

      return "$model - Android $version";
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;

      final model = iosInfo.model; // e.g. "iPhone 14 Pro"
      final systemName = iosInfo.systemName; // e.g. "iOS"
      final systemVersion = iosInfo.systemVersion; // e.g. "18.0"

      return "$model - $systemName $systemVersion";
    } else {
      return "Unsupported platform";
    }
  }

  static Future<String> getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version; // e.g. "1.0.0"
  }

  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
  }

  static Future<void> setStatusBarColor(Color color) async {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: color),
    );
  }

  static bool isLandscapeOrientation(BuildContext context) {
    final viewInsets = View.of(context).viewInsets;
    return viewInsets.bottom == 0;
  }

  static bool isPortraitOrientation(BuildContext context) {
    final viewInsets = View.of(context).viewInsets;
    return viewInsets.bottom != 0;
  }

  static void setFullScreen(bool enable) {
    SystemChrome.setEnabledSystemUIMode(
        enable ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  static double getScreenHeight() {
    return MediaQuery.of(Get.context!).size.height;
  }

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getPixelRatio() {
    return MediaQuery.of(Get.context!).devicePixelRatio;
  }

  static double getStatusBarHeight() {
    return MediaQuery.of(Get.context!).padding.top;
  }

  static double getBottomNavigationBarHeight() {
    return kBottomNavigationBarHeight;
  }

  static double getAppBarHeight() {
    return kToolbarHeight;
  }

  static double getKeyboardHeight() {
    final viewInsets = MediaQuery.of(Get.context!).viewInsets;
    return viewInsets.bottom;
  }

  static Future<bool> isKeyboardVisible() async {
    final viewInsets = View.of(Get.context!).viewInsets;
    return viewInsets.bottom > 0;
  }

  static Future<bool> isPhysicalDevice() async {
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static void vibrate(Duration duration) {
    HapticFeedback.vibrate();
    Future.delayed(duration, () => HapticFeedback.vibrate());
  }

  static Future<void> setPreferredOrientations(
      List<DeviceOrientation> orientations) async {
    await SystemChrome.setPreferredOrientations(orientations);
  }

  static void hideStatusBar() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  }

  static void showStatusBar() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
  }

  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  static bool isIOS() {
    return Platform.isIOS;
  }

  static bool isAndroid() {
    return Platform.isAndroid;
  }

  static void launchUrl(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      throw 'Could not launch $url';
    }
  }

// Add more device utility methods as per your specific requirements.
}
