import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import 'package:muslim_calendar/controllers/onBoardingControllers/language_controller.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/helpers/user_preference.dart';
import '../customSnackbar.dart';

class LanguageSettingsScreen extends StatelessWidget {
  final LanguageController controller = Get.put(LanguageController());
  final selectedLanguage = UserPreferencesUtils.getLanguage ?? 'English';

  LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: '',
        showLeading: true,
        showOtherIcons: false,
      ),
      body: Obx(
        () => Column(
          children: [
            // --- Centered Title ---
            Padding(
              padding: const EdgeInsets.fromLTRB(0.0, 2.0, 0.0, 18.0),
              child: Center(
                child: Text(
                  'languageSettings'.tr, // <-- Use your translation key
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: TColors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                ),
              ),
            ),

            // --- Language list ---
            Expanded(
              child: ListView(
                children: controller.languages.map((language) {
                  final isSelected =
                      controller.selectedLanguage.value == language.label;

                  return RadioListTile<String>(
                    value: language.label,
                    groupValue: controller.selectedLanguage.value,
                    activeColor: TColors.primary,
                    selected: isSelected,
                    title: Row(
                      children: [
                        if (language.imagePath != null)
                          SvgPicture.asset(
                            language.imagePath!,
                            width: 24,
                            height: 24,
                            placeholderBuilder: (context) => const SizedBox(
                              width: 24,
                              height: 24,
                              child: Icon(Icons.flag, size: 20),
                            ),
                          ),
                        const SizedBox(width: 12),
                        Text(
                          language.label,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? TColors.primary : null,
                          ),
                        ),
                      ],
                    ),
                    onChanged: (val) {
                      if (val != null) {
                        controller.setLanguage(value: val);

                        CustomSnackBar.showSuccess(
                          message:
                              '${"languageChangedTo".tr} ${language.label}',
                        );

                        Future.delayed(const Duration(milliseconds: 1000), () {
                          Get.back(result: val);
                        });
                      }
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
