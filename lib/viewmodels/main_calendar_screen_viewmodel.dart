import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import '../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../controllers/features/calenderController.dart';

class MainCalendarViewModel extends GetxController {
  final HijriAdjustmentController hijriAdjustmentController;
  final CalendarDisplayService displayService;
  final HijriCalendarController hijriCalendarController;

  MainCalendarViewModel({
    required this.hijriAdjustmentController,
    required this.displayService,
    required this.hijriCalendarController,
  });


  HijriCalendar adjustedHijri(DateTime gregorian) {
    final off = hijriAdjustmentController.offset;
    return HijriCalendar.fromDate(gregorian.add(Duration(days: off)));
  }

  HijriCalendar originalHijri(DateTime gregorian) {
    return HijriCalendar.fromDate(gregorian);
  }

  int gregorianMonthLength(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String gregorianSpanLabel(DateTime firstGregorianDate, int totalDays) {
    final lastGregorianDate =
    firstGregorianDate.add(Duration(days: totalDays - 1));
    final startMon = _mmm(firstGregorianDate);
    final endMon = _mmm(lastGregorianDate);
    final sameYear = firstGregorianDate.year == lastGregorianDate.year;
    final yearText =
    sameYear ? '${firstGregorianDate.year}' : '${firstGregorianDate.year}/${lastGregorianDate.year}';
    return startMon == endMon ? '$startMon $yearText' : '$startMon–$endMon $yearText';
  }

  String hijriSpanLabel(DateTime firstGregorianDate, int totalDays) {
    final int off = hijriAdjustmentController.offset;
    final DateTime startG = firstGregorianDate;
    final DateTime endG = firstGregorianDate.add(Duration(days: totalDays - 1));

    final HijriCalendar startH =
    HijriCalendar.fromDate(startG.add(Duration(days: off)));
    final HijriCalendar endH =
    HijriCalendar.fromDate(endG.add(Duration(days: off)));

    final String startName = startH.getLongMonthName();
    final String endName = endH.getLongMonthName();

    if (startH.hYear == endH.hYear && startH.hMonth == endH.hMonth) {
      return '$startName';
    }
    if (startH.hYear == endH.hYear) {
      return '$startName – $endName';
    }
    return '$startName – $endName';
  }

  int? indexForTodayIslamic(DateTime today) {
    final int off = hijriAdjustmentController.offset;
    for (int i = 0; i < hijriCalendarController.monthList.length; i++) {
      final anchor = hijriCalendarController.monthList[i];

      final adjusted = adjustedHijri(anchor);
      final aYear = adjusted.hYear;
      final aMonth = adjusted.hMonth;

      final firstAdjHijri = HijriCalendar()
        ..hYear = aYear
        ..hMonth = aMonth
        ..hDay = 1;
      final firstAdjGNoOff = firstAdjHijri.hijriToGregorian(aYear, aMonth, 1);
      final firstG = firstAdjGNoOff.subtract(Duration(days: off));

      final nextAMonth = aMonth == 12 ? 1 : aMonth + 1;
      final nextAYear = aMonth == 12 ? aYear + 1 : aYear;
      final nextAdjGNoOff =
      HijriCalendar().hijriToGregorian(nextAYear, nextAMonth, 1);
      final nextG = nextAdjGNoOff.subtract(Duration(days: off));

      final inRange = !today.isBefore(firstG) && today.isBefore(nextG);
      if (inRange) return i;
    }
    return null;
  }

  int? indexForTodayGregorian(DateTime today) {
    final y = today.year, m = today.month;
    return hijriCalendarController.monthList
        .indexWhere((d) => d.year == y && d.month == m);
  }

  String _mmm(DateTime d) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.month - 1];
}