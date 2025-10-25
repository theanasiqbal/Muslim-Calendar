import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:muslim_calendar/models/auth/signOut/LogOutRequestModel.dart';
import 'package:muslim_calendar/models/more/delete_request_model.dart';
import 'package:muslim_calendar/models/more/update_profile_model.dart';

import '../../../common/widgets/customSnackbar.dart';
import '../../../models/auth/signOut/LogOutResponseModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/api_constants.dart';
import '../../../utils/helpers/user_preference.dart';
import '../../../utils/http/http_client.dart';

class MoreController extends GetxController {
  var isLoading = false.obs;
  var notificationsEnabled = true.obs;
  var isLogIn = false.obs;

  /// New reactive user details
  var userName = ''.obs;
  var userAvatar = ''.obs;

  LogOutResponseModel? logOutResponseModel;

  Future<void> checkAccessToken() async {
    final token = UserPreferencesUtils.getAccessToken;

    if (token == null || token.isEmpty) {
      isLogIn.value = false;
      userName.value = '';
      userAvatar.value = '';
    } else {
      isLogIn.value = true;
      userName.value = UserPreferencesUtils.getName;
      userAvatar.value =
          UserPreferencesUtils.getAvatar; // Ye local saved image hogi
    }
  }

  Future<void> updateProfile({
    required String name,
    File? avatarFile,
  }) async {
    try {
      isLoading.value = true;

      final deviceId = UserPreferencesUtils.getDeviceId;
      final accessToken = UserPreferencesUtils.getAccessToken;

      final uri = Uri.parse(ApiConstants.updateProfile);
      final request = http.MultipartRequest("PUT", uri);

      // Headers
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      });

      // Fields
      request.fields['name'] = name;
      request.fields['device_id'] = deviceId ?? 'unknown-device';

      // ✅ Attach avatar if provided
      if (avatarFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath("avatar", avatarFile.path),
        );
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        CustomSnackBar.showSuccess(
          message: responseData["message"] ?? "Profile updated",
        );

        // ✅ Save updated name
        UserPreferencesUtils.saveName(name);
        userName.value = name;

        // ✅ Save avatar locally if selected
        if (avatarFile != null) {
          UserPreferencesUtils.saveAvatar(avatarFile.path);
          userAvatar.value = avatarFile.path;
        }

        // Navigate back to MoreScreen
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back();
      } else {
        final responseData = jsonDecode(response.body);
        throw responseData["message"] ?? "Failed to update profile";
      }
    } catch (e) {
      CustomSnackBar.showError(message: "Failed to update profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      final deviceId = UserPreferencesUtils.getDeviceId;
      final accessToken = UserPreferencesUtils.getAccessToken;

      final uri = Uri.parse(ApiConstants.changePassword);

      final requestBody = {
        "old_password": oldPassword,
        "new_password": newPassword,
        "device_id": deviceId,
      };

      final response = await http.patch(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        CustomSnackBar.showSuccess(
          message: responseData["message"] ?? "Password changed successfully",
        );

        // Clear all user data and navigate to login screen
        UserPreferencesUtils.clearAllData();
        isLogIn.value = false;
        userName.value = '';
        userAvatar.value = '';

        // Navigate to login screen after a short delay
        await Future.delayed(const Duration(milliseconds: 1000));
        Get.offAllNamed(AppRoutes.loginScreen);
      } else {
        final responseData = jsonDecode(response.body);
        final errorMessage =
            responseData["message"] ?? "Failed to change password";
        CustomSnackBar.showError(message: errorMessage);
      }
    } catch (e) {
      CustomSnackBar.showError(message: "Network error: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;

      final deviceId = UserPreferencesUtils.getDeviceId;

      final requestBody = {
        "device_id": deviceId,
      };

      // Use THttpHelper.delete method
      await THttpHelper.delete<DeleteAccountResponseModel>(
        endpoint: ApiConstants.deleteAccount,
        requestData: requestBody,
        fromJson: (json) => DeleteAccountResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(
        message: "Account deleted successfully",
      );

      // Clear all user data and navigate to login screen
      UserPreferencesUtils.clearAllData();
      isLogIn.value = false;
      userName.value = '';
      userAvatar.value = '';

      // Navigate to login screen after a short delay
      await Future.delayed(const Duration(milliseconds: 1000));
      Get.offAllNamed(AppRoutes.loginScreen);
    } catch (e) {
      CustomSnackBar.showError(
          message: "Failed to delete account: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut({String? deviceId}) async {
    try {
      isLoading.value = true;

      // Use provided deviceId or fallback to stored one
      final deviceID = deviceId ?? await UserPreferencesUtils.getDeviceId;

      // Build request model
      final requestModel =
          LogOutRequestModel(deviceId: deviceID ?? 'unknown-device');

      // Make API call using generic helper
      logOutResponseModel = await THttpHelper.post<LogOutResponseModel>(
        endpoint: ApiConstants.logout,
        requestData: requestModel.toJson(),
        fromJson: (json) => LogOutResponseModel.fromJson(json),
      );

      CustomSnackBar.showSuccess(message: logOutResponseModel!.message);

      // Clear storage + reset local vars
      await UserPreferencesUtils.clearAllData();
      isLogIn.value = false;
      userName.value = '';
      userAvatar.value = '';

      Get.offAllNamed(AppRoutes.loginScreen);
    } catch (e) {
      CustomSnackBar.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
