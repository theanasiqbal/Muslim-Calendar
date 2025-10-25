// lib/controllers/commonControllers/CoutryController.dart
import 'package:get/get.dart';
import '../../utils/helpers/user_preference.dart';

class CountryController extends GetxController {
  // Observable selected country
  final RxString selectedCountry = ''.obs;

  // Method to set country
  void setCountry({required String value, String? rawName}) {
    selectedCountry.value = value;
    UserPreferencesUtils.setCountry(rawName ?? '');
  }

  // Method to clear selection
  void clearCountry() {
    selectedCountry.value = '';
  }
}
