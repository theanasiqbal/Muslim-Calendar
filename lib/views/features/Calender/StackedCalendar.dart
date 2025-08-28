/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/views/features/Calender/calender_settings_screen.dart';
import 'package:muslim_calendar/views/features/Calender/compactCalendar.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/event/_showEventBottomSheet.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../models/eventModel.dart';
import '../../../utils/constants/colors.dart';

class StackedCalendar extends StatefulWidget {
  const StackedCalendar({super.key});

  @override
  State<StackedCalendar> createState() => _StackedCalendarState();
}

class _StackedCalendarState extends State<StackedCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _monthKey = GlobalKey();
  double _monthHeight = 300.0;

  // Sample events data
  final List<Event> events = [
    Event(
      title: 'Recite Surah Mulk',
      time: '7:30 PM',
      location: 'Anywhere',
      date: DateTime.now(),
      eventType: 'you',
    ),
    Event(
      title: 'Kids new session',
      time: '5:30 PM - 6:30 PM',
      location: 'Online',
      date: DateTime.now(),
      eventType: 'noor',
    ),
    Event(
      title: 'Checkup Dad',
      time: '2:30 PM - 3:30 PM',
      location: 'Srinagar',
      date: DateTime.now(),
      eventType: 'family',
    ),
    Event(
      title: 'Checkup Dad',
      time: '2:30 PM - 3:30 PM',
      location: 'Srinagar',
      date: DateTime.now().add(const Duration(days: 1)),
      eventType: 'family',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Scroll to target month after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateMonthHeight();
      _scrollToTargetMonth();
    });
  }

  @override
  void dispose() {
    // Clear the target values when leaving the screen
    controller.clearTargetHijriDate();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateMonthHeight() {
    final RenderBox? renderBox =
        _monthKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      setState(() {
        _monthHeight = renderBox.size.height;
      });
    }
  }

  void _scrollToTargetMonth() {
    int targetMonthIndex;

    // Get target values from controller
    final targetHijriYear = controller.targetHijriYear.value;
    final targetHijriMonth = controller.targetHijriMonth.value;

    // If we have a target month/year from the controller, scroll to that
    if (targetHijriMonth != null && targetHijriYear != null) {
      targetMonthIndex = controller.monthList.indexWhere((date) {
        final hijri = HijriCalendar.fromDate(date);
        return hijri.hMonth == targetHijriMonth &&
            hijri.hYear == targetHijriYear;
      });
    } else {
      // Otherwise scroll to current month
      final now = DateTime.now();
      targetMonthIndex = controller.monthList.indexWhere(
          (date) => date.month == now.month && date.year == now.year);
    }

    if (targetMonthIndex != -1) {
      // Add a small delay to ensure the layout is fully built
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          final position = targetMonthIndex * _monthHeight;

          _scrollController.animateTo(
            position,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  // Helper function to get color based on event type
  Color _getEventColor(String eventType) {
    switch (eventType) {
      case 'noor':
        return TColors.warning;
      case 'family':
        return TColors.primary;
      case 'you':
        return TColors.allDayEvent;
      default:
        return TColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final estimatedMonthHeight = screenHeight * 0.45;

    return Scaffold(
      appBar: CustomAppBar(
        title: controller.targetHijriYear.value != null
            ? "${controller.targetHijriYear.value}"
            : "1447", // Show target year if available
        showLeading: true,
        showSearch: true,
        onLeadingTap: () {
          viewTypeController.setViewType('');
          Get.back();
        },
        onViewTypeTap: () {
          showViewTypeMenu(Get.context!);
        },
        onInfoTap: () {
          Get.to(() => const CalendarSettingsScreen()); // Navigate to settings
        },
      ),
      body: Obx(() {
        // Get target values from controller
        final targetHijriYear = controller.targetHijriYear.value;
        final targetHijriMonth = controller.targetHijriMonth.value;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 16),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: controller.monthList.length,
                  itemBuilder: (context, monthIndex) {
                    final gregorianMonth = controller.monthList[monthIndex];
                    final hijri = HijriCalendar.fromDate(gregorianMonth);

                    // Check if this is the target month (for highlighting)
                    final isTargetMonth = targetHijriMonth != null &&
                        targetHijriYear != null &&
                        hijri.hMonth == targetHijriMonth &&
                        hijri.hYear == targetHijriYear;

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
                      key: monthIndex == 0 ? _monthKey : null,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Container(
                        // decoration: isTargetMonth
                        //     ? BoxDecoration(
                        //         border: Border.all(
                        //           color: TColors.primary.withOpacity(0.5),
                        //           width: 2,
                        //         ),
                        //         borderRadius: BorderRadius.circular(12),
                        //       )
                        //: null,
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
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: isTargetMonth
                                            ? TColors.primary
                                            : TColors.primary,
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
                              children:
                                  const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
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
                            const CustomGradientLine(),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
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

                                // Get all events for this date
                                final dayEvents = events
                                    .where((event) => DateUtils.isSameDay(
                                        event.date, currentDate))
                                    .toList();

                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        if (dayEvents.isNotEmpty) {
                                          // showEventBottomSheet(
                                          //     context, currentDate, events);
                                          _navigateToCompactCalendar(
                                              currentDate);
                                        }
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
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
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 3.0),
                                                  child: Text(
                                                    controller.showCalendarType
                                                            .value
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
                                                controller
                                                        .showCalendarType.value
                                                    ? '${currentDate.day}'
                                                    : '${currentHijri.hDay}',
                                                style: const TextStyle(
                                                    fontFamily: 'PublicSans',
                                                    fontSize: 10,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          // if (dayEvents.isNotEmpty)
                                          //   Row(
                                          //     mainAxisAlignment:
                                          //         MainAxisAlignment.center,
                                          //     children: dayEvents
                                          //         .map(
                                          //           (event) => Expanded(
                                          //             child: Container(
                                          //               decoration:
                                          //                   BoxDecoration(
                                          //                 color: _getEventColor(
                                          //                     event.eventType),
                                          //                 borderRadius:
                                          //                     BorderRadius
                                          //                         .circular(50),
                                          //               ),
                                          //               height: 3,
                                          //               margin: const EdgeInsets
                                          //                   .symmetric(
                                          //                   horizontal: 1,
                                          //                   vertical: 4),
                                          //             ),
                                          //           ),
                                          //         )
                                          //         .toList(),
                                          //   ),
                                          if (dayEvents.isNotEmpty)
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                ...dayEvents
                                                    .take(
                                                        2) // Show first 2 events
                                                    .map(
                                                      (event) => Container(
                                                        width: 20,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: _getEventColor(
                                                              event.eventType),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(50),
                                                        ),
                                                        height: 2,
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            vertical: 2),
                                                      ),
                                                    ),
                                                if (dayEvents.length > 2)
                                                  Container(
                                                    width: 20,
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              50),
                                                    ),
                                                    height: 2,
                                                    margin: const EdgeInsets
                                                        .symmetric(vertical: 1),
                                                    child: Center(
                                                      child: Text(
                                                        '+${dayEvents.length - 2}',
                                                        style: const TextStyle(
                                                          fontSize: 8,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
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

void _navigateToCompactCalendar(DateTime selectedDate) {
  // You can pass the selected date to the controller if needed
  // controller.setSelectedDate(selectedDate);

  Get.to(
    () => CompactCalendar(),
    transition: Transition.rightToLeft,
    duration: const Duration(milliseconds: 300),
  );
}
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/views/features/Calender/compactCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/yearlyCalender.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/event/_showEventBottomSheet.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../models/eventModel.dart';
import '../../../utils/constants/colors.dart';
import 'calender_settings_screen.dart';

class StackedCalendar extends StatefulWidget {
  const StackedCalendar({super.key});

  @override
  State<StackedCalendar> createState() => _StackedCalendarrState();
}

class _StackedCalendarrState extends State<StackedCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final CalendarDisplayService displayService =
      Get.put(CalendarDisplayService());
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _monthKey = GlobalKey();
  double _monthHeight = 300.0;

  // Sample events data
  final List<Event> events = [
    Event(
      title: 'Recite Surah Mulk',
      time: '7:30 PM',
      location: 'Anywhere',
      date: DateTime.now(),
      eventType: 'you',
    ),
    Event(
      title: 'Kids new session',
      time: '5:30 PM - 6:30 PM',
      location: 'Online',
      date: DateTime.now(),
      eventType: 'noor',
    ),
    Event(
      title: 'Checkup Dad',
      time: '2:30 PM - 3:30 PM',
      location: 'Srinagar',
      date: DateTime.now(),
      eventType: 'family',
    ),
    Event(
      title: 'Checkup Dad',
      time: '2:30 PM - 3:30 PM',
      location: 'Srinagar',
      date: DateTime.now().add(const Duration(days: 1)),
      eventType: 'family',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Scroll to target month after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateMonthHeight();
      _scrollToTargetMonth();
    });
  }

  @override
  void dispose() {
    // Clear the target values when leaving the screen
    controller.clearTargetHijriDate();
    _scrollController.dispose();
    super.dispose();
  }

  void _calculateMonthHeight() {
    final RenderBox? renderBox =
        _monthKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      setState(() {
        _monthHeight = renderBox.size.height;
      });
    }
  }

  void _scrollToTargetMonth() {
    int targetMonthIndex;

    // Get target values from controller
    final targetHijriYear = controller.targetHijriYear.value;
    final targetHijriMonth = controller.targetHijriMonth.value;

    // If we have a target month/year from the controller, scroll to that
    if (targetHijriMonth != null && targetHijriYear != null) {
      targetMonthIndex = controller.monthList.indexWhere((date) {
        final hijri = HijriCalendar.fromDate(date);
        return hijri.hMonth == targetHijriMonth &&
            hijri.hYear == targetHijriYear;
      });
    } else {
      // Otherwise scroll to current month
      final now = DateTime.now();
      targetMonthIndex = controller.monthList.indexWhere(
          (date) => date.month == now.month && date.year == now.year);
    }

    if (targetMonthIndex != -1) {
      // Add a small delay to ensure the layout is fully built
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          final position = targetMonthIndex * _monthHeight;

          _scrollController.animateTo(
            position,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  // Helper function to get color based on event type
  Color _getEventColor(String eventType) {
    switch (eventType) {
      case 'noor':
        return TColors.warning;
      case 'family':
        return TColors.primary;
      case 'you':
        return TColors.allDayEvent;
      default:
        return TColors.grey;
    }
  }

  // Helper function to calculate the maximum height needed for a week
  double _calculateWeekHeight(List<List<Event>> weekEvents) {
    int maxEventsInWeek = 0;
    for (var dayEvents in weekEvents) {
      if (dayEvents.length > maxEventsInWeek) {
        maxEventsInWeek = dayEvents.length;
      }
    }

    // Base height for date numbers + spacing
    double baseHeight = 35.0;

    // Additional height per event (each event indicator is ~5px + spacing)
    double eventHeight = maxEventsInWeek * 8.0;

    // Minimum height to ensure proper spacing
    double minHeight = 55.0;

    return (baseHeight + eventHeight) > minHeight
        ? (baseHeight + eventHeight)
        : minHeight;
  }

  // Helper function to group dates into weeks
  List<List<Widget>> _buildCalendarWeeks(
    DateTime firstGregorianDate,
    int daysInHijriMonth,
    int firstWeekday,
    HijriCalendar hijri,
  ) {
    List<List<Widget>> weeks = [];
    List<Widget> currentWeek = [];

    // Add empty cells for days before the first day of the month
    for (int i = 0; i < firstWeekday; i++) {
      currentWeek.add(const SizedBox());
    }

    // Add all days of the month
    for (int dayIndex = 0; dayIndex < daysInHijriMonth; dayIndex++) {
      final currentDate = DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        firstGregorianDate.day + dayIndex,
      );
      final currentHijri = HijriCalendar.fromDate(currentDate);
      final isToday = DateUtils.isSameDay(currentDate, DateTime.now());

      // Only show dates that belong to this Hijri month
      if (currentHijri.hMonth != hijri.hMonth ||
          currentHijri.hYear != hijri.hYear) {
        currentWeek.add(const SizedBox());
      } else {
        // Get all events for this date
        final dayEvents = events
            .where((event) => DateUtils.isSameDay(event.date, currentDate))
            .toList();

        currentWeek.add(
          GestureDetector(
            onTap: () {
              if (dayEvents.isNotEmpty) {
                _navigateToCompactCalendar(currentDate);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Date display - Updated to use display service
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: isToday ? TColors.primary : null,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3.0),
                          child: Obx(() => Text(
                                displayService.isIslamicPrimary
                                    ? '${currentHijri.hDay}'
                                    : '${currentDate.day}',
                                style: TextStyle(
                                  color: isToday ? TColors.white : null,
                                  fontSize: 14,
                                  fontFamily: 'PublicSans',
                                ),
                              )),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Obx(() => Text(
                            displayService.isIslamicPrimary
                                ? '${currentDate.day}'
                                : '${currentHijri.hDay}',
                            style: const TextStyle(
                              fontFamily: 'PublicSans',
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          )),
                    ],
                  ),
                  const SizedBox(height: 2),

                  // Events display - using Flexible to prevent overflow
                  if (dayEvents.isNotEmpty)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...dayEvents
                            .take(2) // Show first 2 events
                            .map(
                              (event) => Container(
                                width: 20,
                                decoration: BoxDecoration(
                                  color: _getEventColor(event.eventType),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                height: 2,
                                margin: const EdgeInsets.symmetric(vertical: 2),
                              ),
                            ),
                        if (dayEvents.length > 2)
                          Container(
                            width: 20,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            height: 2,
                            margin: const EdgeInsets.symmetric(vertical: 1),
                            child: Center(
                              child: Text(
                                '+${dayEvents.length - 2}',
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      }

      // If we've filled a week (7 days), add it to weeks and start a new week
      if (currentWeek.length == 7) {
        weeks.add([...currentWeek]);
        currentWeek.clear();
      }
    }

    // Add the last week if it's not complete
    if (currentWeek.isNotEmpty) {
      // Fill the remaining days of the week with empty cells
      while (currentWeek.length < 7) {
        currentWeek.add(const SizedBox());
      }
      weeks.add(currentWeek);
    }

    return weeks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: controller.targetHijriYear.value != null
            ? "${controller.targetHijriYear.value}"
            : "1447", // Show target year if available
        showLeading: true,
        showSearch: true,
        onLeadingTap: () {
          viewTypeController.setViewType('');
          Get.back();
        },
        onViewTypeTap: () {
          showViewTypeMenu(Get.context!);
        },
        onInfoTap: () {
          Get.to(() => const CalendarSettingsScreen()); // Navigate to settings
        },
      ),
      body: Obx(() {
        // Get target values from controller
        final targetHijriYear = controller.targetHijriYear.value;
        final targetHijriMonth = controller.targetHijriMonth.value;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 16),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: controller.monthList.length,
                  itemBuilder: (context, monthIndex) {
                    final gregorianMonth = controller.monthList[monthIndex];
                    final hijri = HijriCalendar.fromDate(gregorianMonth);

                    // Check if this is the target month (for highlighting)
                    final isTargetMonth = targetHijriMonth != null &&
                        targetHijriYear != null &&
                        hijri.hMonth == targetHijriMonth &&
                        hijri.hYear == targetHijriYear;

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

                    // Build calendar weeks
                    final calendarWeeks = _buildCalendarWeeks(
                      firstGregorianDate,
                      daysInHijriMonth,
                      firstWeekday,
                      hijri,
                    );

                    return Padding(
                      key: monthIndex == 0 ? _monthKey : null,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        children: [
                          // Header - Updated with new switching logic
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Row(
                              children: [
                                Obx(() => InkWell(
                                      onTap: () {
                                        displayService.setIslamicPrimary();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: displayService.isIslamicPrimary
                                              ? TColors.grey.withOpacity(0.6)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              displayService.isIslamicPrimary
                                                  ? 16
                                                  : 0,
                                          vertical:
                                              displayService.isIslamicPrimary
                                                  ? 8
                                                  : 0,
                                        ),
                                        child: Text(
                                          hijri.getLongMonthName(),
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: TColors.primary,
                                          ),
                                        ),
                                      ),
                                    )),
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
                                Obx(() => InkWell(
                                      onTap: () {
                                        displayService.setGregorianPrimary();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: displayService
                                                  .isGregorianPrimary
                                              ? TColors.grey.withOpacity(0.6)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal:
                                              displayService.isGregorianPrimary
                                                  ? 16
                                                  : 0,
                                          vertical:
                                              displayService.isGregorianPrimary
                                                  ? 8
                                                  : 0,
                                        ),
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
                                    )),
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
                          const CustomGradientLine(),
                          const SizedBox(height: 10),

                          // Calendar weeks with dynamic height
                          Column(
                            children: calendarWeeks.map((week) {
                              // Calculate events for this week to determine height
                              List<List<Event>> weekEvents = [];
                              for (int i = 0; i < 7; i++) {
                                int dayIndex = calendarWeeks.indexOf(week) * 7 +
                                    i -
                                    firstWeekday;
                                if (dayIndex >= 0 &&
                                    dayIndex < daysInHijriMonth) {
                                  final currentDate = DateTime(
                                    firstGregorianDate.year,
                                    firstGregorianDate.month,
                                    firstGregorianDate.day + dayIndex,
                                  );
                                  final dayEvents = events
                                      .where((event) => DateUtils.isSameDay(
                                          event.date, currentDate))
                                      .toList();
                                  weekEvents.add(dayEvents);
                                } else {
                                  weekEvents.add([]);
                                }
                              }

                              double weekHeight =
                                  _calculateWeekHeight(weekEvents);

                              return Container(
                                height: weekHeight,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                child: Row(
                                  children: week
                                      .map((dayWidget) =>
                                          Expanded(child: dayWidget))
                                      .toList(),
                                ),
                              );
                            }).toList(),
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

void _navigateToCompactCalendar(DateTime selectedDate) {
  // You can pass the selected date to the controller if needed
  // controller.setSelectedDate(selectedDate);

  Get.to(
    () => CompactCalendar(),
    transition: Transition.rightToLeft,
    duration: const Duration(milliseconds: 300),
  );
}
