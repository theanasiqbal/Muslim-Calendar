/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../utils/constants/colors.dart';
import 'StackedCalendar.dart';

class YearlyCalendar extends StatefulWidget {
  const YearlyCalendar({
    super.key,
  });

  @override
  State<YearlyCalendar> createState() => _YearlyCalendarState();
}

class _YearlyCalendarState extends State<YearlyCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());

  @override
  void initState() {
    super.initState();
  }

  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: "",
          showLeading: false,
          showOtherIcons: false,
          showSearch: true,
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          }),
      body: Obx(() {
        if (controller.monthList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        // Group months by Hijri year
        Map<int, List<DateTime>> monthsByYear = {};
        for (var month in controller.monthList) {
          final hijri = HijriCalendar.fromDate(month);
          if (!monthsByYear.containsKey(hijri.hYear)) {
            monthsByYear[hijri.hYear] = [];
          }
          monthsByYear[hijri.hYear]!.add(month);
        }

        // Convert to a list of entries sorted by year
        var yearEntries = monthsByYear.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));

        return Column(
          children: [
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                child: ListView.builder(
                  itemCount: yearEntries.length,
                  itemBuilder: (context, yearIndex) {
                    final yearEntry = yearEntries[yearIndex];
                    final year = yearEntry.key;
                    final months = yearEntry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Year label
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5.0, vertical: 10),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$year AH',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: TColors.primary,
                                        ),
                                      ),
                                      if (year ==
                                          HijriCalendar.now()
                                              .hYear) // Only show for current year
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 8.0),
                                          child: Row(
                                            children: [
                                              Text(
                                                '${HijriCalendar.now().hDay}${_getOrdinalSuffix(HijriCalendar.now().hDay)} Day of ${HijriCalendar.now().getLongMonthName()}',
                                                style: const TextStyle(
                                                  fontFamily: 'PublicSans',
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  Container(
                                    height: 2,
                                    width:
                                        TDeviceUtils.getScreenWidth(context) *
                                            .4,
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
                                ],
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
                                        .format(DateTime.now()),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: TColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        // Months grid for this year
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: months.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 4, // Increased spacing
                            crossAxisSpacing: 0, // Added spacing
                            childAspectRatio: 0.85, // Adjusted aspect ratio
                          ),
                          itemBuilder: (context, monthIndex) {
                            final gregorianMonth = months[monthIndex];
                            final hijri =
                                HijriCalendar.fromDate(gregorianMonth);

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

                            // Calculate the first day to display (might be from previous month)
                            final firstDisplayDate =
                                firstGregorianDate.subtract(
                              Duration(days: firstGregorianDate.weekday % 7),
                            );

                            // Calculate the last day to display (might be from next month)
                            final lastDisplayDate = lastGregorianDate.add(
                              Duration(
                                days: 42 -
                                    (lastGregorianDate
                                            .difference(firstDisplayDate)
                                            .inDays +
                                        1) -
                                    (lastGregorianDate.weekday % 7),
                              ),
                            );

                            return InkWell(
                              onTap: () {
                                controller.setTargetHijriDate(
                                    hijri.hYear, hijri.hMonth);
                                viewTypeController.selectedViewType.value =
                                    'Compact';
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0, vertical: 4),
                                    child: Text(
                                      overflow: TextOverflow.ellipsis,
                                      hijri.getLongMonthName(),
                                      style: const TextStyle(
                                        fontSize: 10, // Slightly larger font
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Card(
                                      color: TColors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation:
                                          2, // Added elevation for better visibility
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                            6), // Increased padding
                                        child: Column(
                                          mainAxisSize: MainAxisSize.max,
                                          children: [
                                            const SizedBox(height: 6),
                                            // Week Days Header
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: const [
                                                'S',
                                                'M',
                                                'T',
                                                'W',
                                                'T',
                                                'F',
                                                'S'
                                              ]
                                                  .map((e) => Expanded(
                                                        child: Center(
                                                          child: Text(
                                                            e,
                                                            style:
                                                                const TextStyle(
                                                              fontSize:
                                                                  10, // Slightly larger
                                                              color:
                                                                  Colors.grey,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                        ),
                                                      ))
                                                  .toList(),
                                            ),
                                            const SizedBox(height: 6),
                                            // Calendar Grid - Always show 6 weeks (42 days)
                                            Expanded(
                                              child: GridView.builder(
                                                padding: EdgeInsets
                                                    .zero, // Remove inner padding
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                gridDelegate:
                                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: 7,
                                                  mainAxisSpacing:
                                                      2, // Added spacing
                                                  crossAxisSpacing:
                                                      2, // Added spacing
                                                  childAspectRatio:
                                                      1.2, // Better aspect ratio
                                                ),
                                                itemCount:
                                                    42, // 6 weeks * 7 days
                                                itemBuilder: (context, index) {
                                                  final currentDate =
                                                      firstDisplayDate.add(
                                                          Duration(
                                                              days: index));
                                                  final currentHijri =
                                                      HijriCalendar.fromDate(
                                                          currentDate);
                                                  final isToday =
                                                      DateUtils.isSameDay(
                                                          currentDate,
                                                          DateTime.now());

                                                  // Check if the date belongs to the current month
                                                  final isCurrentMonth =
                                                      !currentDate.isBefore(
                                                              firstGregorianDate) &&
                                                          !currentDate.isAfter(
                                                              lastGregorianDate);

                                                  return Container(
                                                    decoration: BoxDecoration(
                                                      color: isToday
                                                          ? TColors.primary
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20), // Smaller radius
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        isCurrentMonth
                                                            ? '${currentHijri.hDay}'
                                                            : '',
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'PublicSans',
                                                          fontSize:
                                                              8, // Slightly larger
                                                          // fontWeight:
                                                          color: isToday
                                                              ? Colors.white
                                                              : isCurrentMonth
                                                                  ? TColors
                                                                      .black
                                                                  : Colors
                                                                      .transparent,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../utils/constants/colors.dart';
import 'StackedCalendar.dart';

class YearlyCalendar extends StatefulWidget {
  const YearlyCalendar({
    super.key,
  });

  @override
  State<YearlyCalendar> createState() => _YearlyCalendarState();
}

class _YearlyCalendarState extends State<YearlyCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final CalendarDisplayService displayService =
      Get.put(CalendarDisplayService());

  @override
  void initState() {
    super.initState();
  }

  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

// Islamic year header (Islamic selected) with gradient line under 2025
  Widget _buildIslamicYearViewHeader(int year) {
    final hijriNow = HijriCalendar.now();
    final gregorianNow = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT — Islamic pill (year + details inside)
          Expanded(
            child: InkWell(
              onTap: () => displayService.setIslamicPrimary(),
              child: Obx(() {
                final isIslamicPrimary = displayService.isIslamicPrimary;
                return Container(
                  decoration: BoxDecoration(
                    color: isIslamicPrimary
                        ? TColors.grey.withOpacity(0.6)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$year AH",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: TColors.primary,
                        ),
                      ),
                      if (isIslamicPrimary && year == hijriNow.hYear)
                        Text(
                          "${hijriNow.hDay}${_getOrdinalSuffix(hijriNow.hDay)} Day of ${hijriNow.getLongMonthName()}",
                          style: const TextStyle(
                            fontFamily: 'PublicSans',
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                      // gradient underline if NOT primary
                      if (!isIslamicPrimary) const CustomGradientLine(),
                    ],
                  ),
                );
              }),
            ),
          ),

          const SizedBox(width: 10),

          // RIGHT — Gregorian year with underline
          Expanded(
            child: InkWell(
              onTap: () => displayService.setGregorianPrimary(),
              child: Obx(() {
                final isGregorianPrimary = displayService.isGregorianPrimary;
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start, // ensures inline
                    children: [
                      Text(
                        DateFormat("yyyy").format(gregorianNow),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: TColors.primary,
                        ),
                      ),
                      if (!isGregorianPrimary) const CustomGradientLine(),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGregorianYearViewHeader(int year) {
    final hijriNow = HijriCalendar.now();
    final gregorianNow = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side - Islamic date
          Expanded(
            child: InkWell(
              onTap: () => displayService.setIslamicPrimary(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Row(
                        children: [
                          Text(
                            "${hijriNow.hYear} AH",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: TColors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (displayService.isGregorianPrimary)
                            Text(
                              "${hijriNow.hDay}${_getOrdinalSuffix(hijriNow.hDay)} Day of ${hijriNow.getLongMonthName()}",
                              style: const TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                        ],
                      )),
                  Obx(() => !displayService.isIslamicPrimary
                      ? const CustomGradientLine()
                      : const SizedBox.shrink()),
                ],
              ),
            ),
          ),

          // Right side - Gregorian date in pill
          InkWell(
            onTap: () => displayService.setGregorianPrimary(),
            child: Obx(() => Container(
                  decoration: BoxDecoration(
                    color: displayService.isGregorianPrimary
                        ? TColors.grey.withOpacity(0.6)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$year",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: TColors.primary,
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildIslamicYearView(
      List<MapEntry<int, List<DateTime>>> yearEntries) {
    return ListView.builder(
      itemCount: yearEntries.length,
      itemBuilder: (context, yearIndex) {
        final yearEntry = yearEntries[yearIndex];
        final year = yearEntry.key;
        final months = yearEntry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Islamic Year Header - Using the new fixed header
            _buildIslamicYearViewHeader(year),
            const SizedBox(height: 10),
            // Islamic Months grid for this year
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: months.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 0,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, monthIndex) {
                final gregorianMonth = months[monthIndex];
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
                final lastGregorianDate = lastDayOfHijriMonth.hijriToGregorian(
                    lastDayOfHijriMonth.hYear,
                    lastDayOfHijriMonth.hMonth,
                    lastDayOfHijriMonth.hDay);

                // Calculate the first day to display (might be from previous month)
                final firstDisplayDate = firstGregorianDate.subtract(
                  Duration(days: firstGregorianDate.weekday % 7),
                );

                return InkWell(
                  onTap: () {
                    controller.setTargetHijriDate(hijri.hYear, hijri.hMonth);
                    viewTypeController.selectedViewType.value = 'Compact';
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4),
                        child: Text(
                          overflow: TextOverflow.ellipsis,
                          hijri.getLongMonthName(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Card(
                          color: TColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                const SizedBox(height: 6),
                                // Week Days Header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    'S',
                                    'M',
                                    'T',
                                    'W',
                                    'T',
                                    'F',
                                    'S'
                                  ]
                                      .map((e) => Expanded(
                                            child: Center(
                                              child: Text(
                                                e,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                ),
                                const SizedBox(height: 6),
                                // Calendar Grid - Always show 6 weeks (42 days)
                                Expanded(
                                  child: GridView.builder(
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      mainAxisSpacing: 2,
                                      crossAxisSpacing: 2,
                                      childAspectRatio: 1.2,
                                    ),
                                    itemCount: 42, // 6 weeks * 7 days
                                    itemBuilder: (context, index) {
                                      final currentDate = firstDisplayDate
                                          .add(Duration(days: index));
                                      final currentHijri =
                                          HijriCalendar.fromDate(currentDate);
                                      final isToday = DateUtils.isSameDay(
                                          currentDate, DateTime.now());

                                      // Check if the date belongs to the current month
                                      final isCurrentMonth = !currentDate
                                              .isBefore(firstGregorianDate) &&
                                          !currentDate
                                              .isAfter(lastGregorianDate);

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: isToday
                                              ? TColors.primary
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Center(
                                          child: Text(
                                            isCurrentMonth
                                                ? '${currentHijri.hDay}'
                                                : '',
                                            style: TextStyle(
                                              fontFamily: 'PublicSans',
                                              fontSize: 8,
                                              color: isToday
                                                  ? Colors.white
                                                  : isCurrentMonth
                                                      ? TColors.black
                                                      : Colors.transparent,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildGregorianYearView() {
    // Group months by Gregorian year
    Map<int, List<DateTime>> gregorianMonthsByYear = {};
    for (var month in controller.monthList) {
      if (!gregorianMonthsByYear.containsKey(month.year)) {
        gregorianMonthsByYear[month.year] = [];
      }
      gregorianMonthsByYear[month.year]!.add(month);
    }

    var gregorianYearEntries = gregorianMonthsByYear.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView.builder(
      itemCount: gregorianYearEntries.length,
      itemBuilder: (context, yearIndex) {
        final yearEntry = gregorianYearEntries[yearIndex];
        final year = yearEntry.key;
        final months = yearEntry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gregorian Year Header - Using the new fixed header
            _buildGregorianYearViewHeader(year),
            const SizedBox(height: 10),
            // Gregorian Months grid for this year
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: months.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 0,
                childAspectRatio: 0.85,
              ),
              itemBuilder: (context, monthIndex) {
                final gregorianMonth = months[monthIndex];

                // Calculate first and last day of Gregorian month
                final firstDayOfMonth =
                    DateTime(gregorianMonth.year, gregorianMonth.month, 1);
                final lastDayOfMonth =
                    DateTime(gregorianMonth.year, gregorianMonth.month + 1, 0);

                // Calculate the first day to display (might be from previous month)
                final firstDisplayDate = firstDayOfMonth.subtract(
                  Duration(days: firstDayOfMonth.weekday % 7),
                );

                return InkWell(
                  onTap: () {
                    // Navigate to the Gregorian month equivalent
                    final hijri = HijriCalendar.fromDate(gregorianMonth);
                    controller.setTargetHijriDate(hijri.hYear, hijri.hMonth);
                    viewTypeController.selectedViewType.value = 'Compact';
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 4),
                        child: Text(
                          overflow: TextOverflow.ellipsis,
                          DateFormat('MMMM').format(gregorianMonth),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Card(
                          color: TColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                const SizedBox(height: 6),
                                // Week Days Header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    'S',
                                    'M',
                                    'T',
                                    'W',
                                    'T',
                                    'F',
                                    'S'
                                  ]
                                      .map((e) => Expanded(
                                            child: Center(
                                              child: Text(
                                                e,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                ),
                                const SizedBox(height: 6),
                                // Calendar Grid - Always show 6 weeks (42 days)
                                Expanded(
                                  child: GridView.builder(
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7,
                                      mainAxisSpacing: 2,
                                      crossAxisSpacing: 2,
                                      childAspectRatio: 1.2,
                                    ),
                                    itemCount: 42, // 6 weeks * 7 days
                                    itemBuilder: (context, index) {
                                      final currentDate = firstDisplayDate
                                          .add(Duration(days: index));
                                      final isToday = DateUtils.isSameDay(
                                          currentDate, DateTime.now());

                                      // Check if the date belongs to the current month
                                      final isCurrentMonth =
                                          currentDate.month ==
                                                  gregorianMonth.month &&
                                              currentDate.year ==
                                                  gregorianMonth.year;

                                      return Container(
                                        decoration: BoxDecoration(
                                          color: isToday
                                              ? TColors.primary
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Center(
                                          child: Text(
                                            isCurrentMonth
                                                ? '${currentDate.day}'
                                                : '',
                                            style: TextStyle(
                                              fontFamily: 'PublicSans',
                                              fontSize: 8,
                                              color: isToday
                                                  ? Colors.white
                                                  : isCurrentMonth
                                                      ? TColors.black
                                                      : Colors.transparent,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
          title: "",
          showLeading: false,
          showOtherIcons: false,
          showSearch: true,
          onViewTypeTap: () {
            showViewTypeMenu(Get.context!);
          }),
      body: Obx(() {
        if (controller.monthList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                child: Obx(() {
                  if (displayService.isIslamicPrimary) {
                    // Show Islamic calendar view
                    // Group months by Hijri year
                    Map<int, List<DateTime>> monthsByYear = {};
                    for (var month in controller.monthList) {
                      final hijri = HijriCalendar.fromDate(month);
                      if (!monthsByYear.containsKey(hijri.hYear)) {
                        monthsByYear[hijri.hYear] = [];
                      }
                      monthsByYear[hijri.hYear]!.add(month);
                    }

                    // Convert to a list of entries sorted by year
                    var yearEntries = monthsByYear.entries.toList()
                      ..sort((a, b) => a.key.compareTo(b.key));

                    return _buildIslamicYearView(yearEntries);
                  } else {
                    // Show Gregorian calendar view
                    return _buildGregorianYearView();
                  }
                }),
              ),
            ),
          ],
        );
      }),
    );
  }
}
