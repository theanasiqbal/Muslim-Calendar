import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../utils/helpers/user_preference.dart';

class SplashController extends GetxController {
  final backgroundColor = TColors.primary.obs;
  final logoImage = TImages.darkAppLogo.obs;

  @override
  void onInit() {
    super.onInit();
    _startAnimationAndNavigation();
  }

  void _startAnimationAndNavigation() {
    Timer(const Duration(seconds: 2), () {
      backgroundColor.value = Colors.white;
      logoImage.value = TImages.lightAppLogo;
    });

    Timer(const Duration(seconds: 4), () async {
      // Check if onboarding is completed
      if (UserPreferencesUtils.isOnboardingCompleted) {
        Get.offNamed(AppRoutes.navViews);
      } else {
        Get.offNamed(AppRoutes.languageSelection);
      }
    });
  }
}
