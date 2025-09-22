// lib/middleware/analytics_middleware.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsMiddleware extends GetMiddleware {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  RouteSettings? redirect(String? route) {
    if (route != null) {
      _analytics.logScreenView(
        screenName: route,
        screenClass: route,
      );
      debugPrint("📊 FirebaseAnalytics: Logged screen view -> $route");
    }
    return super.redirect(route);
  }
}
