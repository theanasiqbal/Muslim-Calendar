import 'package:get/get.dart';

class NavController extends GetxController {
  var selectedIndex = 0.obs;

  void changeTab(int index) {
    print("Tab Changed $index");
    selectedIndex.value = index;
  }

  void resetIndex() {
    selectedIndex.value = 0;
    print("Tab Changed ${selectedIndex.value}");
  }
}
