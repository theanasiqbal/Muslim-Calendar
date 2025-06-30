import 'package:shared_preferences/shared_preferences.dart';

class AppPinPrefs {
  static const String _APP_PIN_PREFS = "PREF_KEY_APP_STATE";
  static const String USE_APP_PIN = "PREF_KEY_USE_APP_PIN";

  void requiresPinRefresh(bool requiresPinRefresh) async {
    var mPrefs = await SharedPreferences.getInstance();
    mPrefs.setBool(_APP_PIN_PREFS, requiresPinRefresh);
  }

  Future<bool> getRequiresPinRefresh() async {
    var mPrefs = await SharedPreferences.getInstance();
    return mPrefs.getBool(_APP_PIN_PREFS) ?? false;
  }
}
