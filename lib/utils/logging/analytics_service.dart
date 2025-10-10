// lib/services/analytics_service.dart

/// Minimal no-op analytics service so the app compiles even if you
/// haven't wired a real analytics backend yet.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  Future<void> init() async {
    // TODO: hook up Firebase/other analytics here.
  }

  Future<void> logEvent(
    String name, {
    Map<String, Object?>? parameters,
  }) async {
    // no-op
  }

  Future<void> setUserId(String? id) async {
    // no-op
  }

  Future<void> setUserProperty({
    required String name,
    String? value,
  }) async {
    // no-op
  }

  Future<void> logScreenView(String screenName) async {
    // no-op
  }
}
