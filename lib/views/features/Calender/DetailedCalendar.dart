import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';
import 'package:timeline_tile/timeline_tile.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../models/eventModel.dart';
import '../../../utils/constants/colors.dart';

class DetailedCalendar extends StatefulWidget {
  const DetailedCalendar({super.key});

  @override
  State<DetailedCalendar> createState() => _DetailedCalendarState();
}

class _DetailedCalendarState extends State<DetailedCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());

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
      date: DateTime.now().add(Duration(days: 1)),
      eventType: 'family',
    ),
  ];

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
                                  child: Column(
                                    children: [
                                      Text(
                                        hijri.getLongMonthName(),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: TColors.primary,
                                        ),
                                      ),
                                    ],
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
                                    print("english");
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
                          const CustomGradientLine(),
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
                                        _showEventBottomSheet(
                                            context, currentDate);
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
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                              controller.showCalendarType.value
                                                  ? '${currentDate.day}'
                                                  : '${currentHijri.hDay}',
                                              style: const TextStyle(
                                                  fontFamily: 'PublicSans',
                                                  fontSize: 10,
                                                  color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 2,
                                        ),
                                        if (dayEvents.isNotEmpty)
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: dayEvents
                                                .map(
                                                  (event) => Expanded(
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: _getEventColor(
                                                            event.eventType),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(100),
                                                      ),
                                                      height: 3,
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 1,
                                                          vertical: 4),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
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

  void _showEventBottomSheet(BuildContext context, DateTime date) {
    final dayEvents =
        events.where((e) => DateUtils.isSameDay(e.date, date)).toList();
    final hijriDate = HijriCalendar.fromDate(date);

    // Function to get ordinal suffix for day (1st, 2nd, 3rd, etc.)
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

    showModalBottomSheet(
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TIconSvg.buildSvgPicture(
                      src: 'assets/icons/bottomSheetDot.svg',
                      height: 14,
                      width: 14,
                    ),
                    Expanded(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 15,
                            color: TColors.white,
                            fontFamily: 'PublicSans',
                            fontWeight: FontWeight.w600,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  '${hijriDate.hDay}${_getOrdinalSuffix(hijriDate.hDay)} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} AH',
                            ),
                            const TextSpan(text: ' - '),
                            TextSpan(
                              text: DateFormat('EEEE, d MMMM, y').format(date),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Timeline Container
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: dayEvents.length,
                  itemBuilder: (context, index) {
                    final event = dayEvents[index];
                    return TimelineTile(
                      // alignment: TimelineAlign.manual,
                      // lineXY: 0.1,
                      isFirst: index == 0,
                      // isLast: index == dayEvents.length - 1,
                      indicatorStyle: const IndicatorStyle(
                        width: 20,
                        color: TColors.primary,
                        padding: EdgeInsets.all(6),
                      ),
                      beforeLineStyle: const LineStyle(
                        color: TColors.grey,
                        thickness: 3,
                      ),
                      afterLineStyle: const LineStyle(
                        color: TColors.grey,
                        thickness: 3,
                      ),
                      endChild: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                  color: _getEventColor(event.eventType),
                                  borderRadius: BorderRadius.circular(6)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14.0, vertical: 4),
                                child: Text(
                                  event.eventType.capitalizeFirst.toString(),
                                  style: const TextStyle(
                                      fontFamily: 'PublicSans',
                                      fontWeight: FontWeight.w600,
                                      color: TColors.white),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              event.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  event.time,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                                Text(
                                  event.location,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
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
      },
      backgroundColor: TColors.primary,
      context: context,
      isScrollControlled: true, // Added for better timeline scrolling
      barrierColor: TColors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30.0),
        ),
      ),
    );
  }
}

// Container(
//   decoration: const BoxDecoration(
//     color: Colors.white,
//     borderRadius: BorderRadius.only(
//       topLeft: Radius.circular(30),
//       topRight: Radius.circular(30),
//     ),
//   ),
//   child: Column(
//     mainAxisSize: MainAxisSize.min,
//     children: dayEvents
//         .map((event) => ListTile(
//               leading: Container(
//                 width: 10,
//                 height: 10,
//                 decoration: BoxDecoration(
//                   color: _getEventColor(event.eventType),
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               title: Text(event.title),
//               subtitle: Text('${event.time} • ${event.location}'),
//             ))
//         .toList(),
//   ),
// ),
