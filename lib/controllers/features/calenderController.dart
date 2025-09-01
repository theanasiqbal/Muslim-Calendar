import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';

// class HijriCalendarController extends GetxController {
//   int initialYearsToShow = 22; //year - 2
//   var selectedDate = DateTime.now().obs;
//   var hijriMonth = HijriCalendar.now().obs;
//   final monthList = <DateTime>[].obs;

//   final currentYear = HijriCalendar.now().hYear.obs;
//   final currentMonth = HijriCalendar.now().hMonth.obs;

//   final showCalendarType = true.obs;

//   // Add these properties to store the target month/year
//   final targetHijriYear = RxnInt();   // nullable int reactive
//   final targetHijriMonth = RxnInt(); // nullable int reactive

//   @override
//   void onInit() {
//   super.onInit();
//   generateMonths();
//   }

//   void setHijriDate(int year, int month) {
//   currentYear.value = year;
//   currentMonth.value = month;
//   // Calculate approximate Gregorian date
//   final hijriDate = HijriCalendar()
//   ..hYear = year
//   ..hMonth = month
//   ..hDay = 15;
//   selectedDate.value = hijriDate.hijriToGregorian(year, month, 15);
//   }

//   // Add this method to set the target month/year
//   void setTargetHijriDate(int year, int month) {
//   targetHijriYear.value = year;
//   targetHijriMonth.value = month;
//   }

//   // Add this method to clear the target values
//   void clearTargetHijriDate() {
//   targetHijriYear.value = null;
//   targetHijriMonth.value = null;
//   }

//   void generateMonths() {
//   DateTime today = DateTime.now();
//   for (int i = -1; i <= initialYearsToShow; i++) {
//   DateTime month = DateTime(today.year, today.month + i);
//   monthList.add(month);
//   }
//   }

//   void goToPreviousMonth() {
//   selectedDate.value = DateTime(selectedDate.value.year, selectedDate.value.month - 1);
//   hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
//   }

//   void goToNextMonth() {
//   selectedDate.value = DateTime(selectedDate.value.year, selectedDate.value.month + 1);
//   hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
//   }
// }

class HijriCalendarController extends GetxController {
  // Change this property
  int initialYearsToShow =
      5; // Total years to show (2 prev + current + 2 future)

  var selectedDate = DateTime.now().obs;
  var hijriMonth = HijriCalendar.now().obs;
  final monthList = <DateTime>[].obs;
  final currentYear = HijriCalendar.now().hYear.obs;
  final currentMonth = HijriCalendar.now().hMonth.obs;
  final showCalendarType = true.obs;

  // Add these properties to store the target month/year
  final targetHijriYear = RxnInt(); // nullable int reactive
  final targetHijriMonth = RxnInt(); // nullable int reactive

  @override
  void onInit() {
    super.onInit();
    generateMonths();
  }

  // REPLACE the entire generateMonths() method with this:
  void generateMonths() {
    monthList.clear();

    // Get current Islamic year
    final currentHijriYear = HijriCalendar.now().hYear;

    // Generate months for 5 Islamic years (2 previous + current + 2 future)
    final startYear = currentHijriYear - 2;
    final endYear = currentHijriYear + 2;

    for (int year = startYear; year <= endYear; year++) {
      // Generate all 12 months for each Islamic year
      for (int month = 1; month <= 12; month++) {
        try {
          // Create Hijri date for the 1st day of each month
          final hijriDate = HijriCalendar()
            ..hYear = year
            ..hMonth = month
            ..hDay = 1;

          // Convert to Gregorian date
          final gregorianDate = hijriDate.hijriToGregorian(year, month, 1);

          // Add the first day of each Islamic month as a reference point
          monthList.add(gregorianDate);
        } catch (e) {
          // Skip invalid dates if any
          print('Error generating month for Hijri $year/$month: $e');
        }
      }
    }

    // Sort the list to ensure chronological order
    monthList.sort((a, b) => a.compareTo(b));
  }

  // Keep all other methods the same...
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

  void setTargetHijriDate(int year, int month) {
    targetHijriYear.value = year;
    targetHijriMonth.value = month;
  }

  void clearTargetHijriDate() {
    targetHijriYear.value = null;
    targetHijriMonth.value = null;
  }

  void goToPreviousMonth() {
    selectedDate.value =
        DateTime(selectedDate.value.year, selectedDate.value.month - 1);
    hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
  }

  void goToNextMonth() {
    selectedDate.value =
        DateTime(selectedDate.value.year, selectedDate.value.month + 1);
    hijriMonth.value = HijriCalendar.fromDate(selectedDate.value);
  }
}
