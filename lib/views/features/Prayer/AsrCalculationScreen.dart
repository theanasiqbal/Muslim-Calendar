import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerSettingScreen.dart';

import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/features/prayerController.dart';
import '../../../utils/helpers/user_preference.dart';

class AsrCalculationController extends GetxController {
  /// 0 = Shafi’i, Maliki & Hanbali
  /// 1 = Hanafi
  var selectedMethod = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedMethod();
  }

  /// Load saved value from storage
  void _loadSavedMethod() {
    final schoolOfPractise = UserPreferencesUtils.schoolOfPractise;

    if (schoolOfPractise != null && schoolOfPractise.isNotEmpty) {
      selectedMethod.value = int.tryParse(schoolOfPractise) ?? 0;
    }
  }

  /// Save and update selected method
  void selectMethod(int method) {
    selectedMethod.value = method;
    UserPreferencesUtils.storePractice(method.toString());
    print("Saved Asr method: $method");
  }
}

class AsrCalculationScreen extends StatelessWidget {
  final AsrCalculationController controller =
  Get.put(AsrCalculationController());

  AsrCalculationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:  CustomAppBar(
        title: "",
        showLeading: true,
        showOtherIcons: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(
                  () => _buildOption(
                title: "Shafi’i, Maliki & Hanbali",
                subtitle: "Earlier Asr timing",
                description:
                "Commonly practiced in: Brunei, Indonesia, Jordan, Kuwait, Malaysia, North and West Africa, Palestine, Jordan, Qatar, Saudi Arabia, Singapore, Somalia, Southern Egypt, United Arab Emirates, Yemen, etc.",
                isSelected: controller.selectedMethod.value == 0,
                    onTap: () {
                      controller.selectMethod(0);
                      Get.find<SettingsController>().updateAsrMethod(0);
                      Get.find<PrayerController>().updateSchoolAndRefresh(0);

                    },

                  ),
            ),
            const SizedBox(height: 16),
            Obx(
                  () => _buildOption(
                title: "Hanafi",
                subtitle: "Later Asr timing",
                description:
                "Commonly practiced in: Afghanistan, Balkans, Bangladesh, Central Asia, China, India, Iraq, Levant, Pakistan, Russia, Syria, Turkey etc.",
                isSelected: controller.selectedMethod.value == 1,
                    onTap: () {
                      controller.selectMethod(1);
                      Get.find<SettingsController>().updateAsrMethod(1);
                      Get.find<PrayerController>().updateSchoolAndRefresh(1);
                    },

                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required String subtitle,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? TColors.primary.withValues(alpha: .1)
              : TColors.softGrey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? TColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: TColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style:
                      const TextStyle(color: TColors.black, fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(description,
                      style:
                      const TextStyle(color: TColors.black, fontSize: 13)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: TColors.primary, size: 24),
          ],
        ),
      ),
    );
  }
}
