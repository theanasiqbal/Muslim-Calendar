// In your PrayerTimeCorrectionsScreen
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/controllers/features/prayerController.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

// prayer_time_controller.dart
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim_calendar/views/features/Prayer/prayerSettingScreen.dart';

class PrayerTimeController extends GetxController {
  final _storage = GetStorage();
  final List<String> prayerNames = [
    'Fair',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha\'a'
  ];
  var prayerTimeAdjustments = [0, 0, 0, 0, 0, 0].obs;

  @override
  void onInit() {
    super.onInit();
    loadAdjustments();
  }

  void loadAdjustments() {
    final savedAdjustments =
        _storage.read<List<dynamic>>('prayer_time_adjustments');

    if (savedAdjustments != null &&
        savedAdjustments.length == prayerNames.length) {
      prayerTimeAdjustments.value = List<int>.from(savedAdjustments);
    } else if (savedAdjustments != null && savedAdjustments.length == 5) {
      // Handle migration from old format (5 prayers) to new format (6 prayers)
      prayerTimeAdjustments.value = List<int>.from(savedAdjustments)..add(0);
      saveAdjustments();
    } else {
      // Initialize with default zeros if no saved values exist
      prayerTimeAdjustments.value = List.filled(prayerNames.length, 0);
      saveAdjustments();
    }
  }

  void saveAdjustments() {
    _storage.write('prayer_time_adjustments', prayerTimeAdjustments);
    Get.find<PrayerController>().refreshPrayerTimes();
  }

  String getAdjustmentsDisplayText() {
    return prayerTimeAdjustments.toString();
  }

  String getFormattedAdjustments() {
    return prayerTimeAdjustments
        .map((adj) => adj == 0 ? '0' : '${adj > 0 ? '+' : ''}$adj')
        .join(', ');
  }
}

class PrayerTimeCorrectionsScreen extends StatefulWidget {
  @override
  _PrayerTimeCorrectionsScreenState createState() =>
      _PrayerTimeCorrectionsScreenState();
}

class _PrayerTimeCorrectionsScreenState
    extends State<PrayerTimeCorrectionsScreen> {
  final PrayerTimeController controller = Get.find<PrayerTimeController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual Corrections'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Adjust if your prayer times are incorrect due to an unsupported location or to align with your local mosque\'s prayer times.',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Obx(() => ListView(
                  children: [
                    _buildPrayerTimeItem('Fajr', 0),
                    _buildPrayerTimeItem('Sunrise', 1),
                    _buildPrayerTimeItem('Dhuhr', 2),
                    _buildPrayerTimeItem('Asr', 3),
                    _buildPrayerTimeItem('Maghrib', 4),
                    _buildPrayerTimeItem('Isha\'a', 5),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimeItem(String prayerName, int index) {
    final adjustment = controller.prayerTimeAdjustments[index];
    final isPositive = adjustment >= 0;
    final displayText = adjustment == 0
        ? '0 min'
        : '${isPositive ? '+' : ''}$adjustment min${adjustment.abs() == 1 ? '' : 's'}';

    return ListTile(
      title: Text(prayerName),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            color: isPositive ? Colors.green : Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      onTap: () {
        _showAdjustmentPicker(context, prayerName, index);
      },
    );
  }

  void _showAdjustmentPicker(
      BuildContext context, String prayerName, int index) {
    final currentValue = controller.prayerTimeAdjustments[index];
    final initialIndex = currentValue + 60; // Convert to 0-120 index

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Get.back(),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                          color: TColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    'Adjust $prayerName',
                    style: const TextStyle(
                      color: TColors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      // Save the adjustments when done
                      controller.saveAdjustments();
                      Get.back();
                    },
                    child: const Text(
                      "Done",
                      style: TextStyle(
                          color: TColors.primary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 40,
                onSelectedItemChanged: (selectedIndex) {
                  final newValue = selectedIndex - 60;
                  controller.prayerTimeAdjustments[index] = newValue;
                },
                scrollController:
                    FixedExtentScrollController(initialItem: initialIndex),
                children: List.generate(121, (index) {
                  final value = index - 60;
                  final displayText = value == 0
                      ? '0 minute'
                      : '${value > 0 ? '+' : ''}$value minute${value.abs() == 1 ? '' : 's'}';

                  return Center(
                    child: Text(
                      displayText,
                      style: const TextStyle(fontSize: 20),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}
