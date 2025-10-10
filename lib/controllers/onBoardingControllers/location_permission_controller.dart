import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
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
import 'package:muslim_calendar/utils/device/device_utility.dart';
import '../../services/notification_service.dart';
import '../../services/prayer_background_service.dart';

class LocationPermissionController extends GetxController
    with WidgetsBindingObserver {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  bool hasCancelled = false;
  bool _hasCalledHijriApi = false;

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
              hasCancelled = true;
              await _showHijriDateDialog(showDropdownOnly: true);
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

  /// ✅ NEW: Request notification permissions after location
  Future<bool> _requestNotificationPermissions() async {
    try {
      print("🔔 Requesting notification permissions...");

      if (Platform.isAndroid) {
        // Request notification permission
        PermissionStatus notificationStatus =
            await Permission.notification.request();
        print("📢 Notification permission: $notificationStatus");

        // Request exact alarm permission (Android 12+)
        PermissionStatus alarmStatus =
            await Permission.scheduleExactAlarm.request();
        print("⏰ Exact alarm permission: $alarmStatus");

        if (notificationStatus.isGranted || notificationStatus.isLimited) {
          print("✅ Notification permissions granted");
          return true;
        } else {
          print("⚠️ Notification permissions denied");
          return false;
        }
      } else if (Platform.isIOS) {
        // iOS handles permissions through the notification service initialization
        print("✅ iOS notification permissions will be requested by service");
        return true;
      }

      return false;
    } catch (e) {
      print("❌ Error requesting notification permissions: $e");
      return false;
    }
  }

  /// Initialize notifications and request permissions
  Future<void> _initializeNotifications() async {
    try {
      print("🔔 Initializing notification service...");

      // Initialize without requesting permissions first
      await NotificationService.instance.init(requestPermissionsOnInit: false);

      // Request notification permissions
      final permissionsGranted = await _requestNotificationPermissions();

      if (permissionsGranted) {
        // Now initialize with permissions
        await NotificationService.instance.init(requestPermissionsOnInit: true);

        // Create notification channel for Android
        await NotificationService.instance.createNotificationChannel();

        print("✅ Notification service initialized with permissions");
      } else {
        print(
            "⚠️ Notification permissions not granted, notifications may not work");
        // Still initialize basic service
        await NotificationService.instance
            .init(requestPermissionsOnInit: false);
      }
    } catch (e) {
      print("❌ Failed to initialize notifications: $e");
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
                await _showHijriDateDialog(showDropdownOnly: true);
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

      // ✅ Initialize notifications AFTER location permission
      await _initializeNotifications();

      // ✅ Fetch and cache 2 weeks of prayer times with notifications
      print("🕌 Fetching 2 weeks of prayer times...");
      await PrayerBackgroundService().cacheTwoWeeksPrayerTimes(
        lat: position.latitude,
        lng: position.longitude,
      );
      print("✅ 2 weeks of prayer times cached and notifications scheduled");

      print("✅ Location data stored → checking Hijri adjustment...");
      await _checkHijriAdjustmentAndProceed();
    } catch (e) {
      errorMessage.value = 'Failed to get location: $e';
      print("❌ Location Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _checkHijriAdjustmentAndProceed() async {
    if (_hasCalledHijriApi) {
      print("🚫 Hijri adjustment API already called, skipping...");
      return;
    }
    _hasCalledHijriApi = true;

    try {
      print("📅 Checking hijri adjustment settings...");

      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final city = UserPreferencesUtils.city;
      final country = UserPreferencesUtils.country;
      final deviceId = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;
      final osVersion = UserPreferencesUtils.getOsVersion;
      final appVersion = UserPreferencesUtils.getAppVersion;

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

      final locationData = LocationData(
        coordinates: [latitude, longitude],
      );

      final requestModel = HijriAdjustmentRequestModel(
        deviceId: deviceId,
        osVersion: osVersion,
        appVersion: appVersion,
        fcmId: fcmToken,
        location: locationData,
      );

      print("📤 Making Hijri adjustment API call...");

      final response = await THttpHelper.post<HijriAdjustmentResponseModel>(
        endpoint: ApiConstants.hijriAdjustment,
        requestData: requestModel.toJson(),
        fromJson: (json) => HijriAdjustmentResponseModel.fromJson(json),
      );

      print("📥 Offset received: ${response.data.offset}");
      print("📥 Default value: ${response.data.defaultValue}");

      await UserPreferencesUtils.storeHijriOffset(response.data.offset);

      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(response.data.offset);
        print("✅ Hijri controller updated");
      } catch (e) {
        print("⚠️ HijriAdjustmentController not found");
      }

      if (response.data.defaultValue == true) {
        print("📱 Showing Hijri adjustment dialog");
        await _showHijriDateDialog();
      } else {
        print("✅ Navigating directly");
        _navigateToNextScreen();
      }
    } catch (e) {
      print("❌ Hijri adjustment API error: $e");
      _hasCalledHijriApi = false;
      await UserPreferencesUtils.storeHijriOffset(0);

      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(0);
      } catch (e) {
        print("⚠️ HijriAdjustmentController not found");
      }

      CustomSnackBar.showError(message: 'Failed to adjust Hijri calendar: $e');
      await _showHijriDateDialog();
    }
  }

  Future<void> _showHijriDateDialog({bool showDropdownOnly = false}) async {
    await Get.dialog(
      HijriDateAdjustmentDialog(
        showDropdownInitially: showDropdownOnly,
        onContinueDefault: handleContinueWithDefault,
        onCorrectNow: handleCorrectNowWithOffset,
      ),
      barrierDismissible: false,
    );
  }

  void _navigateToNextScreen() {
    isLoading.value = false;
    log("➡️ Navigating to main app");
    Get.offAllNamed(AppRoutes.navViews);
  }

  skipForNow() async {
    print("Skipping...");
    await _initializeNotifications();
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offAllNamed(AppRoutes.navViews);
  }

  Future<void> handleContinueWithDefault() async {
    print("📅 User selected: Continue with Default");

    try {
      final storedOffset = UserPreferencesUtils.hijriOffset ?? 0;
      print("📥 Using stored offset: $storedOffset");

      try {
        final hijriController = Get.find<HijriAdjustmentController>();
        await hijriController.setOffset(storedOffset);
        print("✅ Hijri controller updated");
      } catch (e) {
        print("⚠️ HijriAdjustmentController not found");
      }

      _navigateToNextScreen();
    } catch (e) {
      print("❌ Error: $e");
      CustomSnackBar.showError(message: 'Failed to apply settings');
      _navigateToNextScreen();
    }
  }

  Future<void> handleCorrectNowWithOffset(int selectedOffset) async {
    print("📅 User selected custom offset: $selectedOffset");

    try {
      final calendarController = Get.find<CalendarSettingsController>();
      await calendarController.updateCalendarCorrection(selectedOffset);
      _navigateToNextScreen();
    } catch (e) {
      print("❌ Calendar correction error: $e");
      CustomSnackBar.showError(message: 'Failed to update calendar correction');
      _navigateToNextScreen();
    }
  }
}
