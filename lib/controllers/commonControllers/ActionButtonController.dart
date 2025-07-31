import 'package:get/get.dart';

class ActionButtonController extends GetxController {
  var isLoading = false.obs;

  void handleButtonPress(Future<void> Function() action) async {
    isLoading.value = true;
    try {
      await action();
    } finally {
      isLoading.value = false;
    }
  }
}
