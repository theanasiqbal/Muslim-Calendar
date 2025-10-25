import 'package:get/get.dart';
import '../../../common/widgets/BottomNavBar.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../../models/custom_DropDownItemModel.dart';
import '../../../routes/app_routes.dart';
import '../../../views/features/nav_views.dart';
import '../../utils/helpers/user_preference.dart';

class IslamicSchoolController extends GetxController {
  var selectedSchool = ''.obs;
  var selectedPractice = ''.obs;
  var selectedSchoolIndex = (-1).obs; // 0 = Sunni, 1 = Shia
  var selectedPracticeIndex = (-1).obs; // 0-4 practices

  final List<DropdownItemModel> practices = [
    DropdownItemModel(value: '1', label: 'Hanafi', imagePath: ''),
    DropdownItemModel(value: '0', label: 'shafi', imagePath: ''),
    DropdownItemModel(value: '0', label: 'maliki', imagePath: ''),
    DropdownItemModel(value: '0', label: 'hanbali', imagePath: ''),
    DropdownItemModel(value: '0', label: 'Jaffari', imagePath: ''),
    DropdownItemModel(value: '1', label: 'preferNotToSay', imagePath: ''),
  ];

  @override
  void onInit() {
    super.onInit();
    final savedPracticeIndex =
        int.tryParse(UserPreferencesUtils.getPractice ?? '-1') ?? -1;
    selectedPracticeIndex.value = savedPracticeIndex;
    if (savedPracticeIndex != -1) {
      selectedPractice.value = practices[savedPracticeIndex].label;
      UserPreferencesUtils.storePracticeLabel(
          practices[savedPracticeIndex].label);
    }
  }

  void selectSchool(String school, int index) {
    // selectedSchool.value = school;
    selectedSchoolIndex.value = index;
    selectedPractice.value = '';
    print("Selected school: $school, index: $index");
  }

  void selectPractice(String practice, int index) {
    selectedPractice.value = practice;
    selectedPracticeIndex.value = index;
    print("Selected practice: $practice, index: $index");
  }

  continuePressed() async {
    if (selectedPracticeIndex.value != -1) {
      // ✅ Store both as 0–4 (practice) and 0–1 (school)
      final schoolIndex = selectedSchoolIndex.value.toString();
      final practiceIndex = selectedPracticeIndex.value.toString();
      final practiceLabel = selectedPractice.value.toString();
      // print("School index: $schoolIndex");
      print("Practice index: $practiceIndex");

      try {
        // await UserPreferencesUtils.storeSchoolOfThought(schoolIndex);
        // print("✅ School of thought saved successfully");

        await UserPreferencesUtils.storePractice(practiceIndex);
        print("✅ Practice saved successfully");
        await UserPreferencesUtils.storePracticeLabel(practiceLabel);
        await UserPreferencesUtils.setOnboardingCompleted(true);
        print("✅ onBoarding saved successfully");

        // Verify the data was saved
        final savedSchool = await UserPreferencesUtils.getAllPreferences();

        print("📋 Verification:");
        print(savedSchool);
        // print("Retrieved school: $savedSchool");
        // print("Retrieved practice: $savedPractice");

        Get.offNamed(AppRoutes.locationPermission);
      } catch (e) {
        print("❌ Error saving data: $e");
        CustomSnackBar.showError(message: "Failed to save preferences");
      }
    } else {
      print("❌ Validation failed - missing selections");
      CustomSnackBar.showWarning(
          message: "Please select both thought of school & practice.");
    }
  }

  skipForNow() async {
    print("Skipping...");
    await UserPreferencesUtils.setOnboardingCompleted(true);
    print("onBoarding saved successfully");
    Get.offNamed(AppRoutes.navViews);
  }
}
