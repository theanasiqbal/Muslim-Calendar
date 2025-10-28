import 'dart:ui';
import 'package:get/get.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../../models/custom_DropDownItemModel.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/constants/image_strings.dart';
import '../../utils/helpers/user_preference.dart';

class LanguageController extends GetxController {
  // Reactive selected language
  var selectedLanguage = ''.obs;

  final List<DropdownItemModel> languages = [
    DropdownItemModel(label: 'English', imagePath: TImages.english),
    DropdownItemModel(label: 'Malaysian', imagePath: TImages.malaysian),
    DropdownItemModel(label: 'Indonesian', imagePath: TImages.indonesian),
    DropdownItemModel(label: 'French', imagePath: TImages.france),
    DropdownItemModel(label: 'Russian', imagePath: TImages.russia),
  ];

  @override
  void onInit() {
    super.onInit();
    // Load saved language on init
    final savedLanguage = UserPreferencesUtils.getLanguage;
    if (savedLanguage != null && savedLanguage.isNotEmpty) {
      selectedLanguage.value = savedLanguage;
      _updateLocale(savedLanguage);
    }
  }

  void setLanguage({required String value}) {
    selectedLanguage.value = value;
    UserPreferencesUtils.setLanguage(value);
    _updateLocale(value);
  }

  void _updateLocale(String language) {
    switch (language) {
      case 'Malaysian':
        Get.updateLocale(const Locale('ms', 'MY'));
        break;
      case 'Indonesian':
        Get.updateLocale(const Locale('id', 'ID'));
        break;
      case 'French':
        Get.updateLocale(const Locale('fr', 'FR'));
        break;
      case 'Russian':
        Get.updateLocale(const Locale('ru', 'RU'));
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
