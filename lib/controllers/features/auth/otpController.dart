/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/otp/VerifyOtpResponseModel.dart';
import '../../../models/auth/otp/VerifyOtpRequestModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/validators/validation.dart';
import '../../../utils/http/http_client.dart';

class OtpController extends GetxController {
  var isLoading = false.obs;
  VerifyOtpResponseModel? verifyOtpResponseModel;
  final email = UserPreferencesUtils.getEmail;
  final TextEditingController otpController = TextEditingController();
  final validationUtils = Get.put(ValidationUtils());

  late bool isResetPass;
  late String forgotEmail;

  Future<void> validateOtp() async {
    final otp = otpController.text.trim();
    final error = validationUtils.validateOtp(otp.toString());
    if (error != null) {
      CustomSnackBar.showError(message: error);
      return;
    }

    // ✅ Fix: Use the correct email based on the flow
    final emailToUse = isResetPass ? forgotEmail : email;

    verifyOtp(
      email: emailToUse, // ✅ Now uses correct email
      code: otp,
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;

      // Build request model
      final requestModel = VerifyOtpRequestModel(
        otp: Otp(
          email: email,
          code: code,
        ),
        deviceDetails: DeviceDetails(
          deviceId: deviceID,
        ),
      );

      // Make API call using generic helper
      verifyOtpResponseModel = await THttpHelper.post<VerifyOtpResponseModel>(
        endpoint: ApiConstants.verifyOtp,
        requestData: requestModel.toJson(),
        fromJson: (json) => VerifyOtpResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: verifyOtpResponseModel!.message);
      print('isResetPass: $isResetPass');
      print('Email used: $email'); // Add this for debugging

      if (isResetPass == true) {
        Get.offAllNamed(
          AppRoutes.resetPassword,
          arguments: {
            "otp": code,
            "email": email,
          },
        );
      } else {
        UserPreferencesUtils.saveID(verifyOtpResponseModel!.data.user.id);
        UserPreferencesUtils.saveAvatar(
            verifyOtpResponseModel!.data.user.avatar ?? '');
        UserPreferencesUtils.saveName(verifyOtpResponseModel!.data.user.name);
        UserPreferencesUtils.saveRefreshToken(
            verifyOtpResponseModel!.data.refreshToken);
        UserPreferencesUtils.saveAccessToken(
            verifyOtpResponseModel!.data.accessToken);
        Get.offAllNamed(AppRoutes.navViews);
      }
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    otpController.dispose();
    super.onClose();
  }
} */

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/otp/VerifyOtpResponseModel.dart';
import '../../../models/auth/otp/VerifyOtpRequestModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/validators/validation.dart';
import '../../../utils/http/http_client.dart';

class OtpController extends GetxController {
  var isLoading = false.obs;
  var isResendLoading = false.obs;
  var canResend = false.obs;
  var remainingTime = 120.obs; // 2 minutes in seconds

  VerifyOtpResponseModel? verifyOtpResponseModel;
  final email = UserPreferencesUtils.getEmail;
  final TextEditingController otpController = TextEditingController();
  final validationUtils = Get.put(ValidationUtils());

  late bool isResetPass;
  late String forgotEmail;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  void startTimer() {
    remainingTime.value = 120; // Reset to 2 minutes
    canResend.value = false;

    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingTime.value > 0) {
        remainingTime.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  String get formattedTime {
    int minutes = remainingTime.value ~/ 60;
    int seconds = remainingTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> validateOtp() async {
    final otp = otpController.text.trim();
    final error = validationUtils.validateOtp(otp.toString());
    if (error != null) {
      CustomSnackBar.showError(message: error);
      return;
    }

    // ✅ Fix: Use the correct email based on the flow
    final emailToUse = isResetPass ? forgotEmail : email;
    verifyOtp(
      email: emailToUse, // ✅ Now uses correct email
      code: otp,
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final osVersion = UserPreferencesUtils.getOsVersion;

      // Build request model
      final requestModel = VerifyOtpRequestModel(
        otp: Otp(
          email: email,
          code: code,
        ),
        deviceDetails: DeviceDetails(
            deviceId: deviceID ?? 'unknown-device', os: osVersion),
      );

      // Make API call using generic helper
      verifyOtpResponseModel = await THttpHelper.post<VerifyOtpResponseModel>(
        endpoint: ApiConstants.verifyOtp,
        requestData: requestModel.toJson(),
        fromJson: (json) => VerifyOtpResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: verifyOtpResponseModel!.message);
      print('isResetPass: $isResetPass');
      print('Email used: $email'); // Add this for debugging

      if (isResetPass == true) {
        Get.offAllNamed(
          AppRoutes.resetPassword,
          arguments: {
            "otp": code,
            "email": email,
          },
        );
      } else {
        UserPreferencesUtils.saveID(verifyOtpResponseModel!.data.user.id);
        UserPreferencesUtils.saveAvatar(
            verifyOtpResponseModel!.data.user.avatar ?? '');
        UserPreferencesUtils.saveName(verifyOtpResponseModel!.data.user.name);
        UserPreferencesUtils.saveRefreshToken(
            verifyOtpResponseModel!.data.refreshToken);
        UserPreferencesUtils.saveAccessToken(
            verifyOtpResponseModel!.data.accessToken);
        UserPreferencesUtils.setOnboardingCompleted(true);
        Get.offAllNamed(AppRoutes.navViews);
      }
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOtp() async {
    if (!canResend.value) return;

    try {
      isResendLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;

      final emailToUse = isResetPass ? forgotEmail : email;

      // Create request body with email
      final requestBody = {
        "email": emailToUse,
        "device_id": deviceID,
      };

      // Make API call to resend OTP
      await THttpHelper.post(
        endpoint:
            ApiConstants.resetOtp, // Add this endpoint to your ApiConstants
        requestData: requestBody,
        fromJson: (json) => json, // Simple response handler
      );

      CustomSnackBar.showSuccess(message: "OTP sent successfully!");

      // Clear the current OTP input
      otpController.clear();

      // Restart the timer
      startTimer();
    } catch (e) {
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isResendLoading.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}
