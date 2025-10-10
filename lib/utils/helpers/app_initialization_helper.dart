// file: lib/utils/helpers/app_initialization_helper.dart
import 'dart:developer';
import '../../services/notification_service.dart';
import '../../services/prayer_background_service.dart';
import '../helpers/user_preference.dart';

/// Helper class to handle app initialization tasks
class AppInitializationHelper {
  /// Initialize services and check for cache refresh
  /// Call this in your main.dart or app startup
  static Future<void> initialize() async {
    try {
      log("🚀 Initializing app services...");

      // Initialize notification service (without requesting permissions)
      // Permissions should already be granted from onboarding
      await NotificationService.instance.init(requestPermissionsOnInit: false);
      log("✅ Notification service initialized");

      // Check if user has completed onboarding
      final hasCompletedOnboarding = UserPreferencesUtils.isOnboardingCompleted;

      if (!hasCompletedOnboarding) {
        log("⏭️ Onboarding not completed, skipping cache check");
        return;
      }

      // Check if we have location data
      if (!UserPreferencesUtils.hasStoredLocation) {
        log("⏭️ No stored location, skipping cache check");
        return;
      }

      final lat = UserPreferencesUtils.latitude;
      final lng = UserPreferencesUtils.longitude;

      if (lat == null || lng == null) {
        log("⏭️ Invalid location data, skipping cache check");
        return;
      }

      // Check if cache needs refresh
      final backgroundService = PrayerBackgroundService();
      final needsRefresh = await backgroundService.needsCacheRefresh();

      if (needsRefresh) {
        log("🔄 Cache is old or missing, refreshing 2 weeks of prayer times...");
        await backgroundService.cacheTwoWeeksPrayerTimes(
          lat: lat,
          lng: lng,
        );
        log("✅ Cache refreshed successfully");
      } else {
        log("✅ Cache is up to date");
      }
    } catch (e) {
      log("❌ Error during app initialization: $e");
    }
  }

  /// Force refresh the prayer cache
  /// Call this when user updates settings that affect prayer times
  static Future<void> forceRefreshCache() async {
    try {
      if (!UserPreferencesUtils.hasStoredLocation) {
        log("⏭️ No stored location for cache refresh");
        return;
      }

      final lat = UserPreferencesUtils.latitude;
      final lng = UserPreferencesUtils.longitude;

      if (lat == null || lng == null) {
        log("⏭️ Invalid location data for cache refresh");
        return;
      }

      log("🔄 Force refreshing prayer cache...");
      await PrayerBackgroundService().cacheTwoWeeksPrayerTimes(
        lat: lat,
        lng: lng,
      );
      log("✅ Cache force refreshed");
    } catch (e) {
      log("❌ Error force refreshing cache: $e");
    }
  }
}
