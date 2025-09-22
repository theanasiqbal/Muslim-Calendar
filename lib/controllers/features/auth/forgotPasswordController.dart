import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/forgotPassword/ForgotPasswordRequestModel.dart';
import 'package:muslim_calendar/models/auth/forgotPassword/ForgotPasswordResponseModel.dart';
import 'package:muslim_calendar/models/auth/login/LoginRequestModel.dart';
import 'package:muslim_calendar/models/auth/login/LoginResponseModel.dart';
import 'package:muslim_calendar/views/auth/forgotPassword.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class ForgotPasswordController extends GetxController {
  var isLoading = false.obs;
  ForgotPasswordResponseModel? forgotPasswordResponseModel;
  final deviceID = UserPreferencesUtils.getDeviceId;

  Future<void> forgotPassword({
    required String email,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;

      // Build request model
      final requestModel = ForgotPasswordRequestModel(
        email: email,
        deviceId: deviceID,
      );

      // Make API call using generic helper
      forgotPasswordResponseModel =
          await THttpHelper.post<ForgotPasswordResponseModel>(
        endpoint: ApiConstants.forgotPassword,
        requestData: requestModel.toJson(),
        fromJson: (json) => ForgotPasswordResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: forgotPasswordResponseModel!.message);
      Get.offNamed(
        AppRoutes.otpScreen,
        arguments: {
          "isResetPass": true,
          "email": email,
        },
      );
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
