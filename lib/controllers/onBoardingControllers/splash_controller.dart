import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../utils/helpers/user_preference.dart';

class SplashController extends GetxController {
  // Keep only green background - no animation
  final backgroundColor = TColors.primary.obs;
  final logoImage = TImages.darkAppLogo.obs;

  @override
  void onInit() {
    super.onInit();
    _startNavigation();
  }

  void _startNavigation() {
    // Navigate after 2 seconds
    Timer(const Duration(milliseconds: 1500), () async {
      if (UserPreferencesUtils.isOnboardingCompleted) {
        Get.offNamed(AppRoutes.navViews);
      } else {
        Get.offNamed(AppRoutes.languageSelection);
      }
    });
  }
}
