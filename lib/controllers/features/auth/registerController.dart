import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/customSnackbar.dart';
import '../../../models/auth/register/registerRequestModel.dart';
import '../../../models/auth/register/registerResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class RegisterController extends GetxController {
  var isLoading = false.obs;
  RegisterResponseModel? registerResponse;

  Future<void> register({
    required String email,
    required String name,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final latitude = UserPreferencesUtils.latitude;
      final longitude = UserPreferencesUtils.longitude;
      final deviceID = UserPreferencesUtils.getDeviceId;
      final fcmToken = UserPreferencesUtils.getFcmToken;
      final osVersion = UserPreferencesUtils.getOsVersion;
      final appVersion = UserPreferencesUtils.getAppVersion;
      final schoolOfThought = UserPreferencesUtils.getPracticeLabel;
      final language = UserPreferencesUtils.getLanguage;
      final country = await UserPreferencesUtils.getcountry;

      print('📱 Device ID: $deviceID');
      print('🔔 FCM Token: $fcmToken');
      print('📲 OS Version: $osVersion');
      print('🆚 App Version: $appVersion');
      print('🕌 School of Thought: $schoolOfThought');
      print('🌐 Language: $language');
      print('🏳️ Country: $country');
      // Build request model
      final requestModel = RegisterRequestModel(
        userDetails: UserDetails(
          email: email,
          name: name,
          password: password,
          latitude: latitude ?? 0.0,
          longitude: longitude ?? 0.0,
          language: language ?? '',
          schoolOfThought: schoolOfThought ?? '',
          country: country ?? '',
        ),
        deviceDetails: DeviceDetails(
          deviceId: deviceID ?? 'unknown-device',
          fcmId: fcmToken,
          appVersion: appVersion,
          osVersion: osVersion,
        ),
      );

      // Make API call using generic helper
      registerResponse = await THttpHelper.post<RegisterResponseModel>(
        endpoint: ApiConstants.register,
        requestData: requestModel.toJson(),
        fromJson: (json) => RegisterResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: registerResponse!.message);
      UserPreferencesUtils.saveEmail(email);

      Get.offNamed(AppRoutes.otpScreen);
    } catch (e) {
      isLoading.value = false;
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
