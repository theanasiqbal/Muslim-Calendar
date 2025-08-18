import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/customSnackbar.dart';
import '../../common/widgets/onBoarding/buildHeaderText.dart';
import '../../common/widgets/onBoarding/onBoardingIcon.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/onBoardingControllers/location_permission_controller.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/image_strings.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LocationPermissionController());
    final buttonController1 = Get.put(ActionButtonController(), tag: 'btn1');
    final buttonController2 = Get.put(ActionButtonController(), tag: 'btn2');
    return Scaffold(
      backgroundColor: TColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const Spacer(flex: 2),
               HeaderTextWidget(
                title: 'onBoardingTitle1'.tr,
                subtitle: 'onBoardingSubTitle1'.tr,
              ),
              const Spacer(flex: 3),
              const LocationIconWidget(
                src: TImages.noCountry,
              ),
              const Spacer(flex: 3),
              ActionButtonWidget(
                backgroundColor: TColors.buttonPrimary,
                title: 'onBoardingButtonTitle1'.tr,
                onPressed: () async {
                  await controller.requestLocationPermission();
                  CustomSnackBar.showSuccess( message: 'Location permission enabled');
                },
                controller: Get.find(tag: 'btn1'),
              ),
              const SizedBox(height: 8),
              ActionButtonWidget(
                backgroundColor: TColors.white,
                textColor: TColors.black,
                title: 'skip'.tr,
                onPressed: () async {
                  await controller.skipForNow();
                },
                controller: Get.find(tag: 'btn2'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () {
          // You can trigger controller.askPermission();
          // controller.requestLocationPermission();
        },
        child: const Text(
          '',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }


}
