/*import 'dart:developer';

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

      final country = await LocationService.getCountryFromCoordinates(
        position.latitude,
        position.longitude,
      );

      log("🏙️ Country obtained: $country");

      // Store data using LocationUtils
      await UserPreferencesUtils.storeLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: city,
        countryName: country,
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
}*/

import 'dart:developer';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/location_Helper.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';
import '../../../models/hijri_adjustment/hijri_adjustment_request_model.dart';
import '../../../models/hijri_adjustment/hijri_adjustment_response_model.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../views/onBoarding/hijri_date_adjustmentdialog.dart';
import '../commonControllers/hijri_adjustment_controller.dart';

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

      final country = await LocationService.getCountryFromCoordinates(
        position.latitude,
        position.longitude,
      );

      log("🏙️ Country obtained: $country");

      // Store data using LocationUtils
      await UserPreferencesUtils.storeLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: city,
        countryName: country,
      );

      log("✅ Location data stored successfully");

      // Show Hijri Date Adjustment Dialog
      await _showHijriDateDialog();
    } catch (e) {
      errorMessage.value = 'Failed to get location: $e';
      log("❌ Location Error: $e");
      isLoading.value = false;
    }
  }

  // Show Hijri Date Adjustment Dialog
  Future<void> _showHijriDateDialog() async {
    await Get.dialog(
      HijriDateAdjustmentDialog(
        onContinueDefault: handleContinueWithDefault,
        onCorrectNow: handleCorrectNowWithOffset,
      ),
      barrierDismissible: false,
    );

    // After dialog is closed and hijri adjustment is complete, navigate to next screen
    _navigateToNextScreen();
  }

  // Navigate to the next screen after dialog interaction
  void _navigateToNextScreen() {
    isLoading.value = false;
    log("➡️ Navigating to Islamic School Selection");
    Get.offNamed(AppRoutes.navViews);
  }

  // Skip location permission
  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offNamed(AppRoutes.navViews);
  }

  // Method to handle continue with default
  void handleContinueWithDefault() async {
    log("📅 User selected: Continue with Default");

    // Store default offset (0) and update controller
    final hijriController = Get.find<HijriAdjustmentController>();
    await hijriController.setOffset(0);
    // Store default offset (0) as fallback
    await UserPreferencesUtils.storeHijriOffset(0);

    Get.back(); // Close dialog
  }

  // Updated method in LocationPermissionController
  Future<void> handleCorrectNowWithOffset() async {
    log("📅 User selected: Correct Now - making API call");

    try {
      // Get stored data from preferences
      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final city = UserPreferencesUtils.city;
      final deviceId = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;

      // Validate required data
      if (latitude == null || longitude == null || city == null) {
        CustomSnackBar.showError(message: 'Location data not available');
        Get.back();
        return;
      }

      if (deviceId.isEmpty || fcmToken.isEmpty) {
        CustomSnackBar.showError(message: 'Device information not available');
        Get.back();
        return;
      }

      // Create location data
      final locationData = LocationData(
        city: city,
        name: city, // You might want to use a different name if available
        country:
            "Unknown", // You'll need to get this from location service or API
        coordinates: [
          longitude,
          latitude
        ], // Note: [lng, lat] format for GeoJSON
      );

      // Create request model with new structure
      final requestModel = HijriAdjustmentRequestModel(
        deviceId: deviceId,
        fcmId: fcmToken,
        location: locationData,
      );

      log("📤 Making Hijri adjustment API call...");
      log("📤 Request data: ${requestModel.toJson()}");

      // Make API call
      final response = await THttpHelper.post<HijriAdjustmentResponseModel>(
        endpoint: ApiConstants.hijriAdjustment,
        requestData: requestModel.toJson(),
        fromJson: (json) => HijriAdjustmentResponseModel.fromJson(json),
      );

      log("📥 Hijri adjustment response: ${response.message}");
      log("📥 Offset received: ${response.data.offset}");

      // Store the offset received from API response
      await UserPreferencesUtils.storeHijriOffset(response.data.offset);

      // Update the hijri controller with the received offset (if it exists)
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(response.data.offset);
        log("✅ Hijri controller updated with offset: ${response.data.offset}");
      } catch (e) {
        // Controller not found, but offset is already stored in preferences
        log("⚠️ HijriAdjustmentController not found, but offset stored in preferences");
      }

      // Close dialog first
      Get.back();

      // Show success message after dialog is closed
      CustomSnackBar.showSuccess(
          message: 'Hijri calendar adjusted successfully');
    } catch (e) {
      log("❌ Hijri adjustment API error: $e");

      // Store default offset (0) as fallback
      await UserPreferencesUtils.storeHijriOffset(0);

      // Update controller if it exists
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(0);
        log("✅ Hijri controller updated with fallback offset: 0");
      } catch (e) {
        log("⚠️ HijriAdjustmentController not found, but fallback offset stored in preferences");
      }

      // Close dialog first
      Get.back();

      // Show error message after dialog is closed
      CustomSnackBar.showError(message: 'Failed to adjust Hijri calendar: $e');
    }
  }
}
