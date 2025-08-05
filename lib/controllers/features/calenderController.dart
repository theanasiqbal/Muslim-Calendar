import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

class HijriCalendarController extends GetxController {
  int initialYearsToShow = 12;
  var selectedDate = DateTime.now().obs;
  var hijriMonth = HijriCalendar.now().obs;
  final monthList = <DateTime>[].obs;

  var hijriMonthsList = <HijriCalendar>[].obs;


  @override
  void onInit() {
    super.onInit();
    generateMonths();
  }


  void generateMonths() {
    DateTime today = DateTime.now();
    // Create a list of months (-12 to +12 months around current)
    for (int i = -0; i <= initialYearsToShow; i++) {
      HijriCalendar hijri = HijriCalendar.now();
      for (int i = 0; i <= initialYearsToShow; i++) {
        HijriCalendar month = HijriCalendar()
          ..hYear = hijri.hYear
          ..hMonth = ((hijri.hMonth + i - 1) % 12) + 1;

        if (hijri.hMonth + i > 12) {
          month.hYear += ((hijri.hMonth + i - 1) / 12).floor();
        }

        hijriMonthsList.add(month);
      }

    }
  }

  void goToPreviousMonth() {
    selectedDate.value = DateTime(selectedDate.value.year, selectedDate.value.month - 1);
    hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
  }

  void goToNextMonth() {
    selectedDate.value = DateTime(selectedDate.value.year, selectedDate.value.month + 1);
    hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
  }
}
