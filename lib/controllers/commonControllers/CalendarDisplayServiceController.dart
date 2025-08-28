import 'package:get/get.dart';

enum CalendarDisplayMode {
  islamicPrimary, // Islamic dates as main, Gregorian as secondary
  gregorianPrimary // Gregorian dates as main, Islamic as secondary
}

class CalendarDisplayService extends GetxController {
  static CalendarDisplayService get to => Get.find();

  // Observable for current display mode
  final Rx<CalendarDisplayMode> _displayMode =
      CalendarDisplayMode.islamicPrimary.obs;

  // Getter for current display mode
  CalendarDisplayMode get displayMode => _displayMode.value;

  // Observable getter for reactive updates
  Rx<CalendarDisplayMode> get displayModeObs => _displayMode;

  // Check if Islamic calendar is primary
  bool get isIslamicPrimary =>
      _displayMode.value == CalendarDisplayMode.islamicPrimary;

  // Check if Gregorian calendar is primary
  bool get isGregorianPrimary =>
      _displayMode.value == CalendarDisplayMode.gregorianPrimary;

  // Switch to Islamic primary mode
  void setIslamicPrimary() {
    _displayMode.value = CalendarDisplayMode.islamicPrimary;
    update();
  }

  // Switch to Gregorian primary mode
  void setGregorianPrimary() {
    _displayMode.value = CalendarDisplayMode.gregorianPrimary;
    update();
  }

  // Toggle between modes
  void toggleDisplayMode() {
    if (_displayMode.value == CalendarDisplayMode.islamicPrimary) {
      setGregorianPrimary();
    } else {
      setIslamicPrimary();
    }
  }

  // Reset to default (Islamic primary)
  void resetToDefault() {
    _displayMode.value = CalendarDisplayMode.islamicPrimary;
    update();
  }
}
