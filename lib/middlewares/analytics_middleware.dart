import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsMiddleware extends GetMiddleware {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final String? screenClass;

  // To prevent duplicate logging when rebuilding same route
  static String? _lastLoggedRoute;

  AnalyticsMiddleware({this.screenClass});

  @override
  GetPageBuilder? onPageBuildStart(GetPageBuilder? page) {
    final route = Get.currentRoute;

    // Avoid logging the same route twice
    if (route.isNotEmpty && route != _lastLoggedRoute) {
      _lastLoggedRoute = route;

      _analytics.logScreenView(
        screenName: route, // Firebase screen name
        screenClass: screenClass ?? route, // Widget or class name
      );

      debugPrint(
          "📊 FirebaseAnalytics: Logged screen view -> $screenClass ($route)");
    }

    // Must return the page builder so GetX can continue building the page
    return super.onPageBuildStart(page);
  }
}
