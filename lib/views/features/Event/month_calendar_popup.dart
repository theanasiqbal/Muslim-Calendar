// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hijri/hijri_calendar.dart';
// import 'package:intl/intl.dart';
// import 'package:muslim_calendar/controllers/features/calenderController.dart';
// import 'package:muslim_calendar/utils/constants/colors.dart';

// class MonthCalendarPopup extends StatefulWidget {
//   final HijriCalendarController controller;
//   final DateTime initialMonth;
//   final DateTime? initialSelectedDate;
//   final Function(DateTime)? onDateSelected;

//   const MonthCalendarPopup({
//     super.key,
//     required this.controller,
//     required this.initialMonth,
//     this.initialSelectedDate,
//     this.onDateSelected,
//   });

//   @override
//   State<MonthCalendarPopup> createState() => _MonthCalendarPopupState();
// }

// class _MonthCalendarPopupState extends State<MonthCalendarPopup> {
//   late DateTime currentMonth;
//   DateTime? selectedDate;

//   @override
//   void initState() {
//     super.initState();
//     currentMonth = widget.initialMonth;
//     selectedDate = widget.initialSelectedDate;
//   }

//   void _goToPreviousMonth() {
//     setState(() {
//       currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
//     });
//   }

//   void _goToNextMonth() {
//     setState(() {
//       currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
//     });
//   }

//   void _onDateTap(DateTime date) {
//     setState(() {
//       selectedDate = date;
//     });
//     if (widget.onDateSelected != null) {
//       widget.onDateSelected!(date);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final hijri = HijriCalendar.fromDate(currentMonth);

//     // Get the first and last day of the Hijri month
//     final firstDayOfHijriMonth = HijriCalendar()
//       ..hYear = hijri.hYear
//       ..hMonth = hijri.hMonth
//       ..hDay = 1;
//     final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
//         firstDayOfHijriMonth.hYear,
//         firstDayOfHijriMonth.hMonth,
//         firstDayOfHijriMonth.hDay);

//     final lastDayOfHijriMonth = HijriCalendar()
//       ..hYear = hijri.hYear
//       ..hMonth = hijri.hMonth
//       ..hDay = hijri.lengthOfMonth;
//     final lastGregorianDate = lastDayOfHijriMonth.hijriToGregorian(
//         lastDayOfHijriMonth.hYear,
//         lastDayOfHijriMonth.hMonth,
//         lastDayOfHijriMonth.hDay);

//     final daysInHijriMonth =
//         lastGregorianDate.difference(firstGregorianDate).inDays + 1;
//     final firstWeekday = firstGregorianDate.weekday % 7; // Sunday=0

//     return Dialog(
//       insetPadding: const EdgeInsets.all(20),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             // Header with navigation buttons and month name
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.chevron_left),
//                   onPressed: _goToPreviousMonth,
//                   color: TColors.primary,
//                 ),
//                 Column(
//                   children: [
//                     Text(
//                       hijri.getLongMonthName(),
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: TColors.primary,
//                       ),
//                     ),
//                     Text(
//                       '${hijri.hYear} AH / ${DateFormat('MMMM yyyy').format(currentMonth)}',
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: TColors.darkGrey,
//                       ),
//                     ),
//                   ],
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.chevron_right),
//                   onPressed: _goToNextMonth,
//                   color: TColors.primary,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),

//             // Day names row
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
//                   .map((e) => Text(
//                         e,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey,
//                         ),
//                       ))
//                   .toList(),
//             ),
//             const SizedBox(height: 8),

//             // Calendar grid
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: daysInHijriMonth + firstWeekday,
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 7,
//                 mainAxisSpacing: 8,
//                 crossAxisSpacing: 8,
//               ),
//               itemBuilder: (context, index) {
//                 if (index < firstWeekday) {
//                   return const SizedBox();
//                 }

//                 final dayIndex = index - firstWeekday;
//                 final currentDate = DateTime(
//                   firstGregorianDate.year,
//                   firstGregorianDate.month,
//                   firstGregorianDate.day + dayIndex,
//                 );
//                 final currentHijri = HijriCalendar.fromDate(currentDate);
//                 final isToday =
//                     DateUtils.isSameDay(currentDate, DateTime.now());
//                 final isSelected = selectedDate != null &&
//                     DateUtils.isSameDay(currentDate, selectedDate!);

//                 // Only show dates that belong to this Hijri month
//                 if (currentHijri.hMonth != hijri.hMonth ||
//                     currentHijri.hYear != hijri.hYear) {
//                   return const SizedBox();
//                 }

//                 return GestureDetector(
//                   onTap: () => _onDateTap(currentDate),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: isSelected
//                           ? TColors.primary.withOpacity(0.2)
//                           : isToday
//                               ? TColors.primary
//                               : null,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         Obx(() {
//                           return Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 widget.controller.showCalendarType.value
//                                     ? '${currentHijri.hDay}'
//                                     : '${currentDate.day}',
//                                 style: TextStyle(
//                                   color: isToday || isSelected
//                                       ? TColors.white
//                                       : null,
//                                   fontSize: 14,
//                                   fontFamily: 'PublicSans',
//                                   fontWeight: isSelected
//                                       ? FontWeight.bold
//                                       : FontWeight.normal,
//                                 ),
//                               ),
//                               Text(
//                                 widget.controller.showCalendarType.value
//                                     ? '${currentDate.day}'
//                                     : '${currentHijri.hDay}',
//                                 style: TextStyle(
//                                   fontFamily: 'PublicSans',
//                                   fontSize: 10,
//                                   color: isToday || isSelected
//                                       ? TColors.white.withOpacity(0.8)
//                                       : Colors.grey,
//                                 ),
//                               ),
//                             ],
//                           );
//                         }),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),

//             const SizedBox(height: 8),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(context).pop(selectedDate);
//               },
//               child: const Text(
//                 "OK",
//                 style: TextStyle(
//                   color: TColors.primary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/controllers/features/calenderController.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

class MonthCalendarPopup extends StatefulWidget {
  final HijriCalendarController controller;
  final DateTime initialMonth;
  final DateTime? initialSelectedDate;
  final Function(DateTime)? onDateSelected;

  const MonthCalendarPopup({
    super.key,
    required this.controller,
    required this.initialMonth,
    this.initialSelectedDate,
    this.onDateSelected,
  });

  @override
  State<MonthCalendarPopup> createState() => _MonthCalendarPopupState();
}

class _MonthCalendarPopupState extends State<MonthCalendarPopup> {
  late DateTime currentMonth;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    currentMonth = widget.initialMonth;
    selectedDate = widget.initialSelectedDate;
  }

  void _goToPreviousMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    });
  }

  void _goToNextMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    });
  }

  void _onDateTap(DateTime date) {
    // Check if the date is in the past
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final selectedDateOnly = DateTime(date.year, date.month, date.day);

    // Prevent selection of past dates
    if (selectedDateOnly.isBefore(currentDate)) {
      // Show a snackbar or toast message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot select past dates'),
          backgroundColor: TColors.error,
          duration: Duration(seconds: 1),
        ),
      );
      return; // Don't update selectedDate or call the callback
    }

    setState(() {
      selectedDate = date;
    });
    if (widget.onDateSelected != null) {
      widget.onDateSelected!(date);
    }
  }

  // Helper method to check if a date is in the past
  bool _isPastDate(DateTime date) {
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final checkDate = DateTime(date.year, date.month, date.day);
    return checkDate.isBefore(currentDate);
  }

  @override
  Widget build(BuildContext context) {
    final hijri = HijriCalendar.fromDate(currentMonth);

    // Get the first and last day of the Hijri month
    final firstDayOfHijriMonth = HijriCalendar()
      ..hYear = hijri.hYear
      ..hMonth = hijri.hMonth
      ..hDay = 1;
    final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
        firstDayOfHijriMonth.hYear,
        firstDayOfHijriMonth.hMonth,
        firstDayOfHijriMonth.hDay);

    final lastDayOfHijriMonth = HijriCalendar()
      ..hYear = hijri.hYear
      ..hMonth = hijri.hMonth
      ..hDay = hijri.lengthOfMonth;
    final lastGregorianDate = lastDayOfHijriMonth.hijriToGregorian(
        lastDayOfHijriMonth.hYear,
        lastDayOfHijriMonth.hMonth,
        lastDayOfHijriMonth.hDay);

    final daysInHijriMonth =
        lastGregorianDate.difference(firstGregorianDate).inDays + 1;
    final firstWeekday = firstGregorianDate.weekday % 7; // Sunday=0

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Header with navigation buttons and month name
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _goToPreviousMonth,
                  color: TColors.primary,
                ),
                Column(
                  children: [
                    Text(
                      hijri.getLongMonthName(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                    ),
                    Text(
                      '${hijri.hYear} AH / ${DateFormat('MMMM yyyy').format(currentMonth)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: TColors.darkGrey,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _goToNextMonth,
                  color: TColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Day names row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map((e) => Text(
                        e,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),

            // Calendar grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daysInHijriMonth + firstWeekday,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                if (index < firstWeekday) {
                  return const SizedBox();
                }

                final dayIndex = index - firstWeekday;
                final currentDate = DateTime(
                  firstGregorianDate.year,
                  firstGregorianDate.month,
                  firstGregorianDate.day + dayIndex,
                );
                final currentHijri = HijriCalendar.fromDate(currentDate);
                final isToday =
                    DateUtils.isSameDay(currentDate, DateTime.now());
                final isSelected = selectedDate != null &&
                    DateUtils.isSameDay(currentDate, selectedDate!);
                final isPastDate = _isPastDate(currentDate);

                // Only show dates that belong to this Hijri month
                if (currentHijri.hMonth != hijri.hMonth ||
                    currentHijri.hYear != hijri.hYear) {
                  return const SizedBox();
                }

                return GestureDetector(
                  onTap: () => _onDateTap(currentDate),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? TColors.primary.withOpacity(0.2)
                          : isToday
                              ? TColors.primary
                              : isPastDate
                                  ? Colors.grey.withOpacity(
                                      0.2) // Disabled background for past dates
                                  : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Obx(() {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.controller.showCalendarType.value
                                    ? '${currentHijri.hDay}'
                                    : '${currentDate.day}',
                                style: TextStyle(
                                  color: isPastDate
                                      ? Colors.grey.withOpacity(
                                          0.5) // Disabled text color
                                      : isToday || isSelected
                                          ? TColors.white
                                          : null,
                                  fontSize: 14,
                                  fontFamily: 'PublicSans',
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              Text(
                                widget.controller.showCalendarType.value
                                    ? '${currentDate.day}'
                                    : '${currentHijri.hDay}',
                                style: TextStyle(
                                  fontFamily: 'PublicSans',
                                  fontSize: 10,
                                  color: isPastDate
                                      ? Colors.grey.withOpacity(
                                          0.3) // Disabled secondary text
                                      : isToday || isSelected
                                          ? TColors.white.withOpacity(0.8)
                                          : Colors.grey,
                                ),
                              ),
                            ],
                          );
                        }),
                        // Remove the strike-through line for past dates to keep original UI
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop(selectedDate);
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  color: TColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
