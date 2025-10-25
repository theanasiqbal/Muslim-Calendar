import 'dart:developer';
import 'package:get/get.dart';
import 'package:muslim_calendar/models/calendar_correction_request_model.dart';
import 'package:muslim_calendar/models/hijri_adjustment/hijri_adjustment_response_model.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';
import '../../models/hijri_adjustment/hijri_adjustment_request_model.dart'
    as HijriAdjustment;
import '../../../common/widgets/customSnackbar.dart';
import '../../models/calendar_correction_response_model.dart';
import '../../utils/helpers/location_Helper.dart';
import '../commonControllers/hijri_adjustment_controller.dart';

class CalendarSettingsController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedOffset = 0.obs;
  final correctionMode = 'auto'.obs;

  final autoOffset = 0.obs;
  final manualOffset = 0.obs;

  // Available offset options
  final List<int> offsetOptions = [-2, -1, 0, 1, 2];

  @override
  void onInit() {
    super.onInit();
    _loadCurrentSettings();
  }

  // Load current offset from preferences
  Future<void> _loadCurrentSettings() async {
    if (!UserPreferencesUtils.isMigrationCompleted) {
      log("🔄 Migration needed, running migration...");
      await migrateExistingUserSettings();
      return; // Migration already loads the settings
    }

    final currentMode = UserPreferencesUtils.getCalendarCorrectionMode;
    final loadedAutoOffset = UserPreferencesUtils.autoHijriOffset ?? 0;
    final loadedManualOffset = UserPreferencesUtils.manualHijriOffset ?? 0;
    final currentOffset = UserPreferencesUtils.hijriOffset ?? 0;

    autoOffset.value = loadedAutoOffset;
    manualOffset.value = loadedManualOffset;
    correctionMode.value = currentMode;
    selectedOffset.value = currentOffset;
  }

  // Switch between auto and manual modes
  Future<void> updateCorrectionMode(String mode) async {
    try {
      correctionMode.value = mode;
      await UserPreferencesUtils.setCalendarCorrectionMode(mode);

      if (mode == 'auto') {
        // Switch to auto mode - use stored auto offset
        selectedOffset.value = autoOffset.value;
        await UserPreferencesUtils.storeHijriOffset(autoOffset.value);

        // Update hijri controller
        try {
          final hijriController = Get.find<HijriAdjustmentController>();
          await hijriController.setOffset(autoOffset.value);
          log("✅ Switched to auto mode with offset: ${autoOffset.value}");
        } catch (e) {
          log("⚠️ HijriAdjustmentController not found");
        }
      } else {
        // Switch to manual mode - use stored manual offset
        selectedOffset.value = manualOffset.value;
        await UserPreferencesUtils.storeHijriOffset(manualOffset.value);

        // Update hijri controller
        try {
          final hijriController = Get.find<HijriAdjustmentController>();
          await hijriController.setOffset(manualOffset.value);
          log("✅ Switched to manual mode with offset: ${manualOffset.value}");
        } catch (e) {
          log("⚠️ HijriAdjustmentController not found");
        }
      }

      log("📅 Mode switched to: $mode with offset: ${selectedOffset.value}");
    } catch (e) {
      log("❌ Error updating correction mode: $e");
      CustomSnackBar.showError(message: 'Failed to update mode');
    }
  }

  // Set auto offset (called when API returns offset)
  Future<void> setAutoOffset(int offset) async {
    try {
      log("📥 Setting auto offset: $offset");

      autoOffset.value = offset;
      await UserPreferencesUtils.storeAutoHijriOffset(offset);
      await UserPreferencesUtils.storeHijriOffset(offset);
      await UserPreferencesUtils.setCalendarCorrectionMode('auto');

      selectedOffset.value = offset;
      correctionMode.value = 'auto';

      // Update hijri controller
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(offset);
        log("✅ Hijri controller updated with auto offset");
      } catch (e) {
        log("⚠️ HijriAdjustmentController not found");
      }

      log("✅ Auto offset set successfully: $offset");
    } catch (e) {
      log("❌ Error setting auto offset: $e");
    }
  }

  // Update manual offset (called when user selects from dropdown)
  Future<void> updateManualOffset(int offset) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      log("📅 Updating manual offset: $offset");

      manualOffset.value = offset;
      await UserPreferencesUtils.storeManualHijriOffset(offset);
      await UserPreferencesUtils.storeHijriOffset(offset);
      await UserPreferencesUtils.setCalendarCorrectionMode('manual');

      selectedOffset.value = offset;
      correctionMode.value = 'manual';

      // Update hijri controller
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(offset);
        log("✅ Hijri controller updated with manual offset: $offset");
      } catch (e) {
        log("⚠️ HijriAdjustmentController not found");
      }

      CustomSnackBar.showSuccess(
        message: 'Calendar correction updated successfully',
      );
    } catch (e) {
      log("❌ Manual offset update error: $e");
      errorMessage.value = 'Failed to update calendar correction: $e';
      CustomSnackBar.showError(
        message: 'Failed to update calendar correction',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> migrateExistingUserSettings() async {
    try {
// Check if migration already done
      if (UserPreferencesUtils.isMigrationCompleted) {
        log("✅ Migration already completed, skipping...");
        return;
      }

      log("🔄 Starting calendar offset migration for existing user...");

// Get the existing stored offset (if any)
      final storedOffset = UserPreferencesUtils.hijriOffset;
      final storedMode = UserPreferencesUtils.getCalendarCorrectionMode;

      log("📥 Found existing offset: $storedOffset | Mode: $storedMode");

// Fetch auto offset from API for comparison
      final apiOffset = await _fetchAutoOffsetForMigration();

      if (storedOffset == null) {
        log("ℹ️ No existing offset found, setting from API result ($apiOffset)");
        await UserPreferencesUtils.storeAutoHijriOffset(apiOffset);
        await UserPreferencesUtils.storeHijriOffset(apiOffset);
        await UserPreferencesUtils.setCalendarCorrectionMode('auto');
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(apiOffset);

        autoOffset.value = apiOffset;
        selectedOffset.value = apiOffset;
        correctionMode.value = 'auto';
      } else {
        // Compare offsets
        if (storedOffset == apiOffset) {
          log("✅ Stored offset matches API offset ($storedOffset == $apiOffset) → AUTO mode");
          await UserPreferencesUtils.storeAutoHijriOffset(apiOffset);
          await UserPreferencesUtils.setCalendarCorrectionMode('auto');
          final hijriController = Get.find<HijriAdjustmentController>();
          await hijriController.setOffset(apiOffset);

          autoOffset.value = apiOffset;
          selectedOffset.value = apiOffset;
          correctionMode.value = 'auto';
        } else {
          log("⚠️ Stored offset differs from API offset ($storedOffset ≠ $apiOffset) → MANUAL mode");
          await UserPreferencesUtils.storeManualHijriOffset(storedOffset);
          await UserPreferencesUtils.setCalendarCorrectionMode('manual');
          await UserPreferencesUtils.storeAutoHijriOffset(apiOffset);
          final hijriController = Get.find<HijriAdjustmentController>();
          await hijriController.setOffset(storedOffset);

          autoOffset.value = apiOffset;
          manualOffset.value = storedOffset;
          selectedOffset.value = storedOffset;
          correctionMode.value = 'manual';
        }
      }

// Mark migration as completed
      await UserPreferencesUtils.setMigrationCompleted();
      log("✅ Migration completed successfully");
    } catch (e) {
      log("❌ Migration error: $e");
// Even if migration fails, mark as completed to avoid infinite loops
      await UserPreferencesUtils.storeAutoHijriOffset(0);
      await UserPreferencesUtils.storeHijriOffset(0);
      await UserPreferencesUtils.setCalendarCorrectionMode('auto');
      final hijriController = Get.find<HijriAdjustmentController>();
      await hijriController.setOffset(0);

      autoOffset.value = 0;
      selectedOffset.value = 0;
      correctionMode.value = 'auto';
      await UserPreferencesUtils.setMigrationCompleted();
    }
  }

// Modified fetch function: returns offset from API
  Future<int> _fetchAutoOffsetForMigration() async {
    try {
      log("📤 Fetching auto offset for migration...");

      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final city = UserPreferencesUtils.city;
      final deviceId = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;
      final osVersion = UserPreferencesUtils.getOsVersion;
      final appVersion = UserPreferencesUtils.getAppVersion;

      if (latitude == null || longitude == null || city == null) {
        log("⚠️ Location data not available, returning default offset 0");
        return 0;
      }

      final locationData =
          HijriAdjustment.LocationData(coordinates: [latitude, longitude]);

      final requestModel = HijriAdjustment.HijriAdjustmentRequestModel(
        deviceId: deviceId ?? 'unknown-device',
        osVersion: osVersion,
        appVersion: appVersion,
        fcmId: fcmToken,
        location: locationData,
      );

      final response = await THttpHelper.post<HijriAdjustmentResponseModel>(
        endpoint: ApiConstants.hijriAdjustment,
        requestData: requestModel.toJson(),
        fromJson: (json) => HijriAdjustmentResponseModel.fromJson(json),
      );

      final apiOffset = response.data.offset;
      log("📥 Migration: Auto offset received from API: $apiOffset");

      // Try to update hijri controller if available
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(apiOffset);
        log("✅ Hijri controller updated during migration");
      } catch (e) {
        log("⚠️ HijriAdjustmentController not found during migration");
      }

      return apiOffset;
    } catch (e) {
      log("❌ Migration API error: $e");
      return 0; // Fallback to default
    }
  }

  String getOffsetDisplayText(int offset) {
    if (offset == 0) {
      return "0 (Default)";
    } else if (offset > 0) {
      return "+$offset days";
    } else {
      return "$offset days";
    }
  }
}

  // // Update calendar correction with API call
  // Future<void> updateCalendarCorrection(int offset) async {
  //   try {
  //     isLoading.value = true;
  //     errorMessage.value = '';
  //     log("📅 Updating calendar correction with offset: $offset");

  //     // Get stored location data
  //     final latitude = UserPreferencesUtils.latitude;
  //     final longitude = UserPreferencesUtils.longitude;
  //     final city = UserPreferencesUtils.city;
  //     final deviceId = UserPreferencesUtils.getDeviceId;
  //     final fcmToken = UserPreferencesUtils.getFcmToken;

  //     // Validate required data
  //     if (latitude == null || longitude == null || city == null) {
  //       errorMessage.value = 'Location data not available';
  //       CustomSnackBar.showError(message: 'Location data not available');
  //       isLoading.value = false;
  //       return;
  //     }

  //     if (deviceId.isEmpty) {
  //       errorMessage.value = 'Device information not available';
  //       CustomSnackBar.showError(message: 'Device information not available');
  //       isLoading.value = false;
  //       return;
  //     }

  //     final country = await LocationService.getCountryFromCoordinates(
  //       latitude,
  //       longitude,
  //     );

  //     // Create location data for API
  //     final locationData = LocationData(
  //       type: "Point",
  //       coordinates: [latitude, longitude],
  //       name: city,
  //       city: city,
  //       country:
  //           country, // You can enhance this by getting country from location service
  //     );

  //     // Create request model
  //     final requestModel = CalendarCorrectionRequestModel(
  //       deviceId: deviceId,
  //       fcmId: fcmToken.isNotEmpty ? fcmToken : null,
  //       offset: offset,
  //       location: locationData,
  //       radius: 0,
  //       name: city,
  //       country: country,
  //     );

  //     log("📤 Making calendar correction API call...");
  //     log("📤 Request data: ${requestModel.toJson()}");

  //     // Make API call - using hijriAdjustment endpoint as specified
  //     final response = await THttpHelper.post<CalendarCorrectionResponseModel>(
  //       endpoint: ApiConstants.calendarCorrection,
  //       requestData: requestModel.toJson(),
  //       fromJson: (json) => CalendarCorrectionResponseModel.fromJson(json),
  //     );

  //     log("📥 Calendar correction response: ${response.message}");

  //     if (response.statusCode == 201) {
  //       // Update selected offset
  //       selectedOffset.value = offset;

  //       // Store the offset in shared preferences
  //       await UserPreferencesUtils.storeHijriOffset(offset);
  //       log("✅ Offset stored in preferences: $offset");

  //       // Update the hijri controller with the new offset
  //       try {
  //         final hijriController = Get.find<HijriAdjustmentController>();
  //         await hijriController.setOffset(offset);
  //         log("✅ Hijri controller updated with offset: $offset");
  //       } catch (e) {
  //         // Controller not found, but offset is already stored in preferences
  //         log("⚠️ HijriAdjustmentController not found, but offset stored in preferences");
  //       }

  //       // Show success message
  //       CustomSnackBar.showSuccess(
  //           message: 'Calendar correction updated successfully');
  //     } else {
  //       throw Exception('API returned status code: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     log("❌ Calendar correction API error: $e");
  //     errorMessage.value = 'Failed to update calendar correction: $e';
  //     print("AddOffsetError:${e}");

  //     // Show error message
  //     CustomSnackBar.showError(message: 'Failed to update calendar correction');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

// 
