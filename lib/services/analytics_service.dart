import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Track a screen view (use for tabs or manually tracked pages)
  static Future<void> trackScreen(String screenName,
      {String? screenClass}) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );

      if (kDebugMode) {
        debugPrint(
            "📊 FirebaseAnalytics: Logged screen view -> $screenClass ($screenName)");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Analytics trackScreen error: $e");
    }
  }

  /// Log a custom event (for button clicks, etc.)
  static Future<void> logEvent(
    String name, {
    Map<String, Object?>? parameters,
  }) async {
    try {
      // Convert nullable map to a non-nullable Map<String, Object>
      final safeParams = parameters == null
          ? <String, Object>{}
          : parameters.map((k, v) => MapEntry(k, v ?? ''));

      await _analytics.logEvent(name: name, parameters: safeParams);

      if (kDebugMode) {
        debugPrint("🎯 FirebaseAnalytics: Event logged -> $name $safeParams");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Analytics logEvent error: $e");
    }
  }

  /// Associate a user ID (optional)
  static Future<void> setUserId(String? id) async {
    try {
      await _analytics.setUserId(id: id);
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Analytics setUserId error: $e");
    }
  }

  /// Set a user property (e.g., user_type = driver)
  static Future<void> setUserProperty({
    required String name,
    String? value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Analytics setUserProperty error: $e");
    }
  }
}
