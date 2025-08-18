import 'package:get/get.dart';
import '../../../common/widgets/BottomNavBar.dart';
import '../../../common/widgets/customSnackbar.dart';
import '../../../models/custom_DropDownItemModel.dart';
import '../../../routes/app_routes.dart';
import '../../../views/features/nav_views.dart';

class IslamicSchoolController extends GetxController {

  var selectedSchool = ''.obs;
  var selectedPractice = ''.obs;

  final List<DropdownItemModel> practices = [
    DropdownItemModel(label: 'Hanafi'.tr, imagePath: ''),
    DropdownItemModel(label: 'shafi'.tr, imagePath: ''),
    DropdownItemModel(label: 'maliki'.tr, imagePath: ''),
    DropdownItemModel(label: 'hanbali'.tr, imagePath: ''),
    DropdownItemModel(label: 'preferNotToSay'.tr, imagePath: ''),
  ];

  void selectSchool(String school) {
    selectedSchool.value = school;
    selectedPractice.value = '';
    print(school);
  }




  continuePressed() {
    if (selectedPractice.isNotEmpty && selectedSchool.isNotEmpty) {
      Get.offNamed(AppRoutes.navViews);
    } else {
      CustomSnackBar.showWarning(message: "Please select both thought of school & practice.");
    }
  }

  skipForNow() async {
    Get.offNamed(AppRoutes.languageSelection);
    // await Future.delayed(const Duration(seconds: 3));
    // print("Skip for now");
  }
}
