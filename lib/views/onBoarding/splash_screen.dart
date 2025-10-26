import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/commonControllers/hijri_adjustment_controller.dart';
import 'package:muslim_calendar/controllers/features/event_controller/eventController.dart';
import '../../controllers/onBoardingControllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});
  final controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {
    return Obx(() => AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      color: controller.backgroundColor.value,
      child: Center(
        child: Image.asset(
          controller.logoImage.value,
          height: 120,
        ),
      ),
    ));
  }
}
