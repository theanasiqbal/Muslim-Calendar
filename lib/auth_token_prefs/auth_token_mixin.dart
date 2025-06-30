import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

mixin AuthTokenStorage {
  static const String ACCESS_TOKEN = "PREF_KEY_ACCESS_TOKEN";
  static const String REFRESH_TOKEN = "PREF_KEY_REFRESH_TOKEN";
  static const String USER = "PREF_KEY_USER";
  static const String PIN = "PREF_KEY_PIN";
  static const String NAME = "USER_NAME";
  static const String USERID = "USER_ID";
  static const String DISPLAYNAME = "DISPLAY_NAME";
  static const String ISAllREAD = "ISALLREAD";

  Future<Box> openHiveBox(String boxName) async {
    if (!kIsWeb && !Hive.isBoxOpen(boxName)) {
      Hive.init((await getApplicationDocumentsDirectory()).path);
    }
    return await Hive.openBox(boxName);
  }

  void mSetAllNotificationsRead(bool isAllRead) async {
    var box = await openHiveBox(USER);
    box.put(ISAllREAD, isAllRead);
  }

  Future<bool?> mGetAllNotificationsRead() async {
    var box = await openHiveBox(USER);
    var isAllRead = box.get(ISAllREAD);
    return isAllRead ?? false;
  }

  void deleteIsAllRead() async {
    var box = await openHiveBox(USER);
    box.delete(ISAllREAD);
  }

  void mSetDisplayName(var displayName) async {
    var box = await openHiveBox(USER);
    box.put(DISPLAYNAME, displayName);
  }

  Future<String?> mGetDisplayName() async {
    var box = await openHiveBox(USER);
    var displayName = box.get(DISPLAYNAME) as String?;
    return displayName;
  }

  void deleteDisplayName() async {
    var box = await openHiveBox(USER);
    box.delete(DISPLAYNAME);
  }

  void mSetUserId(var id) async {
    var box = await openHiveBox(USER);
    box.put(USERID, id);
  }

  Future<String?> mGetUserId() async {
    var box = await openHiveBox(USER);
    var userId = box.get(USERID) as String?;
    return userId;
  }

  void deleteUserId() async {
    var box = await openHiveBox(USER);
    box.delete(USERID);
  }

  void mSetAccessToken(var accessToken) async {
    var box = await openHiveBox(USER);
    box.put(ACCESS_TOKEN, accessToken);
  }

  Future<String?> mGetAccessToken() async {
    var box = await openHiveBox(USER);
    var accessToken = box.get(ACCESS_TOKEN) as String?;
    return accessToken;
  }

  void deleteAccessToken() async {
    var box = await openHiveBox(USER);
    box.delete(ACCESS_TOKEN);
  }

  void mSetRefreshToken(var refreshToken) async {
    var box = await openHiveBox(USER);
    box.put(REFRESH_TOKEN, refreshToken);
  }

  Future<String?> mGetRefreshToken() async {
    var box = await openHiveBox(USER);
    return box.get(REFRESH_TOKEN) as String?;
  }

  void mDeleteRefreshToken() async {
    var box = await openHiveBox(USER);
    box.delete(REFRESH_TOKEN);
  }

  void mSavePin(String? pin) async {
    var box = await openHiveBox(USER);
    box.put(PIN, pin);
  }

  Future<String?> mGetPin() async {
    var box = await openHiveBox(USER);
    return box.get(PIN) as String?;
  }

  void mDeletePin() async {
    var box = await openHiveBox(USER);
    box.delete(PIN);
  }
}

class AuthTokenStorageImpl with AuthTokenStorage {}
