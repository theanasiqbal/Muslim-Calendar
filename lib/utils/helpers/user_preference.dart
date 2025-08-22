import 'dart:developer';

import '../local_storage/storage_utility.dart';

class UserPreferencesUtils {
  static final _storage = TLocalStorage();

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

  static String? get city {
    final city = _storage.readData<String>('user_city');
    log("🔍 UserPreferencesUtils.city: $city");
    return city;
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
  }) async {
    log("💾 Storing location data: Lat: $latitude, Lng: $longitude, City: $cityName");

    await _storage.saveData('user_latitude', latitude);
    await _storage.saveData('user_longitude', longitude);
    await _storage.saveData('user_city', cityName);
    await _storage.saveData('location_retrieved', true);

    log("✅ Location data stored successfully");
  }

  static Future<void> storeSchoolOfThought(String school) async {
    log("💾 Storing school of thought: $school");
    await _storage.saveData('school_of_thought', school);
    log("✅ School of thought stored successfully");
  }

  static Future<void> storePractice(String practise) async {
    log("💾 Storing practise of thought: $practise");
    await _storage.saveData('practise', practise);
    log("✅ practise stored successfully");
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

  static Future<void> clearAllData() async {
    log("🗑️ Clearing all user preferences data");
    await _storage.clearAll();
    log("✅ All user preferences cleared");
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
      'hasLocation': hasStoredLocation,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'schoolOfThought': schoolOfThought,
      'schoolOfPractise': schoolOfPractise,
      'calculationMethod': calculationMethod,
      'highLatitudeMethod': highLatitudeMethod,
      'prayerNotifications': prayerNotificationsEnabled,
      'notificationAdvanceTime': notificationAdvanceTime,
    };
  }
}