import 'dart:developer';

import '../local_storage/storage_utility.dart';

class UserPreferencesUtils {
  static final _storage = TLocalStorage();

  static List<int> get prayerTimeAdjustments {
    return _storage.readData<List<int>>('prayer_time_adjustments') ??
        [0, 0, 0, 0, 0];
  }

  static set prayerTimeAdjustments(List<int> values) {
    _storage.saveData('prayer_time_adjustments', values);
  }

  // Onboarding Status
  static bool get isOnboardingCompleted {
    final completed = _storage.readData<bool>('onboarding_completed') ?? false;
    log("🔍 UserPreferencesUtils.isOnboardingCompleted: $completed");
    return completed;
  }

  static Future<void> setOnboardingCompleted(bool completed) async {
    log("💾 Storing onboarding completed status: $completed");
    await _storage.saveData('onboarding_completed', completed);
    log("✅ Onboarding status stored successfully");
  }

  // Location Data
  static bool get hasStoredLocation {
    final hasData = _storage.readData<bool>('location_retrieved') ?? false;
    log("🔍 UserPreferencesUtils.hasStoredLocation: $hasData");
    return hasData;
  }

  static double? get latitude {
    final lat = _storage.readData<double>('user_latitude');
    log("🔍 UserPreferencesUtils.latitude: $lat");
    return lat;
  }

  static double? get longitude {
    final lng = _storage.readData<double>('user_longitude');
    log("🔍 UserPreferencesUtils.longitude: $lng");
    return lng;
  }

  static String get city {
    final city = _storage.readData<String>('user_city');
    log("🔍 UserPreferencesUtils.city: $city");
    return city.toString();
  }

  static String get country {
    final country = _storage.readData<String>('user_country');
    log("🔍 UserPreferencesUtils.country: $country");
    return country.toString();
  }

  // School of Sunni Shia (Madhab)
  static String? get schoolOfThought {
    final school = _storage.readData<String>('school_of_thought');
    log("🔍 UserPreferencesUtils.schoolOfThought: $school");
    return school;
  }

  // School of Practise (Hanafi / Shafi / Hambali )
  static String? get schoolOfPractise {
    final practise = _storage.readData<String>('practise');
    log("🔍 UserPreferencesUtils.schoolOfPractise: $practise");
    return practise;
  }

  // Calculation Method
  static String? get calculationMethod {
    final method = _storage.readData<String>('calculation_method');
    log("🔍 UserPreferencesUtils.calculationMethod: $method");
    return method;
  }

  // High Latitude Method
  static String? get highLatitudeMethod {
    final method = _storage.readData<String>('high_latitude_method');
    log("🔍 UserPreferencesUtils.highLatitudeMethod: $method");
    return method;
  }

  // Notification Preferences
  static bool get prayerNotificationsEnabled {
    final enabled = _storage.readData<bool>('prayer_notifications') ?? true;
    log("🔍 UserPreferencesUtils.prayerNotificationsEnabled: $enabled");
    return enabled;
  }

  static int get notificationAdvanceTime {
    final time = _storage.readData<int>('notification_advance_time') ?? 15;
    log("🔍 UserPreferencesUtils.notificationAdvanceTime: $time minutes");
    return time;
  }

  // Storage Methods
  static Future<void> storeLocationData({
    required double latitude,
    required double longitude,
    required String cityName,
    required String countryName,
  }) async {
    log("💾 Storing location data: Lat: $latitude, Lng: $longitude, City: $cityName, Country: $countryName");

    await _storage.saveData('user_latitude', latitude);
    await _storage.saveData('user_longitude', longitude);
    await _storage.saveData('user_city', cityName);
    await _storage.saveData('user_country', countryName);
    await _storage.saveData('location_retrieved', true);

    log("✅ Location data stored successfully");
  }

  static Future<void> storeSchoolOfThought(String school) async {
    log("💾 Storing school of thought: $school");
    await _storage.saveData('school_of_thought', school);
    log("✅ School of thought stored successfully");
  }

  static Future<void> setLanguage(String language) async {
    await _storage.saveData('language', language);
  }

  static String? get getLanguage {
    final language = _storage.readData<String>('language'); // must be sync
    return language;
  }

  static Future<void> setCountry(String country) async {
    await _storage.saveData('country', country);
  }

  static String? get getcountry {
    final Country = _storage.readData<String>('country');
    return Country;
  }

  static Future<void> storePractice(String practise) async {
    log("💾 Storing practise of thought: $practise");
    await _storage.saveData('practise', practise);
    log("✅ practise stored successfully");
  }

  static String? get getPractice {
    final practice = _storage.readData<String>('practise');
    return practice;
  }

  static Future<void> storePracticeLabel(String practise) async {
    await _storage.saveData('practise_label', practise);
  }

  static String? get getPracticeLabel {
    final practice = _storage.readData<String>('practise_label');
    return practice;
  }

  static Future<void> storeCalculationMethod(String method) async {
    log("💾 Storing calculation method: $method");
    await _storage.saveData('calculation_method', method);
    log("✅ Calculation method stored successfully");
  }

  static Future<void> storeHighLatitudeMethod(String method) async {
    log("💾 Storing high latitude method: $method");
    await _storage.saveData('high_latitude_method', method);
    log("✅ High latitude method stored successfully");
  }

  static Future<void> storeNotificationPreferences({
    required bool enabled,
    required int advanceTimeMinutes,
  }) async {
    log("💾 Storing notification preferences: Enabled: $enabled, Advance: $advanceTimeMinutes minutes");

    await _storage.saveData('prayer_notifications', enabled);
    await _storage.saveData('notification_advance_time', advanceTimeMinutes);

    log("✅ Notification preferences stored successfully");
  }

  static String get getOsVersion {
    final osVersion = _storage.readData<String>('os_version');
    log("🔍 UserPreferencesUtils.osVersion: $osVersion");
    return osVersion.toString();
  }

  static Future<void> saveOsVersion(String osVersion) async {
    await _storage.saveData('os_version', osVersion);
    log("✅ os_version stored successfully");
  }

  static String get getAppVersion {
    final appVersion = _storage.readData<String>('app_version');
    log("🔍 UserPreferencesUtils.appVersion: $appVersion");
    return appVersion.toString();
  }

  static Future<void> saveAppVersion(String appVersion) async {
    await _storage.saveData('app_version', appVersion);
    log("✅ app_version stored successfully");
  }

  static Future<void> saveDeviceId(String deviceId) async {
    await _storage.saveData('device_id', deviceId);
    log("✅ device_id stored successfully");
  }

  static String? get getDeviceId {
    final deviceId = _storage.readData<String>('device_id');
    print("🔍 Raw deviceId from storage: $deviceId");
    print("🔍 Type of deviceId: ${deviceId.runtimeType}");
    print("🔍 Is deviceId null? ${deviceId == null}");
    return deviceId;
  }

  static Future<void> saveFcmToken(String fcmToken) async {
    await _storage.saveData('fcm_token', fcmToken);
    print("✅ FcmToken stored successfully");
  }

  static String get getFcmToken {
    final fcmToken = _storage.readData<String>('fcm_token');
    log("🔍 UserPreferencesUtils.fcmToken: $fcmToken");
    return fcmToken.toString();
  }

  static Future<void> saveEmail(String email) async {
    await _storage.saveData('email', email);
    log("✅ email stored successfully");
  }

  static String get getEmail {
    final email = _storage.readData<String>('email');
    log("🔍 UserPreferencesUtils.email: $email");
    return email.toString();
  }

  static Future<void> saveID(String id) async {
    await _storage.saveData('id', id);
    log("✅ id stored successfully");
  }

  static String get getID {
    final id = _storage.readData<String>('id');
    log("🔍 UserPreferencesUtils.id: $id");
    return id.toString();
  }

  static Future<void> saveName(String name) async {
    await _storage.saveData('name', name);
    log("✅ name stored successfully");
  }

  static String get getName {
    final name = _storage.readData<String>('name');
    log("🔍 UserPreferencesUtils.name: $name");
    return name.toString();
  }

  static Future<void> saveAvatar(String avatarPath) async {
    const baseUrl = "https://dev.muslimcalendar.app/";

    // If it's already a full URL, don’t duplicate
    final avatarUrl =
        avatarPath.startsWith("http") ? avatarPath : "$baseUrl$avatarPath";

    await _storage.saveData('avatar', avatarUrl);
    log("✅ Avatar saved to SharedPrefs: $avatarUrl");
  }

  static String get getAvatar {
    final avatar = _storage.readData<String>('avatar');
    log("🔍 UserPreferencesUtils.avatar: $avatar");
    return avatar.toString();
  }

  static Future<void> saveAccessToken(String accessToken) async {
    await _storage.saveData('accessToken', accessToken);
    log("✅ AccessToken Stored Successfully");
  }

  static String? get getAccessToken {
    final accessToken = _storage.readData<String>('accessToken');
    log("🔍 UserPreferencesUtils.accessToken: $accessToken");
    return accessToken; // return nullable directly
  }

  static Future<void> saveRefreshToken(String refreshToken) async {
    await _storage.saveData('refreshToken', refreshToken);
    log("✅ Refresh Token Stored Successfully");
  }

  static String get getRefreshToken {
    final refreshToken = _storage.readData<String>('refreshToken');
    log("🔍 UserPreferencesUtils.refreshToken: $refreshToken");
    return refreshToken.toString();
  }

  // Hijri Offset
  // Auto offset (from API)
  static Future<void> storeAutoHijriOffset(int offset) async {
    log("💾 Storing auto hijri offset: $offset");
    await _storage.saveData('auto_hijri_offset', offset);
    log("✅ Auto hijri offset stored successfully");
  }

  static int? get autoHijriOffset {
    final offset = _storage.readData<int>('auto_hijri_offset');
    log("🔍 UserPreferencesUtils.autoHijriOffset: $offset");
    return offset;
  }

// Manual offset (user selected)
  static Future<void> storeManualHijriOffset(int offset) async {
    log("💾 Storing manual hijri offset: $offset");
    await _storage.saveData('manual_hijri_offset', offset);
    log("✅ Manual hijri offset stored successfully");
  }

  static int? get manualHijriOffset {
    final offset = _storage.readData<int>('manual_hijri_offset');
    log("🔍 UserPreferencesUtils.manualHijriOffset: $offset");
    return offset;
  }

// Calendar correction mode
  static Future<void> setCalendarCorrectionMode(String mode) async {
    log("💾 Setting calendar correction mode: $mode");
    await _storage.saveData('calendar_mode', mode);
    log("✅ Calendar mode stored successfully");
  }

  static String get getCalendarCorrectionMode {
    final mode = _storage.readData<String>('calendar_mode');
    log("🔍 UserPreferencesUtils.getCalendarCorrectionMode: $mode");
    return mode ?? 'auto'; // Default to 'auto'
  }

// Keep existing hijriOffset for active offset
  static int? get hijriOffset {
    final offset = _storage.readData<int>('hijri_offset');
    log("🔍 UserPreferencesUtils.hijriOffset: $offset");
    return offset;
  }

  static Future<void> storeHijriOffset(int offset) async {
    log("💾 Storing hijri offset: $offset");
    await _storage.saveData('hijri_offset', offset);
    log("✅ Hijri offset stored successfully");
  }

  static Future<void> setMigrationCompleted() async {
    await _storage.saveData('calendar_migration', true);
    log("✅ Calendar offset migration completed");
  }

  static bool get isMigrationCompleted {
    final completed = _storage.readData<bool>('calendar_migration');
    return completed ?? false;
  }

  static Future<void> clearAllData() async {
    log("🗑️ Clearing all user preferences data");
    await _storage.clearAll();
    log("✅ All user preferences cleared");
  }

  // 🔹 Prayer Time Convention (NEW)
  static String? get conventionId {
    final id = _storage.readData<String>('prayer_convention_id');
    log("🔍 UserPreferencesUtils.conventionId: $id");
    return id;
  }

  static Future<void> storeConventionId(String id) async {
    log("💾 Storing prayer time convention: $id");
    await _storage.saveData('prayer_convention_id', id);
    log("✅ Convention stored successfully");
  }

  static Future<void> clearLocationData() async {
    log("🗑️ Clearing location data only");
    await _storage.removeData('user_latitude');
    await _storage.removeData('user_longitude');
    await _storage.removeData('user_city');
    await _storage.removeData('location_retrieved');
    log("✅ Location data cleared");
  }

  // Helper method to get all stored preferences
  static Map<String, dynamic> getAllPreferences() {
    return {
      'onboardingCompleted': isOnboardingCompleted,
      'fcmId': getFcmToken,
      'deviceId': getDeviceId,
      'accessToken': getAccessToken,
      'refreshToken': getRefreshToken,
      'hasLocation': hasStoredLocation,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'hijriOffset': hijriOffset,
      'schoolOfThought': schoolOfThought,
      'schoolOfPractise': schoolOfPractise,
      'calculationMethod': calculationMethod,
      'highLatitudeMethod': highLatitudeMethod,
      'prayerNotifications': prayerNotificationsEnabled,
      'notificationAdvanceTime': notificationAdvanceTime,
    };
  }

  static bool isUserLoggedIn() {
    final accessToken = getAccessToken;
    final userId = getID; // make sure you have a similar getter for user ID

    return accessToken != null &&
        accessToken.isNotEmpty &&
        userId != null &&
        userId.isNotEmpty;
  }
}
