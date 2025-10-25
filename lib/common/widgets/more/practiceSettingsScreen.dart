import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/onBoardingControllers/islamic_school_controller.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/helpers/user_preference.dart';
import '../customSnackbar.dart';

class PracticeSettingsScreen extends StatelessWidget {
  PracticeSettingsScreen({super.key});

  final IslamicSchoolController controller = Get.put(IslamicSchoolController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showLeading: true,
        showOtherIcons: false,
      ),
      body: Column(
        children: [
          // --- Centered title below AppBar ---
          Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 2.0, 0.0, 18.0),
            child: Center(
              child: Text(
                'updatePractise'.tr,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: TColors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
              ),
            ),
          ),

          // --- Practice options ---
          Expanded(
            child: ListView.builder(
              itemCount: controller.practices.length,
              itemBuilder: (context, index) {
                final practice = controller.practices[index];

                return Obx(() {
                  final isSelected =
                      controller.selectedPracticeIndex.value == index;

                  return RadioListTile<int>(
                    value: index,
                    groupValue: controller.selectedPracticeIndex.value,
                    activeColor: TColors.primary,
                    selected: isSelected,
                    title: Text(
                      practice.label.tr,
                      style: TextStyle(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? TColors.primary : null,
                      ),
                    ),
                    onChanged: (val) async {
                      if (val != null) {
                        controller.selectPractice(practice.label, val);
                        await UserPreferencesUtils.storePractice(
                            val.toString());
                        await UserPreferencesUtils.storePracticeLabel(
                            practice.label.toString());

                        CustomSnackBar.showSuccess(
                          message:
                              '${"yourPracticeHasBeenUpdatedTo".tr} ${practice.label}',
                        );

                        Future.delayed(const Duration(milliseconds: 1000), () {
                          Get.back(result: practice.label);
                        });
                      }
                    },
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
