import 'package:get/get.dart';

enum CalendarDisplayMode { islamicPrimary, gregorianPrimary }

class CalendarDisplayService extends GetxController {
  static CalendarDisplayService get to => Get.find();

  final Rx<CalendarDisplayMode> _displayMode =
      CalendarDisplayMode.islamicPrimary.obs;

  CalendarDisplayMode get displayMode => _displayMode.value;
  Rx<CalendarDisplayMode> get displayModeObs => _displayMode;

  bool get isIslamicPrimary =>
      _displayMode.value == CalendarDisplayMode.islamicPrimary;
  bool get isGregorianPrimary =>
      _displayMode.value == CalendarDisplayMode.gregorianPrimary;

  void setIslamicPrimary() {
    if (_displayMode.value != CalendarDisplayMode.islamicPrimary) {
      _displayMode.value = CalendarDisplayMode.islamicPrimary;
      // ✅ FIX: Force reactive update
      _displayMode.refresh();
    }
  }

  void setGregorianPrimary() {
    if (_displayMode.value != CalendarDisplayMode.gregorianPrimary) {
      _displayMode.value = CalendarDisplayMode.gregorianPrimary;
      // ✅ FIX: Force reactive update
      _displayMode.refresh();
    }
  }

  void toggleDisplayMode() {
    if (_displayMode.value == CalendarDisplayMode.islamicPrimary) {
      setGregorianPrimary();
    } else {
      setIslamicPrimary();
    }
  }

  void resetToDefault() {
    _displayMode.value = CalendarDisplayMode.islamicPrimary;
    _displayMode.refresh();
  }
}
