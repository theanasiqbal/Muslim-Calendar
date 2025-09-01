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
import '../features/calendar_settings_controller.dart';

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
  }

  // Navigate to the next screen after successful API calls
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

  // Updated method to handle continue with default - now calls hijri adjustment API
  Future<void> handleContinueWithDefault() async {
    log("📅 User selected: Continue with Default - making hijri adjustment API call");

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
        return;
      }

      if (deviceId.isEmpty || fcmToken.isEmpty) {
        CustomSnackBar.showError(message: 'Device information not available');
        return;
      }

      // Create location data
      final locationData = LocationData(
        city: city,
        name: city,
        country: "Unknown", // You might want to get this from location service
        coordinates: [longitude, latitude], // [lng, lat] format for GeoJSON
      );

      // Create request model for hijri adjustment API
      final requestModel = HijriAdjustmentRequestModel(
        deviceId: deviceId,
        fcmId: fcmToken,
        location: locationData,
      );

      log("📤 Making Hijri adjustment API call for default...");
      log("📤 Request data: ${requestModel.toJson()}");

      // Make hijri adjustment API call
      final response = await THttpHelper.post<HijriAdjustmentResponseModel>(
        endpoint: ApiConstants.hijriAdjustment,
        requestData: requestModel.toJson(),
        fromJson: (json) => HijriAdjustmentResponseModel.fromJson(json),
      );

      log("📥 Hijri adjustment response: ${response.message}");
      log("📥 Offset received: ${response.data.offset}");

      // Store the offset received from API response
      await UserPreferencesUtils.storeHijriOffset(response.data.offset);

      // Update the hijri controller with the received offset
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(response.data.offset);
        log("✅ Hijri controller updated with offset: ${response.data.offset}");
      } catch (e) {
        log("⚠️ HijriAdjustmentController not found, but offset stored in preferences");
      }

      // Show success message
      CustomSnackBar.showSuccess(
          message: 'Hijri calendar adjusted successfully');

      // Navigate to next screen after successful API call
      _navigateToNextScreen();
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

      // Show error message
      CustomSnackBar.showError(message: 'Failed to adjust Hijri calendar: $e');

      // Still navigate even on error (you can change this behavior if needed)
      _navigateToNextScreen();
    }
  }

  // Updated method to handle correct now - now calls calendar correction API with selected offset
  Future<void> handleCorrectNowWithOffset(int selectedOffset) async {
    log("📅 User selected offset: $selectedOffset - making calendar correction API call");

    try {
      // Get calendar settings controller
      final calendarController = Get.find<CalendarSettingsController>();

      // Call the updateCalendarCorrection method from CalendarSettingsController
      await calendarController.updateCalendarCorrection(selectedOffset);

      // Navigate to next screen after successful API call
      _navigateToNextScreen();
    } catch (e) {
      log("❌ Calendar correction error: $e");
      CustomSnackBar.showError(message: 'Failed to update calendar correction');

      // Still navigate even on error (you can change this behavior if needed)
      _navigateToNextScreen();
    }
  }
}
