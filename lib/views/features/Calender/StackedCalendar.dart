import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../utils/constants/colors.dart';

class StackedCalendar extends StatefulWidget {
  const StackedCalendar({super.key});

  @override
  State<StackedCalendar> createState() => _StackedCalendarState();
}

class _StackedCalendarState extends State<StackedCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: "1447",
          showLeading: true,
          showSearch: true,
          onLeadingTap: () {
            viewTypeController.setViewType('');
            Get.clearRouteTree();
          },
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          }),
      body: Obx(() {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 16),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: controller.monthList.length,
                  itemBuilder: (context, monthIndex) {
                    final gregorianMonth = controller.monthList[monthIndex];
                    final hijri = HijriCalendar.fromDate(gregorianMonth);

                    // Get the first day of the Hijri month
                    final firstDayOfHijriMonth = HijriCalendar()
                      ..hYear = hijri.hYear
                      ..hMonth = hijri.hMonth
                      ..hDay = 1;
                    final firstGregorianDate =
                        firstDayOfHijriMonth.hijriToGregorian(
                            firstDayOfHijriMonth.hYear,
                            firstDayOfHijriMonth.hMonth,
                            firstDayOfHijriMonth.hDay);

                    // Get the last day of the Hijri month
                    final lastDayOfHijriMonth = HijriCalendar()
                      ..hYear = hijri.hYear
                      ..hMonth = hijri.hMonth
                      ..hDay = hijri.lengthOfMonth;
                    final lastGregorianDate =
                        lastDayOfHijriMonth.hijriToGregorian(
                            lastDayOfHijriMonth.hYear,
                            lastDayOfHijriMonth.hMonth,
                            lastDayOfHijriMonth.hDay);

                    // Calculate the days to show (from first to last day of Hijri month)
                    final daysInHijriMonth = lastGregorianDate
                            .difference(firstGregorianDate)
                            .inDays +
                        1;
                    final firstWeekday =
                        firstGregorianDate.weekday % 7; // Sunday=0

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        children: [
                          // Header
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    controller.showCalendarType.value = true;
                                  },
                                  child: Text(
                                    hijri.getLongMonthName(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: TColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${hijri.hYear} AH',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'PublicSans',
                                    color: TColors.darkGrey,
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () {
                                    controller.showCalendarType.value = false;
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: TColors.grey.withOpacity(0.6),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    child: Text(
                                      DateFormat('MMM yyyy')
                                          .format(gregorianMonth),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: TColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                                .map((e) => Expanded(
                                      child: Center(
                                        child: Text(
                                          e,
                                          style: const TextStyle(
                                              color: Colors.grey),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  TColors.primary.withOpacity(0.9),
                                  TColors.primary.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: daysInHijriMonth + firstWeekday,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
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
                              final currentHijri =
                                  HijriCalendar.fromDate(currentDate);
                              final isToday = DateUtils.isSameDay(
                                  currentDate, DateTime.now());

                              // Only show dates that belong to this Hijri month
                              if (currentHijri.hMonth != hijri.hMonth ||
                                  currentHijri.hYear != hijri.hYear) {
                                return const SizedBox();
                              }

                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Obx(() {
                                    return Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: isToday
                                                ? TColors.primary
                                                : null,
                                            borderRadius:
                                                BorderRadius.circular(50),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 3.0),
                                            child: Text(
                                              controller.showCalendarType.value
                                                  ? '${currentHijri.hDay}'
                                                  : '${currentDate.day}',
                                              style: TextStyle(
                                                color: isToday
                                                    ? TColors.white
                                                    : null,
                                                fontSize: 14,
                                                fontFamily: 'PublicSans',
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          controller.showCalendarType.value
                                              ? '${currentDate.day}'
                                              : '${currentHijri.hDay}',
                                          style: const TextStyle(
                                              fontFamily: 'PublicSans',
                                              fontSize: 10,
                                              color: Colors.grey),
                                        ),
                                      ],
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
