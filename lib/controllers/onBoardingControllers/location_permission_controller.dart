import 'dart:developer';

import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../utils/helpers/location_Helper.dart';
import '../../utils/helpers/user_preference.dart';

class LocationPermissionController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Request location permission and store data
  Future<void> requestLocationPermission() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      log("📍 Requesting location permission...");

      // Get current position
      final position = await LocationService.getCurrentPosition();
      if (position == null) {
        errorMessage.value = 'Location permission denied or unavailable';
        isLoading.value = false;
        log("❌ Location permission denied");
        return;
      }

      log("📍 Position obtained: ${position.latitude}, ${position.longitude}");

      // Get city name from coordinates
      final city = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      log("🏙️ City obtained: $city");

      // Store data using LocationUtils
      await UserPreferencesUtils.storeLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: city,
      );

      // Navigate to next screen
      log("➡️ Navigating to Islamic School Selection");
      Get.offNamed(AppRoutes.islamicSchoolSelection);
    } catch (e) {
      errorMessage.value = 'Failed to get location: $e';
      log("❌ Location Error: $e");
    } finally {
      isLoading.value = false;
      log("✅ Location permission process completed");
    }
  }

  // Skip location permission
  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offNamed(AppRoutes.navViews);
  }
}
