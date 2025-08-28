import 'package:get/get.dart';
import 'package:muslim_calendar/models/auth/signOut/LogOutRequestModel.dart';

import '../../../common/widgets/customSnackbar.dart';
import '../../../models/auth/signOut/LogOutResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/helper_functions.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class MoreController extends GetxController {
  var isLoading = true.obs;
  var notificationsEnabled = true.obs;
  var isLogIn = false.obs;
  LogOutResponseModel? logOutResponseModel;

  Future<void> checkAccessToken() async {
    final token = UserPreferencesUtils.getAccessToken;

    if (token == null || token.isEmpty) {
      isLogIn.value = false; // not logged in
    } else {
      isLogIn.value = true; // logged in
    }
  }

  Future<void> signOut() async {
    try {
      isLoading.value = true;
      final deviceID = UserPreferencesUtils.getDeviceId;
      // final fcmToken = UserPreferencesUtils.getDeviceId;

      // Build request model
      final requestModel = LogOutRequestModel(deviceId: deviceID);

      // Make API call using generic helper
      logOutResponseModel = await THttpHelper.post<LogOutResponseModel>(
        endpoint: ApiConstants.logout,
        requestData: requestModel.toJson(),
        fromJson: (json) => LogOutResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: logOutResponseModel!.message);
      UserPreferencesUtils.clearAllData();
      Get.offAllNamed(AppRoutes.loginScreen);
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
