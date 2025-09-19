/*import 'dart:developer';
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
    Get.offAll(AppRoutes.navViews);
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
} */

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/location_Helper.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';
import '../../../models/hijri_adjustment/hijri_adjustment_request_model.dart';
import '../../../models/hijri_adjustment/hijri_adjustment_response_model.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../views/onBoarding/hijri_date_adjustmentdialog.dart';
import '../../views/onBoarding/location_denied_dialog.dart';
import '../commonControllers/hijri_adjustment_controller.dart';
import '../features/calendar_settings_controller.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationPermissionController extends GetxController
    with WidgetsBindingObserver {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  /// Track if user already pressed Cancel → don’t show denied dialog again
  bool hasCancelled = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Called when app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      print("🔄 App resumed → checking permission status...");
      await _handleResumeCheck();
    }
  }

  Future<void> _handleResumeCheck() async {
    final status = await Permission.location.status;

    if (status.isGranted) {
      print("✅ Permission granted after returning from settings");
      await requestLocationPermission();
    } else if (!hasCancelled &&
        (status.isDenied || status.isPermanentlyDenied)) {
      print("❌ Permission still denied");
      if (Get.isDialogOpen != true) {
        await Get.dialog(
          LocationDeniedDialog(
            onCancel: () async {
              hasCancelled = true; // prevent showing again
              await _showHijriDateDialog();
            },
            onOpenSettings: () async {
              await openAppSettings();
            },
          ),
          barrierDismissible: false,
        );
      }
    }
  }

  /// Main permission + location flow
  Future<void> requestLocationPermission() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      print("📍 Requesting location permission...");

      final position = await LocationService.getCurrentPosition();

      if (position == null) {
        errorMessage.value = 'Location permission denied or unavailable';
        isLoading.value = false;
        print("❌ Location unavailable");

        if (!hasCancelled && Get.isDialogOpen != true) {
          await Get.dialog(
            LocationDeniedDialog(
              onCancel: () async {
                hasCancelled = true;
                await _showHijriDateDialog();
              },
              onOpenSettings: () async {
                await openAppSettings();
              },
            ),
            barrierDismissible: false,
          );
        }
        return;
      }

      print("📍 Position: ${position.latitude}, ${position.longitude}");

      final city = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final country = await LocationService.getCountryFromCoordinates(
        position.latitude,
        position.longitude,
      );

      await UserPreferencesUtils.storeLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: city,
        countryName: country,
      );

      print("✅ Location data stored → checking Hijri adjustment...");
      await _checkHijriAdjustmentAndProceed();
    } catch (e) {
      errorMessage.value = 'Failed to get location: $e';
      print("❌ Location Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<String> _getOsVersion() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return "Android ${androidInfo.version.release}";
  }

  Future<String> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version; // e.g. "1.0.0"
  }

  // Check hijri adjustment and decide whether to show dialog or navigate directly
  Future<void> _checkHijriAdjustmentAndProceed() async {
    try {
      print("📅 Checking hijri adjustment settings...");

      // Get stored data from preferences
      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final city = UserPreferencesUtils.city;
      final country = UserPreferencesUtils.country;
      final deviceId = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;
      final osVersion = await _getOsVersion();
      final appVersion = await _getAppVersion();

      // Validate required data
      if (latitude == null || longitude == null || city == null) {
        CustomSnackBar.showError(message: 'Location data not available');
        isLoading.value = false;
        return;
      }

      if (deviceId.isEmpty || fcmToken.isEmpty) {
        CustomSnackBar.showError(message: 'Device information not available');
        isLoading.value = false;
        return;
      }

      // Create location data
      final locationData = LocationData(
        // city: city,
        // name: city,
        // country: country,
        coordinates: [latitude, longitude], // [lng, lat] format for GeoJSON
      );

      // Create request model for hijri adjustment API
      final requestModel = HijriAdjustmentRequestModel(
        deviceId: deviceId,
        osVersion: osVersion,
        appVersion: appVersion,
        fcmId: fcmToken,
        location: locationData,
      );

      print("📤 Making Hijri adjustment API call to check settings...");
      print("📤 Request data: ${requestModel.toJson()}");
      print("📤 Final request JSON: ${requestModel.toJson()}");
      // Make hijri adjustment API call
      final response = await THttpHelper.post<HijriAdjustmentResponseModel>(
        endpoint: ApiConstants.hijriAdjustment,
        requestData: requestModel.toJson(),
        fromJson: (json) => HijriAdjustmentResponseModel.fromJson(json),
      );

      print("📥 Hijri adjustment response: ${response.message}");
      print("📥 Offset received: ${response.data.offset}");
      print("📥 Default value: ${response.data.defaultValue}");

      // Store the offset received from API response
      await UserPreferencesUtils.storeHijriOffset(response.data.offset);

      // Update the hijri controller with the received offset
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(response.data.offset);
        print(
            "✅ Hijri controller updated with offset: ${response.data.offset}");
      } catch (e) {
        print(
            "⚠️ HijriAdjustmentController not found, but offset stored in preferences");
      }

      // Check if default value is true - if yes, Show popup
      if (response.data.defaultValue == true) {
        print("📱 Default value is true - showing Hijri adjustment dialog");
        // Show Hijri Date Adjustment Dialog
        await _showHijriDateDialog();
      } else {
        print(
            "✅ Default value is false - navigating directly without showing dialog");
        // CustomSnackBar.showSuccess(
        //     message: 'Hijri calendar adjusted successfully');
        _navigateToNextScreen();
      }
    } catch (e) {
      print("❌ Hijri adjustment API error: $e");

      // Store default offset (0) as fallback
      await UserPreferencesUtils.storeHijriOffset(0);

      // Update controller if it exists
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(0);
        print("✅ Hijri controller updated with fallback offset: 0");
      } catch (e) {
        print(
            "⚠️ HijriAdjustmentController not found, but fallback offset stored in preferences");
      }

      // Show error message
      CustomSnackBar.showError(message: 'Failed to adjust Hijri calendar: $e');
      print("Faliingoffset:$e");

      // On API error, show the dialog as fallback
      log("📱 API failed - showing Hijri adjustment dialog as fallback");
      await _showHijriDateDialog();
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
    Get.offAllNamed(AppRoutes.navViews);
  }

  // Skip location permission
  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offAllNamed(AppRoutes.navViews);
  }

  // Handle continue with default from dialog (when dialog is shown)
  Future<void> handleContinueWithDefault() async {
    print("📅 User selected: Continue with Default from diaprint");

    try {
      // Get stored offset (should already be stored from initial API call)
      final storedOffset = UserPreferencesUtils.hijriOffset ?? 0;

      print("📥 Using stored offset: $storedOffset");

      // Update the hijri controller with the stored offset
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(storedOffset);
        print("✅ Hijri controller updated with stored offset: $storedOffset");
      } catch (e) {
        print("⚠️ HijriAdjustmentController not found");
      }

      // // Show success message
      // CustomSnackBar.showSuccess(
      //     message: 'Hijri calendar adjusted successfully');

      // Navigate to next screen
      _navigateToNextScreen();
    } catch (e) {
      print("❌ Error using stored offset: $e");
      CustomSnackBar.showError(
          message: 'Failed to apply Hijri calendar settings');
      _navigateToNextScreen();
    }
  }

  // Handle correct now with custom offset from dialog
  Future<void> handleCorrectNowWithOffset(int selectedOffset) async {
    print(
        "📅 User selected custom offset: $selectedOffset - making calendar correction API call");

    try {
      // Get calendar settings controller
      final calendarController = Get.find<CalendarSettingsController>();

      // Call the updateCalendarCorrection method from CalendarSettingsController
      await calendarController.updateCalendarCorrection(selectedOffset);

      // Navigate to next screen after successful API call
      _navigateToNextScreen();
    } catch (e) {
      print("❌ Calendar correction error: $e");
      CustomSnackBar.showError(message: 'Failed to update calendar correction');

      // Still navigate even on error (you can change this behavior if needed)
      _navigateToNextScreen();
    }
  }
}
