// hijri_adjustment_controller.dart
import 'package:get/get.dart';
import '../../../utils/helpers/user_preference.dart';

class HijriAdjustmentController extends GetxController {
  static HijriAdjustmentController get instance => Get.find();

  // Observable offset value
  final _offset = 0.obs;

  // Getter for offset
  int get offset => _offset.value;
  // Add this getter to expose the reactive RxInt
  RxInt get offsetObs => _offset;

  @override
  void onInit() {
    super.onInit();
    _loadOffsetFromPrefs();
  }

  // Load offset from shared preferences on controller initialization
  Future<void> _loadOffsetFromPrefs() async {
    final savedOffset = UserPreferencesUtils.hijriOffset;
    if (savedOffset != null) {
      _offset.value = savedOffset;
    }
  }

  // Set offset and save to shared preferences
  Future<void> setOffset(int newOffset) async {
    _offset.value = newOffset;
    await UserPreferencesUtils.storeHijriOffset(newOffset);
  }

  // Get current offset
  int getOffset() {
    return _offset.value;
  }

  // Reset offset to default (0)
  Future<void> resetOffset() async {
    await setOffset(0);
  }
}
