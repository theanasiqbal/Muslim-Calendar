import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../auth_token_prefs/auth_token_mixin.dart';
import '../di/service_locator.dart';
import 'app_pin_prefs.dart';
import 'base_web_api.dart';

abstract class BaseRepo<W extends BaseWebApi> {
  final W _webApi = serviceLocator<W>();

  AuthTokenStorage _authTokenStorage = AuthTokenStorageImpl();

  AppPinPrefs _appStatePrefs = AppPinPrefs();

  @protected
  W get webApi => _webApi;

  void setAccessToken(var accessToken) async {
    _authTokenStorage.mSetAccessToken(accessToken);
  }

  void setDisplayName(var displayName) async {
    _authTokenStorage.mSetDisplayName(displayName);
  }

  Future<String?> getDisplayName() async {
    return _authTokenStorage.mGetDisplayName();
  }

  void deleteDisplayName() async {
    _authTokenStorage.deleteDisplayName();
  }

  void setIsAllRead(bool isAllRead) async {
    _authTokenStorage.mSetAllNotificationsRead(isAllRead);
  }

  Future<bool?> getIsAllRead() async {
    return _authTokenStorage.mGetAllNotificationsRead() ?? false;
  }

  void deleteIsAllRead() async {
    _authTokenStorage.deleteIsAllRead();
  }

  void setUserId(var userId) async {
    _authTokenStorage.mSetUserId(userId);
  }

  void deleteUserId() async {
    _authTokenStorage.deleteUserId();
  }

  Future<String?> getUserId() async {
    return _authTokenStorage.mGetUserId();
  }

  Future<String?> getAccessToken() async {
    return _authTokenStorage.mGetAccessToken();
  }

  void deleteAccessToken() async {
    _authTokenStorage.deleteAccessToken();
  }

  void setRefreshToken(var refreshToken) async {
    _authTokenStorage.mSetRefreshToken(refreshToken);
  }

  Future<String?> getRefreshToken() async {
    return _authTokenStorage.mGetRefreshToken();
  }

  void deleteRefreshToken() async {
    _authTokenStorage.mDeleteRefreshToken();
  }

  void mSavePin(String? pin) async {
    _authTokenStorage.mSavePin(pin);
  }

  void mDeletePin() async {
    _authTokenStorage.mDeletePin();
  }

  Future<String?> mGetPin() async {
    return _authTokenStorage.mGetPin();
  }

  void requiresPinRefresh(bool background) {
    _appStatePrefs.requiresPinRefresh(background);
  }

  Future<bool> getRequiresPinRefresh() {
    return _appStatePrefs.getRequiresPinRefresh();
  }

  /// Get the device ID based on the platform
  Future<String> getDeviceId() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo =
            await deviceInfoPlugin.androidInfo;
        return androidInfo.id;
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        return iosInfo.identifierForVendor ?? 'Unknown';
      }
      return 'Unknown platform';
    } catch (e) {
      print('Error getting device ID: $e');
      return 'Error retrieving device ID';
    }
  }

  /// Get the OS version details
  Future<String> getOsVersion() async {
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo =
            await deviceInfoPlugin.androidInfo;
        return 'Android ${androidInfo.version.release} (SDK ${androidInfo.version.sdkInt})';
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        return '${iosInfo.systemName} ${iosInfo.systemVersion}';
      }
      return 'Unknown platform';
    } catch (e) {
      print('Error getting OS version: $e');
      return 'Error retrieving OS version';
    }
  }

  /// Get the app version
  Future<String> getAppVersion() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    } catch (e) {
      print('Error getting app version: $e');
      return 'Error retrieving app version';
    }
  }

  /// Get the app build number
  Future<String> getAppBuildNumber() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.buildNumber;
    } catch (e) {
      print('Error getting app build number: $e');
      return 'Error retrieving app build number';
    }
  }

  /// Get all device and app information in a single Map
  Future<Map<String, String>> getAllDeviceAndAppInfo() async {
    final deviceId = await getDeviceId();
    final osVersion = await getOsVersion();
    final appVersion = await getAppVersion();
    final buildNumber = await getAppBuildNumber();

    return {
      'deviceId': deviceId,
      'osVersion': osVersion,
      'appVersion': appVersion,
      'buildNumber': buildNumber,
    };
  }
}
