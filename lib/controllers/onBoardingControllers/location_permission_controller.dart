import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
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
import 'package:muslim_calendar/utils/helpers/method_helper.dart';

class LocationPermissionController extends GetxController
    with WidgetsBindingObserver {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  bool hasCancelled = false;
  bool _hasCalledHijriApi = false;
  bool _isProcessingPermission = false; // ✅ Prevent race conditions
  final methodService = MethodService();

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
      // ✅ Add a small delay to ensure settings are applied
      await Future.delayed(Duration(milliseconds: 500));
      await _handleResumeCheck();
    }
  }

  Future<void> _handleResumeCheck() async {
    // ✅ Prevent multiple simultaneous checks
    if (_isProcessingPermission) {
      print("⏳ Already processing permission, skipping...");
      return;
    }

    // ✅ Check location services and permission using Geolocator for accuracy
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    if (serviceEnabled &&
        (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always)) {
      print("✅ Permission granted after returning from settings");
      await requestLocationPermission();
    } else if (!hasCancelled &&
        (!serviceEnabled ||
            permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever)) {
      print("❌ Permission still denied or services disabled");

      // ✅ Close any existing dialogs first
      if (Get.isDialogOpen == true) {
        Get.back();
        await Future.delayed(Duration(milliseconds: 300));
      }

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

  Future<bool> _requestNotificationPermissions() async {
    try {
      print("🔔 Requesting notification permissions...");

      if (Platform.isAndroid) {
        PermissionStatus notificationStatus =
            await Permission.notification.request();
        print("📢 Notification permission: $notificationStatus");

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
        PermissionStatus notificationStatus =
            await Permission.notification.request();
        print("📢 iOS Notification permission: $notificationStatus");

        if (notificationStatus.isGranted || notificationStatus.isLimited) {
          print("✅ iOS notification permissions granted");
          return true;
        } else {
          print("⚠️ iOS notification permissions denied");
          return false;
        }
      }

      return false;
    } catch (e) {
      print("❌ Error requesting notification permissions: $e");
      return false;
    }
  }

  Future<void> _initializeNotifications() async {
    try {
      print("🔔 Initializing notification service...");

      await NotificationService.instance.init(requestPermissionsOnInit: false);

      final permissionsGranted = await _requestNotificationPermissions();

      if (permissionsGranted) {
        await NotificationService.instance.init(requestPermissionsOnInit: true);
        await NotificationService.instance.createNotificationChannel();
        print("✅ Notification service initialized with permissions");
      } else {
        print(
            "⚠️ Notification permissions not granted, notifications may not work");
        await NotificationService.instance
            .init(requestPermissionsOnInit: false);
      }
    } catch (e) {
      print("❌ Failed to initialize notifications: $e");
    }
  }

  Future<void> requestLocationPermission() async {
    // ✅ Prevent multiple simultaneous requests
    if (_isProcessingPermission) {
      print("⏳ Already processing location permission, skipping...");
      return;
    }

    try {
      _isProcessingPermission = true;
      isLoading.value = true;
      errorMessage.value = '';
      print("📍 Requesting location permission...");

      // ✅ Close any open dialogs before requesting location
      if (Get.isDialogOpen == true) {
        print("🚪 Closing existing dialog...");
        Get.back();
        await Future.delayed(Duration(milliseconds: 300));
      }

      final position = await LocationService.getCurrentPosition();

      if (position == null) {
        errorMessage.value = 'Location permission denied or unavailable';
        isLoading.value = false;
        _isProcessingPermission = false;
        print("❌ Location unavailable");

        // ✅ Wait a bit before showing dialog (iOS permission dialog may still be animating)
        await Future.delayed(Duration(milliseconds: 500));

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

      // ✅ If we reach here, location is granted, so reset hasCancelled to false
      hasCancelled = false;

      print("📍 Position: ${position.latitude}, ${position.longitude}");

      final city = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final country = await LocationService.getCountryFromCoordinates(
        position.latitude,
        position.longitude,
      );
      final conventionId = await methodService.getNearestMethodId(
          position.latitude, position.longitude);

      await UserPreferencesUtils.storeLocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: city,
        countryName: country,
      );
      await UserPreferencesUtils.storeConventionId(conventionId);

      await _initializeNotifications();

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
      _isProcessingPermission = false;
    } finally {
      isLoading.value = false;
      _isProcessingPermission = false;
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
        // ✅ Add delay before showing dialog on iOS
        if (Platform.isIOS) {
          await Future.delayed(Duration(milliseconds: 500));
        }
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
    // ✅ Ensure no other dialogs are open
    if (Get.isDialogOpen == true) {
      print("🚪 Closing existing dialog before showing Hijri dialog...");
      Get.back();
      await Future.delayed(Duration(milliseconds: 300));
    }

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
