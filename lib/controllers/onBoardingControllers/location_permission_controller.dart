import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class LocationPermissionController extends GetxController {

  void skip() {
    Get.toNamed(AppRoutes.islamicSchoolSelection);
  }

  requestLocationPermission() async {
    await Future.delayed(const Duration(milliseconds: 500));
    Get.offNamed(AppRoutes.islamicSchoolSelection);
  }

  skipForNow() async {

    // await Future.delayed(const Duration(seconds: 3));
    // print("Skip for now");
  }
}
