import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/login/loginResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class ResetPasswordController extends GetxController {
  var isLoading = false.obs;
  LoginResponseModel? loginResponseModel;

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;

      // Instead of ResetPasswordRequestModel, directly send fields
      final requestData = {
        "email": email,
        "otp": otp,
        "device_id": deviceID,
        "password": password,
      };

      // Make API call expecting LoginResponseModel
      loginResponseModel = await THttpHelper.post<LoginResponseModel>(
        endpoint: ApiConstants.resetPassword,
        requestData: requestData,
        fromJson: (json) => LoginResponseModel.fromJson(json),
      );

      /// ✅ Save login details same as login flow
      final user = loginResponseModel!.data.user;
      final accessToken = loginResponseModel!.data.accessToken;
      final refreshToken = loginResponseModel!.data.refreshToken;

      UserPreferencesUtils.saveAccessToken(accessToken);
      UserPreferencesUtils.saveRefreshToken(refreshToken);
      UserPreferencesUtils.saveName(user.name);
      UserPreferencesUtils.saveEmail(user.email);
      if (user.avatar != null) {
        UserPreferencesUtils.saveAvatar(user.avatar);
      }

      CustomSnackBar.showSuccess(message: loginResponseModel!.message);

      /// Navigate to Home (same as login)
      Get.offAllNamed(AppRoutes.navViews);
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
