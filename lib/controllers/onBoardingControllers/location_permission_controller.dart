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
        onCorrectNow: handleCorrectNowWithOffset, // Updated to handle offset
      ),
      barrierDismissible: false, // Prevent dismissing by tapping outside
    );

    // After dialog is closed and hijri adjustment is complete, navigate to next screen
    _navigateToNextScreen();
  }

  // Navigate to the next screen after dialog interaction
  void _navigateToNextScreen() {
    isLoading.value = false; // Ensure loading is stopped
    log("➡️ Navigating to Islamic School Selection");
    Get.offNamed(AppRoutes.islamicSchoolSelection);
  }

  // Skip location permission
  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offNamed(AppRoutes.navViews);
  }

  // Method to handle continue with default
  void handleContinueWithDefault() {
    log("📅 User selected: Continue with Default");
    // Store default offset (0) without API call
    UserPreferencesUtils.storeHijriOffset(0);
    Get.back(); // Close dialog - this will trigger navigation in _showHijriDateDialog
  }

  // Method to handle correct now with selected offset
  Future<void> handleCorrectNowWithOffset(int selectedOffset) async {
    log("📅 User selected: Correct Now with offset: $selectedOffset");

    try {
      // Get stored data from preferences
      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final city = UserPreferencesUtils.city;

      // Validate required data
      if (latitude == null || longitude == null || city == null) {
        CustomSnackBar.showError(message: 'Location data not available');
        Get.back(); // Close dialog
        return;
      }

      // Create request model with new structure
      final requestModel = HijriAdjustmentRequestModel(
        offset: selectedOffset,
        location: LocationData(
          type: "Point",
          coordinates: [longitude, latitude], // GeoJSON format [lng, lat]
          name: city,
          city: city,
          country:
              "Unknown", // You might want to get country from reverse geocoding
        ),
        radius: 0,
        name: city,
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

      // Store the offset in shared preferences
      await UserPreferencesUtils.storeHijriOffset(response.data.offset);

      // Close dialog first
      Get.back();

      // Show success message after dialog is closed
      CustomSnackBar.showSuccess(
          message: 'Hijri calendar adjusted successfully');
    } catch (e) {
      log("❌ Hijri adjustment API error: $e");

      // Store default offset (0) as fallback
      await UserPreferencesUtils.storeHijriOffset(0);

      // Close dialog first
      Get.back();

      // Show error message after dialog is closed
      CustomSnackBar.showError(message: 'Failed to adjust Hijri calendar: $e');
    }
  }
}
