import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import 'package:muslim_calendar/models/auth/login/LoginRequestModel.dart';
import 'package:muslim_calendar/models/auth/login/LoginResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  LoginResponseModel? loginResponseModel;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;
      final osVersion = UserPreferencesUtils.getOsVersion;
      final appVersion = UserPreferencesUtils.getAppVersion;

      // Build request model
      final requestModel = LoginRequestModel(
        loginDetails: LoginDetails(
          email: email,
          password: password,
        ),
        deviceDetails: DeviceDetails(
          deviceId: deviceID ?? 'unknown-device',
          fcmId: fcmToken,
          appVersion: appVersion,
          osVersion: osVersion,
        ),
      );

      // Make API call using generic helper
      loginResponseModel = await THttpHelper.post<LoginResponseModel>(
        endpoint: ApiConstants.login,
        requestData: requestModel.toJson(),
        fromJson: (json) => LoginResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: loginResponseModel!.message);
      UserPreferencesUtils.saveID(loginResponseModel!.data.user.id);
      UserPreferencesUtils.saveAvatar(
          loginResponseModel!.data.user.avatar ?? '');
      UserPreferencesUtils.saveName(loginResponseModel!.data.user.name);

      UserPreferencesUtils.saveEmail(email);
      UserPreferencesUtils.saveRefreshToken(
          loginResponseModel!.data.refreshToken);
      UserPreferencesUtils.saveAccessToken(
          loginResponseModel!.data.accessToken);
      UserPreferencesUtils.setOnboardingCompleted(true);

      Get.offAllNamed(AppRoutes.navViews);
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
