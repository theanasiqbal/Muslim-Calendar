// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:hijri/hijri_calendar.dart';
// import 'package:intl/intl.dart';
// import 'package:muslim_calendar/models/event_model_response.dart';
// import 'package:muslim_calendar/views/features/Calender/calender_settings_screen.dart';
// import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart'; // Add this import
// import '../../../common/widgets/CustomGraidentLine.dart';
// import '../../../common/widgets/custom_app_bar.dart';
// import '../../../common/widgets/viewTypeSelector.dart';
// import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
// import '../../../controllers/commonControllers/ViewTypeController.dart';
// import '../../../controllers/features/calenderController.dart';
// import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
// import '../../../utils/constants/colors.dart';

// class CompactCalendar extends StatefulWidget {
//   final DateTime? selectedDate;
//   final List<Event>? events;

//   const CompactCalendar({
//     super.key,
//     this.selectedDate,
//     this.events,
//   });

//   @override
//   State<CompactCalendar> createState() => _CompactCalendarState();
// }

// class _CompactCalendarState extends State<CompactCalendar> {
//   final HijriCalendarController controller = Get.put(HijriCalendarController());
//   final ViewTypeController viewTypeController = Get.put(ViewTypeController());
//   final CalendarDisplayService displayService =
//       Get.put(CalendarDisplayService());

//   late DateTime selectedDate;
//   late List<Event> events;
//   late PageController _pageController;

//   HijriAdjustmentController get hijriAdjustmentController {
//     try {
//       return Get.find<HijriAdjustmentController>();
//     } catch (e) {
//       return Get.put(HijriAdjustmentController());
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     selectedDate = widget.selectedDate ?? DateTime.now();
//     events = widget.events ?? EventsDataService.getSampleEvents();

//     // Initialize page controller to show selected date
//     final monthDates = _getMonthDates(selectedDate);
//     final initialIndex = monthDates
//         .indexWhere((date) => DateUtils.isSameDay(date, selectedDate));

//     _pageController = PageController(
//       initialPage: initialIndex >= 0 ? initialIndex : 0,
//       viewportFraction: 0.14, // Show ~7 dates at once
//     );
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   // Helper method to get adjusted Hijri date with offset
//   HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
//     final offset = hijriAdjustmentController.offset;
//     final adjustedDate = gregorianDate.add(Duration(days: offset));
//     return HijriCalendar.fromDate(adjustedDate);
//   }

//   // Helper function to get color based on event type - FIXED: All events use primary color
//   Color _getEventColor(String eventType) {
//     // Always return primary color for consistency
//     return TColors.primary;
//   }

//   // Navigate to event details screen
//   void _navigateToEventDetails(Event event) {
//     Get.to(() => EventDetailsScreen(
//           event: event,
//           eventColor: _getEventColor(event.eventType),
//         ));
//   }

//   // Get all dates in the current Hijri month
//   List<DateTime> _getMonthDates(DateTime baseDate) {
//     final hijri = _getAdjustedHijriDate(baseDate);
//     final firstDayOfHijriMonth = HijriCalendar()
//       ..hYear = hijri.hYear
//       ..hMonth = hijri.hMonth
//       ..hDay = 1;

//     final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
//         firstDayOfHijriMonth.hYear,
//         firstDayOfHijriMonth.hMonth,
//         firstDayOfHijriMonth.hDay);

//     List<DateTime> dates = [];
//     for (int i = 0; i < hijri.lengthOfMonth; i++) {
//       dates.add(DateTime(
//         firstGregorianDate.year,
//         firstGregorianDate.month,
//         firstGregorianDate.day + i,
//       ));
//     }
//     return dates;
//   }

//   // Get all-day events for the current date
//   List<Event> _getAllDayEvents(DateTime date) {
//     return EventsDataService.getEventsForDate(events, date)
//         .where((event) => event.isAllDay)
//         .toList();
//   }

//   // Get timed events for the current date
//   List<Event> _getTimedEvents(DateTime date) {
//     return EventsDataService.getEventsForDate(events, date)
//         .where((event) => !event.isAllDay)
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final hijri = _getAdjustedHijriDate(selectedDate);
//     final gregorian = selectedDate;

//     return Scaffold(
//       appBar: CustomAppBar(
//         title: displayService.isIslamicPrimary
//             ? hijri.getLongMonthName() // Islamic month name
//             : DateFormat('MMMM').format(gregorian), // Gregorian month name
//         showLeading: true,
//         showSearch: true,
//         onLeadingTap: () {
//           Get.back();
//         },
//         onViewTypeTap: () {
//           showViewTypeMenu(Get.context!);
//         },
//         onInfoTap: () {
//           Get.to(() => const CalendarSettingsScreen());
//         },
//       ),
//       body: Obx(() {
//         // Force rebuild when hijri offset changes
//         final currentOffset = hijriAdjustmentController.offset;
//         final monthDates = _getMonthDates(selectedDate);

//         return Column(
//           children: [
//             // Horizontal scrolling month view
//             _buildHorizontalMonthCalendar(monthDates),

//             // Header with current date info
//             _buildHeader(),

//             // All day events
//             _buildAllDayEvents(),

//             // Time Slots - FIXED: Added flexible to prevent overflow
//             Expanded(
//               child: SingleChildScrollView(
//                 child: _buildTimeSlots(),
//               ),
//             ),
//           ],
//         );
//       }),
//     );
//   }

//   Widget _buildHorizontalMonthCalendar(List<DateTime> monthDates) {
//     return Container(
//       height: 110,
//       padding: const EdgeInsets.symmetric(vertical: 13),
//       child: Column(
//         children: [
//           // Combined weekday letters and dates in single PageView
//           SizedBox(
//             height: 84,
//             child: Stack(
//               children: [
//                 // PageView for scrollable dates
//                 PageView.builder(
//                   controller: _pageController,
//                   itemCount: monthDates.length,
//                   onPageChanged: (index) {
//                     setState(() {
//                       selectedDate = monthDates[index];
//                     });
//                   },
//                   itemBuilder: (context, index) {
//                     final date = monthDates[index];
//                     final dayHijri = _getAdjustedHijriDate(date);
//                     final isSelected = DateUtils.isSameDay(date, selectedDate);
//                     final isToday = DateUtils.isSameDay(date, DateTime.now());

//                     // Get events for this date to show indicators
//                     final dayEvents =
//                         EventsDataService.getEventsForDate(events, date);

//                     return GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           selectedDate = date;
//                         });
//                         // Animate to the selected page
//                         _pageController.animateToPage(
//                           index,
//                           duration: const Duration(milliseconds: 300),
//                           curve: Curves.easeInOut,
//                         );
//                       },
//                       child: Center(
//                         child: Column(
//                           children: [
//                             // Weekday letter at top
//                             Text(
//                               DateFormat('E').format(date)[0],
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: isSelected
//                                     ? TColors.primary
//                                     : TColors
//                                         .textHintColor, // Always enabled color
//                                 fontWeight: isSelected
//                                     ? FontWeight.w400
//                                     : FontWeight.normal,
//                               ),
//                             ),

//                             const SizedBox(height: 8),

//                             // Space for the gradient line (but don't put it here)
//                             const SizedBox(height: 2),

//                             const SizedBox(height: 14),

//                             // Date container
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               crossAxisAlignment: CrossAxisAlignment.end,
//                               children: [
//                                 Container(
//                                   width: 20,
//                                   height: 20,
//                                   decoration: BoxDecoration(
//                                     color: isSelected
//                                         ? TColors.primary
//                                         : (isToday
//                                             ? TColors.primary.withOpacity(0.3)
//                                             : null),
//                                     borderRadius: BorderRadius.circular(14),
//                                     border: isToday && !isSelected
//                                         ? Border.all(
//                                             color: TColors.primary, width: 1.5)
//                                         : null,
//                                   ),
//                                   child: Center(
//                                     child: Obx(() => Text(
//                                           displayService.isIslamicPrimary
//                                               ? '${dayHijri.hDay}'
//                                               : '${date.day}',
//                                           style: TextStyle(
//                                             color: isSelected
//                                                 ? TColors.white
//                                                 : (isToday
//                                                     ? TColors.primary
//                                                     : const Color.fromRGBO(
//                                                         33, 43, 54, 1)),
//                                             fontSize: 12,
//                                             fontWeight: FontWeight.w400,
//                                             fontFamily: 'PublicSans',
//                                           ),
//                                         )),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 0),
//                                 Obx(() => Text(
//                                       displayService.isIslamicPrimary
//                                           ? '${date.day}'
//                                           : '${dayHijri.hDay}',
//                                       style: const TextStyle(
//                                         fontFamily: 'PublicSans',
//                                         fontSize: 9,
//                                         color: Color.fromRGBO(33, 43, 54, 1),
//                                       ),
//                                     )),
//                               ],
//                             ),

//                             // Event indicators
//                             const SizedBox(height: 4),
//                             if (dayEvents.isNotEmpty)
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: dayEvents
//                                     .take(3)
//                                     .map((event) => Container(
//                                           width: 5,
//                                           height: 5,
//                                           margin: const EdgeInsets.symmetric(
//                                               horizontal: 1),
//                                           decoration: BoxDecoration(
//                                             color:
//                                                 _getEventColor(event.eventType),
//                                             borderRadius:
//                                                 BorderRadius.circular(2.5),
//                                           ),
//                                         ))
//                                     .toList(),
//                               )
//                             else
//                               const SizedBox(
//                                   height: 5), // Maintain consistent spacing
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//                 // Continuous gradient line positioned over the PageView
//                 const Positioned(
//                   top: 32, // Position it between weekday letters and dates
//                   left: 16,
//                   right: 16,
//                   child: CustomGradientLine(),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     final hijri = _getAdjustedHijriDate(selectedDate);
//     final gregorian = selectedDate;

//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12.0, top: 8, left: 20, right: 20),
//       child: Column(
//         children: [
//           // Full date in format "Friday-14 Dhu al-Qidah, 1446 H"
//           Obx(() => Text(
//                 displayService.isIslamicPrimary
//                     ? '${DateFormat('EEEE').format(gregorian)}-${hijri.hDay} ${hijri.getLongMonthName()}, ${hijri.hYear} H'
//                     : '${DateFormat('EEEE, MMMM d, yyyy').format(gregorian)} - ${hijri.hDay} ${hijri.getShortMonthName()}',
//                 style: const TextStyle(
//                     fontSize: 14,
//                     fontFamily: 'PublicSans',
//                     fontWeight: FontWeight.w400,
//                     color: Color.fromRGBO(33, 43, 54, 1),
//                     height: 1.5),
//               )),
//         ],
//       ),
//     );
//   }

//   Widget _buildAllDayEvents() {
//     final allDayEvents = _getAllDayEvents(selectedDate);

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Row(
//         children: [
//           const Text(
//             'all-day',
//             style: TextStyle(color: TColors.black, fontSize: 12),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: allDayEvents.isEmpty
//                 ? Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: TColors.grey.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(50),
//                       border: Border.all(color: TColors.grey.withOpacity(0.3)),
//                     ),
//                     child: const Text(
//                       'No all-day events',
//                       style: TextStyle(
//                         fontFamily: "PublicSans",
//                         color: TColors.grey,
//                         fontSize: 12,
//                       ),
//                     ),
//                   )
//                 : SingleChildScrollView(
//                     child: Column(
//                       children: allDayEvents
//                           .map((event) => GestureDetector(
//                                 onTap: () => _navigateToEventDetails(event),
//                                 child: Container(
//                                   margin: const EdgeInsets.only(bottom: 4),
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 10, vertical: 6),
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     color: Color.fromRGBO(112, 205, 187, 1),
//                                     borderRadius: BorderRadius.circular(50),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Container(
//                                         height: 9,
//                                         width: 9,
//                                         decoration: BoxDecoration(
//                                           color: TColors.allDayEvent,
//                                           borderRadius:
//                                               BorderRadius.circular(20),
//                                         ),
//                                       ),
//                                       const SizedBox(width: 8),
//                                       Expanded(
//                                         child: Text(
//                                           event.title,
//                                           style: const TextStyle(
//                                             color: TColors.darkGrey,
//                                             fontSize: 9,
//                                             fontFamily: 'PublicSans',
//                                             fontWeight: FontWeight.w400,
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ))
//                           .toList(),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTimeSlots() {
//     final timedEvents = _getTimedEvents(selectedDate);

//     return Column(
//       children: List.generate(24, (index) {
//         // Convert 24-hour index to 12-hour format
//         final hour = index % 12 == 0 ? 12 : index % 12;
//         final period = index < 12 ? 'am' : 'pm';

//         // Get events for this hour
//         final hourEvents = timedEvents.where((event) {
//           if (event.time != null && event.time!.isNotEmpty) {
//             try {
//               // Parse event time (assuming format like "7:30 PM" or "2:30 PM - 3:30 PM")
//               final timeString = event.time!.split(' - ')[0]; // Get start time
//               final eventTime = DateFormat('h:mm a').parse(timeString);
//               return eventTime.hour ==
//                   (index == 0
//                       ? 12
//                       : index > 12
//                           ? index
//                           : index);
//             } catch (e) {
//               // If time parsing fails, try to match hour differently
//               final timeStr = event.time!.toLowerCase();
//               if (timeStr.contains('${hour.toString().padLeft(2, '0')}:') &&
//                   timeStr.contains(period.toLowerCase())) {
//                 return true;
//               }
//               return false;
//             }
//           }
//           return false;
//         }).toList();

//         return Container(
//           height: 44,
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Row(
//             children: [
//               SizedBox(
//                   width: 50,
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '$hour ',
//                         style: const TextStyle(
//                             color: Color.fromRGBO(33, 43, 54, 1),
//                             fontSize: 12,
//                             height: 1.5,
//                             fontFamily: 'PublicSans',
//                             fontWeight: FontWeight.w400),
//                       ),
//                       Baseline(
//                         baseline: 18, // tweak this value until it looks perfect
//                         baselineType: TextBaseline.alphabetic,
//                         child: Text(
//                           '$period',
//                           style: const TextStyle(
//                               color: Color.fromRGBO(33, 43, 54, 1),
//                               fontSize: 10, // slightly smaller for better look
//                               height: 1.5,
//                               fontFamily: 'PublicSans',
//                               fontWeight: FontWeight.w400),
//                         ),
//                       ),
//                     ],
//                   )),
//               Expanded(
//                 child: Stack(
//                   children: [
//                     const Positioned(
//                       top: 0,
//                       left: 0,
//                       right: 0,
//                       child: CustomGradientLine(),
//                     ),
//                     if (hourEvents.isNotEmpty)
//                       ...hourEvents.asMap().entries.map((entry) {
//                         final eventIndex = entry.key;
//                         final event = entry.value;
//                         return Positioned(
//                           top: 2 + (eventIndex * 20.0),
//                           left: 3,
//                           right: 8,
//                           child: GestureDetector(
//                             onTap: () => _navigateToEventDetails(event),
//                             child: Container(
//                                 height: 41,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 4,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: Color.fromRGBO(112, 205, 187, 1),
//                                   borderRadius: BorderRadius.circular(6),
//                                 ),
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     // Vertical line
//                                     Padding(
//                                       padding:
//                                           const EdgeInsets.only(left: 13.0),
//                                       child: Container(
//                                         width: 1,
//                                         height: 28, // adjust as per design
//                                         color: TColors.darkGrey,
//                                         margin: const EdgeInsets.only(right: 6),
//                                       ),
//                                     ),

//                                     // Title + Location
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           // Event Title
//                                           Text(
//                                             event.title,
//                                             style: const TextStyle(
//                                               color: TColors.darkGrey,
//                                               fontSize: 9,
//                                               fontFamily: 'PublicSans',
//                                               fontWeight: FontWeight.w400,
//                                             ),
//                                             overflow: TextOverflow.ellipsis,
//                                           ),

//                                           const SizedBox(height: 6),

//                                           // Location Row
//                                           Row(
//                                             children: [
//                                               const Icon(
//                                                 Icons.location_on,
//                                                 size: 9,
//                                                 color: TColors.darkGrey,
//                                               ),
//                                               const SizedBox(width: 1),
//                                               Expanded(
//                                                 child: Text(
//                                                   event.location ?? "",
//                                                   style: const TextStyle(
//                                                     color: TColors.darkGrey,
//                                                     fontSize: 9,
//                                                     fontFamily: 'PublicSans',
//                                                     fontWeight: FontWeight.w400,
//                                                   ),
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 )),
//                           ),
//                         );
//                       }).toList(),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       }),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/views/features/Calender/calender_settings_screen.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';
import '../../../common/widgets/CustomGraidentLine.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';

class CompactCalendar extends StatefulWidget {
  final DateTime? selectedDate;
  final List<Datum>? events;

  const CompactCalendar({
    super.key,
    this.selectedDate,
    this.events,
  });

  @override
  State<CompactCalendar> createState() => _CompactCalendarState();
}

class _CompactCalendarState extends State<CompactCalendar> {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final CalendarDisplayService displayService =
      Get.put(CalendarDisplayService());

  late DateTime selectedDate;
  late List<Datum> events;
  late PageController _pageController;

  HijriAdjustmentController get hijriAdjustmentController {
    try {
      return Get.find<HijriAdjustmentController>();
    } catch (e) {
      return Get.put(HijriAdjustmentController());
    }
  }

  @override
  void initState() {
    super.initState();
    selectedDate = widget.selectedDate ?? DateTime.now();
    events = widget.events ?? [];

    print("Total events received: ${events.length}");
    for (var event in events) {
      print(
          "Event Date: ${event.eventDate}, Title: ${event.title}, StartTime: ${event.eventTime}, IsAllDay: ${event.isAllDay}");
    }

    // Initialize page controller to show selected date
    final monthDates = _getMonthDates(selectedDate);
    final initialIndex = monthDates
        .indexWhere((date) => DateUtils.isSameDay(date, selectedDate));

    _pageController = PageController(
      initialPage: initialIndex >= 0 ? initialIndex : 0,
      viewportFraction: 0.14, // Show ~7 dates at once
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Helper method to get adjusted Hijri date with offset
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    final offset = hijriAdjustmentController.offset;
    final adjustedDate = gregorianDate.add(Duration(days: offset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  // Helper function to get color based on event type - FIXED: All events use primary color
  Color _getEventColor(String? eventType) {
    if (eventType == null) return TColors.primary;

    switch (eventType.toLowerCase()) {
      case 'prayer':
        return TColors.warning;
      case 'personal':
        return TColors.primary;
      case 'spiritual practice':
        return TColors.allDayEvent;
      case 'fasting':
        return TColors.info;
      case 'charity':
        return TColors.allDayEvent;
      default:
        return TColors.primary;
    }
  }

  // Navigate to event details screen
  void _navigateToEventDetails(Datum event) {
    Get.to(() => EventDetailsScreen(
          event: event,
          eventColor: _getEventColor(event.eventType),
        ));
  }

  // Get all dates in the current Hijri month
  List<DateTime> _getMonthDates(DateTime baseDate) {
    final hijri = _getAdjustedHijriDate(baseDate);
    final firstDayOfHijriMonth = HijriCalendar()
      ..hYear = hijri.hYear
      ..hMonth = hijri.hMonth
      ..hDay = 1;

    final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
        firstDayOfHijriMonth.hYear,
        firstDayOfHijriMonth.hMonth,
        firstDayOfHijriMonth.hDay);

    List<DateTime> dates = [];
    for (int i = 0; i < hijri.lengthOfMonth; i++) {
      dates.add(DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        firstGregorianDate.day + i,
      ));
    }
    return dates;
  }

  // Get events for a specific date
  List<Datum> _getEventsForDate(DateTime date) {
    return events.where((event) {
      if (event.eventDate == null) return false;
      return DateUtils.isSameDay(event.eventDate!, date);
    }).toList();
  }

  // Get all-day events for the current date
  List<Datum> _getAllDayEvents(DateTime date) {
    return _getEventsForDate(date)
        .where((event) => event.isAllDay == true)
        .toList();
  }

  // Get timed events for the current date
  List<Datum> _getTimedEvents(DateTime date) {
    return _getEventsForDate(date)
        .where((event) => event.isAllDay != true)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final hijri = _getAdjustedHijriDate(selectedDate);
    final gregorian = selectedDate;

    return Scaffold(
      appBar: CustomAppBar(
        title: displayService.isIslamicPrimary
            ? hijri.getLongMonthName() // Islamic month name
            : DateFormat('MMMM').format(gregorian), // Gregorian month name
        showLeading: true,
        showSearch: true,
        onLeadingTap: () {
          Get.back();
        },
        onViewTypeTap: () {
          showViewTypeMenu(Get.context!);
        },
        onInfoTap: () {
          Get.to(() => const CalendarSettingsScreen());
        },
      ),
      body: Obx(() {
        // Force rebuild when hijri offset changes
        final currentOffset = hijriAdjustmentController.offset;
        final monthDates = _getMonthDates(selectedDate);

        return Column(
          children: [
            // Horizontal scrolling month view
            _buildHorizontalMonthCalendar(monthDates),

            // Header with current date info
            _buildHeader(),

            // All day events
            _buildAllDayEvents(),

            // Time Slots - FIXED: Added flexible to prevent overflow
            Expanded(
              child: SingleChildScrollView(
                child: _buildTimeSlots(),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHorizontalMonthCalendar(List<DateTime> monthDates) {
    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Column(
        children: [
          // Combined weekday letters and dates in single PageView
          SizedBox(
            height: 84,
            child: Stack(
              children: [
                // PageView for scrollable dates
                PageView.builder(
                  controller: _pageController,
                  itemCount: monthDates.length,
                  onPageChanged: (index) {
                    setState(() {
                      selectedDate = monthDates[index];
                    });
                  },
                  itemBuilder: (context, index) {
                    final date = monthDates[index];
                    final dayHijri = _getAdjustedHijriDate(date);
                    final isSelected = DateUtils.isSameDay(date, selectedDate);
                    final isToday = DateUtils.isSameDay(date, DateTime.now());

                    // Get events for this date to show indicators
                    final dayEvents = _getEventsForDate(date);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDate = date;
                        });
                        // Animate to the selected page
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Center(
                        child: Column(
                          children: [
                            // Weekday letter at top
                            Text(
                              DateFormat('E').format(date)[0],
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? TColors.primary
                                    : TColors
                                        .textHintColor, // Always enabled color
                                fontWeight: isSelected
                                    ? FontWeight.w400
                                    : FontWeight.normal,
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Space for the gradient line (but don't put it here)
                            const SizedBox(height: 2),

                            const SizedBox(height: 14),

                            // Date container
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? TColors.primary
                                        : (isToday
                                            ? TColors.primary.withOpacity(0.3)
                                            : null),
                                    borderRadius: BorderRadius.circular(14),
                                    border: isToday && !isSelected
                                        ? Border.all(
                                            color: TColors.primary, width: 1.5)
                                        : null,
                                  ),
                                  child: Center(
                                    child: Obx(() => Text(
                                          displayService.isIslamicPrimary
                                              ? '${dayHijri.hDay}'
                                              : '${date.day}',
                                          style: TextStyle(
                                            color: isSelected
                                                ? TColors.white
                                                : (isToday
                                                    ? TColors.primary
                                                    : const Color.fromRGBO(
                                                        33, 43, 54, 1)),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                            fontFamily: 'PublicSans',
                                          ),
                                        )),
                                  ),
                                ),
                                const SizedBox(width: 0),
                                Obx(() => Text(
                                      displayService.isIslamicPrimary
                                          ? '${date.day}'
                                          : '${dayHijri.hDay}',
                                      style: const TextStyle(
                                        fontFamily: 'PublicSans',
                                        fontSize: 9,
                                        color: Color.fromRGBO(33, 43, 54, 1),
                                      ),
                                    )),
                              ],
                            ),

                            // Event indicators
                            const SizedBox(height: 4),
                            if (dayEvents.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: dayEvents
                                    .take(3)
                                    .map((event) => Container(
                                          width: 5,
                                          height: 5,
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 1),
                                          decoration: BoxDecoration(
                                            color:
                                                _getEventColor(event.eventType),
                                            borderRadius:
                                                BorderRadius.circular(2.5),
                                          ),
                                        ))
                                    .toList(),
                              )
                            else
                              const SizedBox(
                                  height: 5), // Maintain consistent spacing
                          ],
                        ),
                      ),
                    );
                  },
                ),
                // Continuous gradient line positioned over the PageView
                const Positioned(
                  top: 32, // Position it between weekday letters and dates
                  left: 16,
                  right: 16,
                  child: CustomGradientLine(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final hijri = _getAdjustedHijriDate(selectedDate);
    final gregorian = selectedDate;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8, left: 20, right: 20),
      child: Column(
        children: [
          // Full date in format "Friday-14 Dhu al-Qidah, 1446 H"
          Obx(() => Text(
                displayService.isIslamicPrimary
                    ? '${DateFormat('EEEE').format(gregorian)}-${hijri.hDay} ${hijri.getLongMonthName()}, ${hijri.hYear} H'
                    : '${DateFormat('EEEE, MMMM d, yyyy').format(gregorian)} - ${hijri.hDay} ${hijri.getShortMonthName()}',
                style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'PublicSans',
                    fontWeight: FontWeight.w400,
                    color: Color.fromRGBO(33, 43, 54, 1),
                    height: 1.5),
              )),
        ],
      ),
    );
  }

  Widget _buildAllDayEvents() {
    final allDayEvents = _getAllDayEvents(selectedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text(
            'all-day',
            style: TextStyle(color: TColors.black, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: allDayEvents.isEmpty
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: TColors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: TColors.grey.withOpacity(0.3)),
                    ),
                    child: const Text(
                      'No all-day events',
                      style: TextStyle(
                        fontFamily: "PublicSans",
                        color: TColors.grey,
                        fontSize: 12,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: allDayEvents
                          .map((event) => GestureDetector(
                                onTap: () => _navigateToEventDetails(event),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 4),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Color.fromRGBO(112, 205, 187, 1),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 9,
                                        width: 9,
                                        decoration: BoxDecoration(
                                          color: TColors.allDayEvent,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          event.title ?? "Untitled Event",
                                          style: const TextStyle(
                                            color: TColors.darkGrey,
                                            fontSize: 9,
                                            fontFamily: 'PublicSans',
                                            fontWeight: FontWeight.w400,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlots() {
    final timedEvents = _getTimedEvents(selectedDate);

    // Add this debug print to see what events you have
    print("Timed events for ${selectedDate.toString()}: ${timedEvents.length}");
    for (var event in timedEvents) {
      print(
          "Event: ${event.title}, StartTime: ${event.eventTime}, EventTime: ${event.endRecurring}");
    }

    return Column(
      children: List.generate(24, (index) {
        // Convert 24-hour index to 12-hour format
        final hour = index % 12 == 0 ? 12 : index % 12;
        final period = index < 12 ? 'am' : 'pm';

        // Get events for this hour
        final hourEvents = timedEvents.where((event) {
          // Try both startTime and eventTime properties
          final timeField = event.eventTime ?? event.eventTime;

          if (timeField != null && timeField.isNotEmpty) {
            try {
              // Parse event time (assuming format like "7:30 PM" or "2:30 PM - 3:30 PM")
              final timeString = timeField.split(' - ')[0]; // Get start time
              final eventTime = DateFormat('h:mm a').parse(timeString);

              final targetHour =
                  index == 0 ? 12 : (index > 12 ? index - 12 : index);

              return eventTime.hour == targetHour;
            } catch (e) {
              print("Time parsing error for '${timeField}': $e");
              // If time parsing fails, try to match hour differently
              final timeStr = timeField.toLowerCase();
              if (timeStr.contains('${hour.toString().padLeft(2, '0')}:') &&
                  timeStr.contains(period.toLowerCase())) {
                return true;
              }
              return false;
            }
          }
          return false;
        }).toList();
        return Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                  width: 50,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$hour ',
                        style: const TextStyle(
                            color: Color.fromRGBO(33, 43, 54, 1),
                            fontSize: 12,
                            height: 1.5,
                            fontFamily: 'PublicSans',
                            fontWeight: FontWeight.w400),
                      ),
                      Baseline(
                        baseline: 18, // tweak this value until it looks perfect
                        baselineType: TextBaseline.alphabetic,
                        child: Text(
                          '$period',
                          style: const TextStyle(
                              color: Color.fromRGBO(33, 43, 54, 1),
                              fontSize: 10, // slightly smaller for better look
                              height: 1.5,
                              fontFamily: 'PublicSans',
                              fontWeight: FontWeight.w400),
                        ),
                      ),
                    ],
                  )),
              Expanded(
                child: Stack(
                  children: [
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: CustomGradientLine(),
                    ),
                    if (hourEvents.isNotEmpty)
                      ...hourEvents.asMap().entries.map((entry) {
                        final eventIndex = entry.key;
                        final event = entry.value;
                        return Positioned(
                          top: 2 + (eventIndex * 20.0),
                          left: 3,
                          right: 8,
                          child: GestureDetector(
                            onTap: () => _navigateToEventDetails(event),
                            child: Container(
                                height: 41,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Color.fromRGBO(112, 205, 187, 1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Vertical line
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(left: 13.0),
                                      child: Container(
                                        width: 1,
                                        height: 28, // adjust as per design
                                        color: TColors.darkGrey,
                                        margin: const EdgeInsets.only(right: 6),
                                      ),
                                    ),

                                    // Title + Location
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Event Title
                                          Text(
                                            event.title ?? "Untitled Event",
                                            style: const TextStyle(
                                              color: TColors.darkGrey,
                                              fontSize: 9,
                                              fontFamily: 'PublicSans',
                                              fontWeight: FontWeight.w400,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),

                                          const SizedBox(height: 6),

                                          // Location Row
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.location_on,
                                                size: 9,
                                                color: TColors.darkGrey,
                                              ),
                                              const SizedBox(width: 1),
                                              Expanded(
                                                child: Text(
                                                  event.location?.name ?? "",
                                                  style: const TextStyle(
                                                    color: TColors.darkGrey,
                                                    fontSize: 9,
                                                    fontFamily: 'PublicSans',
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )),
                          ),
                        );
                      }).toList(),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
