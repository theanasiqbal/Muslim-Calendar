import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../di/service_locator.dart';
import 'base_repo.dart';

abstract class BaseViewModel<N, R extends BaseRepo> extends ChangeNotifier {
  bool _showLoading = false;

  R repository = serviceLocator<R>();

  bool get showLoading => _showLoading;

  late N _navigator;

  N getNavigator() => _navigator;

  void setNavigator(N navigator) {
    _navigator = navigator;
  }

  set showLoading(bool value) {
    _showLoading = value;
    notifyListeners();
  }

  Future<String?> getOsVersion() async {
    String os = Platform.operatingSystemVersion;
    return os;
  }

  Future<String?> getAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  printException(e) {
    if (kDebugMode) {
      print(e);
    }
  }

  void clearToken() {
    repository.deleteAccessToken();
    repository.deleteUserId();
    repository.deleteRefreshToken();
    repository.deleteDisplayName();
  }
}
