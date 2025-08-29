import 'dart:ui';

import 'package:get/get.dart';

import '../../../common/widgets/customSnackbar.dart';
import '../../../models/custom_DropDownItemModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/image_strings.dart';
import '../../utils/helpers/user_preference.dart';

class LanguageController extends GetxController {
  var selectedLanguage = ''.obs;

  final List<DropdownItemModel> languages = [
    DropdownItemModel(label: 'English', imagePath: TImages.english),
    DropdownItemModel(label: 'Malaysian', imagePath: TImages.malaysian),
    DropdownItemModel(label: 'Indonesian', imagePath: TImages.indonesian),
  ];

  void setLanguage({required String value}) {
    selectedLanguage.value = value;
    print(value);
    switch (value) {
      case 'Malaysian':
        Get.updateLocale(const Locale('ms', 'MY'));
        break;
      case 'Indonesian':
        Get.updateLocale(const Locale('id', 'ID'));
        break;
      default:
        Get.updateLocale(const Locale('en', 'US'));
    }
  }

  continuePressed() {
    if (selectedLanguage.isNotEmpty) {
      Get.toNamed(AppRoutes.islamicSchoolSelection);
    } else {
      CustomSnackBar.showWarning(message: "Please choose a Language.");
    }
  }

  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offNamed(AppRoutes.navViews);
  }
}
