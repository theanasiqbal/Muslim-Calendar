import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

class HijriCalendarController extends GetxController {
  int initialYearsToShow = 22; //year - 2
  var selectedDate = DateTime.now().obs;
  var hijriMonth = HijriCalendar.now().obs;
  final monthList = <DateTime>[].obs;

  final currentYear = HijriCalendar.now().hYear.obs;
  final currentMonth = HijriCalendar.now().hMonth.obs;

  final showCalendarType = true.obs;


  @override
  void onInit() {
    super.onInit();
    generateMonths();
  }

  void setHijriDate(int year, int month) {
    currentYear.value = year;
    currentMonth.value = month;
    // Calculate approximate Gregorian date
    final hijriDate = HijriCalendar()
      ..hYear = year
      ..hMonth = month
      ..hDay = 15;
    selectedDate.value = hijriDate.hijriToGregorian(year, month, 15);
  }

  void generateMonths() {
    DateTime today = DateTime.now();
    for (int i = -1; i <= initialYearsToShow; i++) {
      DateTime month = DateTime(today.year, today.month + i);
      monthList.add(month);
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