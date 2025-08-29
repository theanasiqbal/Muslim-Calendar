import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/onBoarding/buildHeaderText.dart';
import '../../common/widgets/customDropDrown.dart';
import '../../common/widgets/onBoarding/onBoardingIcon.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/onBoardingControllers/language_controller.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/image_strings.dart';
import '../../utils/constants/text_strings.dart';

class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LanguageController());
    final buttonController1 = Get.put(ActionButtonController(), tag: 'btn1');
    final buttonController2 = Get.put(ActionButtonController(), tag: 'btn2');

    return Scaffold(
      backgroundColor: TColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            children: [
              const Spacer(flex: 1),
              HeaderTextWidget(
                title: 'onBoardingTitle3'.tr,
                subtitle: 'onBoardingSubTitle3'.tr,
              ),
              const Spacer(flex: 1),
              const LocationIconWidget(
                src: TImages.tree,
              ),
              const Spacer(flex: 1),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'languageSelect'.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium!
                      .copyWith(color: TColors.white),
                ),
              ),
              const SizedBox(
                height: 5,
              ),
              CustomDropdownWithImage(
                color: TColors.white,
                selectedValue: controller.selectedLanguage,
                items: controller.languages,
                hintText: 'tSelect'.tr,
                onChanged: (value) {
                  print(value);
                  if (value != null) controller.setLanguage(value: value);
                },
              ),
              const Spacer(flex: 1),
              ActionButtonWidget(
                backgroundColor: TColors.buttonPrimary,
                title: 'onBoardingButtonTitle2'.tr,
                onPressed: () async {
                  controller.continuePressed();
                },
                controller: Get.find(tag: 'btn1'),
              ),
              const SizedBox(height: 8),
              // ActionButtonWidget(
              //   backgroundColor: TColors.white,
              //   textColor: TColors.black,
              //   title: 'skip'.tr,
              //   onPressed: () async {
              //     await controller.skipForNow();
              //   },
              //   controller: Get.find(tag: 'btn2'),
              // ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
