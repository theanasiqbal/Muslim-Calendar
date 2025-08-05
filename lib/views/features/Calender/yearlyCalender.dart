import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/custom_app_bar.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../utils/constants/colors.dart';

class YearlyCalendar extends StatelessWidget {
  final HijriCalendarController controller = Get.put(HijriCalendarController());

  YearlyCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Hijri Calendar',
          showLeading: false,
        ),
        body: Obx(() {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              itemCount: controller.monthList.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 2 mini calendars per row
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final selectedDate = controller.monthList[index];
                final hijri = HijriCalendar.fromDate(selectedDate);
                final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
                final firstWeekday = firstDay.weekday % 7;
                final daysInMonth = DateUtils.getDaysInMonth(selectedDate.year, selectedDate.month);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      children: [
                        // Header: Month + Year
                        Row(
                          children: [
                            Text(
                              '${hijri.getLongMonthName()} ',
                              style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: TColors.primary,
                              ),
                            ),

                          ],
                        ),
                        const SizedBox(height: 8),
                        // Week Days Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                              .map((e) => Expanded(
                            child: Center(
                              child: Text(
                                e,
                                style: const TextStyle(
                                  fontSize: 6,
                                  // fontWeight: FontWeight.w500,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ))
                              .toList(),
                        ),
                        const SizedBox(height: 6),
                        // Calendar Grid
                        Expanded(
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 0,
                              crossAxisSpacing: 0,
                            ),
                            itemCount: daysInMonth + firstWeekday,
                            itemBuilder: (context, dayIndex) {
                              if (dayIndex < firstWeekday) {
                                return const SizedBox();
                              }

                              final day = dayIndex - firstWeekday + 1;
                              final date = DateTime(
                                  selectedDate.year, selectedDate.month, day);
                              final hijriDate = HijriCalendar.fromDate(date);
                              final isToday =
                              DateUtils.isSameDay(date, DateTime.now());

                              return FittedBox(
                                child: Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? TColors.primary
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(3.0),
                                        child: Text(
                                          '${hijriDate.hDay}',
                                          style: TextStyle(
                                            fontSize: 6,
                                            color: isToday
                                                ? Colors.white
                                                : TColors.primary,
                                            // fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Text(
                                    //   '$day',
                                    //   style: const TextStyle(
                                    //     fontSize: 6,
                                    //     color: Colors.grey,
                                    //   ),
                                    // ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
