import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../common/widgets/ActionButtonWidget.dart';
import '../../common/widgets/onBoarding/buildHeaderText.dart';
import '../../common/widgets/customDropDrown.dart';
import '../../common/widgets/onBoarding/onBoardingIcon.dart';
import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../controllers/onBoardingControllers/islamic_school_controller.dart';
import '../../utils/constants/colors.dart';
import '../../utils/constants/image_strings.dart';
import '../../utils/constants/text_strings.dart';

class IslamicSchoolSelectionScreen extends StatelessWidget {
  IslamicSchoolSelectionScreen({super.key});
  final controller = Get.put(IslamicSchoolController());
  @override
  Widget build(BuildContext context) {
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
                title: 'onBoardingTitle2'.tr,
                subtitle: 'onBoardingSubTitle2'.tr,
              ),
              const Spacer(flex: 1),
              const LocationIconWidget(
                src: TImages.mosque,
              ),
              const Spacer(flex: 1),
              Row(
                children: [
                  Expanded(flex: 3, child: _buildSchoolOption(context, 'sunni'.tr)),
                  Expanded(child: _buildSchoolOption(context,'shia'.tr)),
                ],
              ),
              const Spacer(
                flex: 1,
              ),
               Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'practiseSelect'.tr,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(color: TColors.white),
                ),
              ),
              const SizedBox(height: 5,),
              CustomDropdownWithImage(
                color: TColors.white,
                selectedValue: controller.selectedPractice,
                items: controller.practices,
                hintText: 'tSelect'.tr,
                onChanged: (value) {
                  if (value != null) controller.selectedPractice.value = value;
                },
              ),
              const Spacer(
                flex: 1,
              ),
              ActionButtonWidget(
                backgroundColor: TColors.buttonPrimary,
                title: 'onBoardingButtonTitle2'.tr,
                onPressed: () async {
                  await controller.continuePressed();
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

  Widget _buildSchoolOption(BuildContext context, String school) {
    return Obx(() {
      final isSelected = controller.selectedSchool.value == school;
      return GestureDetector(
        onTap: () => controller.selectSchool(school),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: Colors.transparent,
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  school,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(color: TColors.white)
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// Row(
//   children: [
//     Obx(() => Expanded(
//       child: RadioListTile(
//         title: Text("Sunni", style: Theme.of(context)
//             .textTheme
//             .bodyLarge
//             ?.copyWith(color: TColors.white),),
//         value: "Sunni",
//         groupValue: controller.selectedPractice.value,
//         onChanged: controller.setPractice,
//       ),
//     )),
//     Obx(() => Expanded(
//       child: RadioListTile(
//         title: Text("Shia", style: Theme.of(context)
//             .textTheme
//             .bodyLarge
//             ?.copyWith(color: TColors.white),),
//         value: "Shia",
//         groupValue: controller.selectedPractice.value,
//         onChanged: controller.setPractice,
//       ),
//     )),
//   ],
// ),
