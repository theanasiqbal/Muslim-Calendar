import 'dart:developer';
import 'package:get/get.dart';
import 'package:muslim_calendar/models/calendar_correction_request_model.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

import '../../../common/widgets/customSnackbar.dart';
import '../../models/calendar_correction_response_model.dart';
import '../../utils/helpers/location_Helper.dart';
import '../commonControllers/hijri_adjustment_controller.dart';

class CalendarSettingsController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedOffset = 0.obs;

  // Available offset options
  final List<int> offsetOptions = [-2, -1, 0, 1, 2];

  @override
  void onInit() {
    super.onInit();
    _loadCurrentOffset();
  }

  // Load current offset from preferences
  Future<void> _loadCurrentOffset() async {
    final currentOffset = UserPreferencesUtils.hijriOffset ?? 0;
    selectedOffset.value = currentOffset;
    log("📅 Current offset loaded: $currentOffset");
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

// ✅ Update calendar correction (local only, no API)
  Future<void> updateCalendarCorrection(int offset) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      log("📅 Updating calendar correction locally with offset: $offset");

      // Store the offset in shared preferences
      await UserPreferencesUtils.storeHijriOffset(offset);
      log("✅ Offset stored in preferences: $offset");

      // Update selected offset
      selectedOffset.value = offset;

      // Update the hijri controller with the new offset
      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(offset);
        log("✅ Hijri controller updated with offset: $offset");
      } catch (e) {
        // Controller not found, but offset is already stored in preferences
        log("⚠️ HijriAdjustmentController not found, but offset stored in preferences");
      }

      // Show success message
      CustomSnackBar.showSuccess(
        message: 'Calendar correction updated successfully',
      );
    } catch (e) {
      log("❌ Local calendar correction error: $e");
      errorMessage.value = 'Failed to update calendar correction: $e';

      // Show error message
      CustomSnackBar.showError(
        message: 'Failed to update calendar correction',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Get offset display text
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
