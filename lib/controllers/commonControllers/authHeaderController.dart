import 'dart:developer';

import 'package:get/get.dart';

import '../../utils/helpers/user_preference.dart';

class AuthHeaderController extends GetxController {
  final RxString cityName = 'Unknown'.obs;

  @override
  void onInit() {
    loadLocationFromStorage();
    super.onInit();
  }

  Future<void> loadLocationFromStorage() async {
    try {
      // Use UserPreferencesUtils instead of SharedPreferences directly
      final savedCity = UserPreferencesUtils.city;

      if (savedCity != null && savedCity.isNotEmpty) {
        cityName.value = savedCity;
        print("Loaded city: ${cityName.value}");
      }
    } catch (e) {
      log("Load location error: $e");
    }
  }


}