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
}
