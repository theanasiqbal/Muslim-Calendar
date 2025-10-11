class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  /// Example: call AnalyticsService.trackScreen("HomeScreen");
  static Future<void> trackScreen(String screenName) async {
    // For now just a no-op
    print("Tracking screen: $screenName");
  }

  static Future<void> logEvent(
    String name, {
    Map<String, Object?>? parameters,
  }) async {
    // For now just a no-op
    print("Logging event: $name");
  }

  static Future<void> setUserId(String? id) async {
    // no-op
  }

  static Future<void> setUserProperty({
    required String name,
    String? value,
  }) async {
    // no-op
  }
}
