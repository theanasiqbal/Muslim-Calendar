import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/resetPassword/resetPasswordRequestModel.dart';
import 'package:muslim_calendar/models/auth/resetPassword/resetPasswordResponseModel.dart';
import '../../../models/auth/register/registerRequestModel.dart';
import '../../../models/auth/register/registerResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class ResetPasswordController extends GetxController {
  var isLoading = false.obs;
  ResetPasswordResponseModel? resetPasswordResponseModel;

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      // final fcmToken = UserPreferencesUtils.getDeviceId;

      // Build request model
      final requestModel = ResetPasswordRequestModel(
        otp: otp,
        email: email,
        deviceId: deviceID,
        password: password,
      );

      // Make API call using generic helper
      resetPasswordResponseModel =
          await THttpHelper.post<ResetPasswordResponseModel>(
        endpoint: ApiConstants.resetPassword,
        requestData: requestModel.toJson(),
        fromJson: (json) => ResetPasswordResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: resetPasswordResponseModel!.message);
      Get.offAllNamed(AppRoutes.loginScreen);
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
