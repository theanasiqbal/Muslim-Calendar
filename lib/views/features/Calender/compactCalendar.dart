import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/utils/helpers/time_util.dart';
import 'package:muslim_calendar/views/features/Calender/calender_settings_screen.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';
import '../../../common/widgets/BottomNavBar.dart';
import '../../../common/widgets/CustomGraidentLine.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/view_controller/ViewTypeController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';
import '../Event/createEventScreen.dart';

class CompactCalendar extends StatefulWidget {
  final DateTime? selectedDate;
  final List<Datum>? events;
  final List<DatumForRemainders>? reminders;
  final bool? hasReminders; // Add this optional parameter

  const CompactCalendar({
    super.key,
    this.selectedDate,
    this.events,
    this.reminders,
    this.hasReminders,
  });

  @override
  State<CompactCalendar> createState() => _CompactCalendarState();
}

class _CompactCalendarState extends State<CompactCalendar> {
  final HijriCalendarController controller = Get.find();
  final ViewTypeController viewTypeController = Get.find();
  final CalendarDisplayService displayService = Get.find();
  final HijriAdjustmentController hijriAdjustmentController = Get.find();
  late DateTime selectedDate;
  late List<Datum> events;
  late List<DatumForRemainders> reminders; // Add this
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.selectedDate ?? DateTime.now();
    events = widget.events ?? [];
    reminders = widget.reminders ?? []; // Initialize reminders

    print("Total events received: ${events.length}");
    print("Total reminders received: ${reminders.length}"); // Debug reminders

    for (var event in events) {
      print(
          "Event Date: ${event.eventDate}, Title: ${event.title}, StartTime: ${event.eventTime}, IsAllDay: ${event.isAllDay}");
    }

    for (var reminder in reminders) {
      print(
          "Reminder Date: ${reminder.date}, Title: ${reminder.title}, Time: ${reminder.time}");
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

  // Helper method to get original Hijri date for month boundary checks
  HijriCalendar _getOriginalHijriDate(DateTime gregorianDate) {
    return HijriCalendar.fromDate(gregorianDate);
  }

// Get events for a specific date using Hijri-based matching
  List<Datum> _getEventsForDate(DateTime date) {
    final adjustedDateHijri = _getAdjustedHijriDate(date);

    return events.where((event) {
      if (event.eventDate == null) return false;

      // Compare using Hijri dates to maintain consistency with offset logic
      final eventHijri = _getOriginalHijriDate(event.eventDate!);
      return eventHijri.hDay == adjustedDateHijri.hDay &&
          eventHijri.hMonth == adjustedDateHijri.hMonth &&
          eventHijri.hYear == adjustedDateHijri.hYear;
    }).toList();
  }

// Get reminders for a specific date using Hijri-based matching
  List<DatumForRemainders> _getRemindersForDate(DateTime date) {
    final adjustedDateHijri = _getAdjustedHijriDate(date);

    return reminders.where((reminder) {
      if (reminder.date == null) return false;

      // Compare using Hijri dates to maintain consistency with offset logic
      final reminderHijri = _getOriginalHijriDate(reminder.date!);
      return reminderHijri.hDay == adjustedDateHijri.hDay &&
          reminderHijri.hMonth == adjustedDateHijri.hMonth &&
          reminderHijri.hYear == adjustedDateHijri.hYear;
    }).toList();
  }

// Also need to update the month dates calculation to use consistent logic
  List<DateTime> _getMonthDates(DateTime baseDate) {
    // Use the ORIGINAL Hijri date for month structure (not adjusted)
    final originalHijri = _getOriginalHijriDate(baseDate);
    final firstDayOfHijriMonth = HijriCalendar()
      ..hYear = originalHijri.hYear
      ..hMonth = originalHijri.hMonth
      ..hDay = 1;

    final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
        firstDayOfHijriMonth.hYear,
        firstDayOfHijriMonth.hMonth,
        firstDayOfHijriMonth.hDay);

    List<DateTime> dates = [];
    for (int i = 0; i < originalHijri.lengthOfMonth; i++) {
      dates.add(DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        firstGregorianDate.day + i,
      ));
    }
    return dates;
  }

  // Helper method to get adjusted Hijri date with offset
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    final offset = hijriAdjustmentController.offset;
    final adjustedDate = gregorianDate.add(Duration(days: offset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  // Helper function to get color based on event type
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

  // Helper function to get color based on reminder type
  Color _getReminderColor(String? reminderType) {
    if (reminderType == null) return Colors.purple;

    switch (reminderType.toLowerCase()) {
      case 'prayer':
        return Colors.orange;
      case 'personal':
        return Colors.purple;
      case 'medication':
        return Colors.red;
      case 'work':
        return Colors.blue;
      case 'study':
        return Colors.green;
      default:
        return Colors.purple;
    }
  }

  // Navigate to event details screen
  void _navigateToEventDetails(Datum event) {
    Get.to(() => EventDetailsScreen(
          event: event,
          eventColor: _getEventColor(event.eventType),
        ));
  }

  // // Navigate to reminder details screen - NEW METHOD
  void _navigateToReminderDetails(DatumForRemainders reminder) {
    Get.to(() => EventDetailsScreen(
          reminder: reminder, // Pass the reminder
          eventColor: _getReminderColor(reminder.type),
        ));
  }

  // Get all dates in the current Hijri month
  // List<DateTime> _getMonthDates(DateTime baseDate) {
  //   final hijri = _getAdjustedHijriDate(baseDate);
  //   final firstDayOfHijriMonth = HijriCalendar()
  //     ..hYear = hijri.hYear
  //     ..hMonth = hijri.hMonth
  //     ..hDay = 1;

  //   final firstGregorianDate = firstDayOfHijriMonth.hijriToGregorian(
  //       firstDayOfHijriMonth.hYear,
  //       firstDayOfHijriMonth.hMonth,
  //       firstDayOfHijriMonth.hDay);

  //   List<DateTime> dates = [];
  //   for (int i = 0; i < hijri.lengthOfMonth; i++) {
  //     dates.add(DateTime(
  //       firstGregorianDate.year,
  //       firstGregorianDate.month,
  //       firstGregorianDate.day + i,
  //     ));
  //   }
  //   return dates;
  // }

  // // Get events for a specific date
  // List<Datum> _getEventsForDate(DateTime date) {
  //   return events.where((event) {
  //     if (event.eventDate == null) return false;
  //     return DateUtils.isSameDay(event.eventDate!, date);
  //   }).toList();
  // }

  // // Get reminders for a specific date - NEW METHOD
  // List<DatumForRemainders> _getRemindersForDate(DateTime date) {
  //   return reminders.where((reminder) {
  //     if (reminder.date == null) return false;
  //     return DateUtils.isSameDay(reminder.date!, date);
  //   }).toList();
  // }

  // Get all-day events for the current date
  List<Datum> _getAllDayEvents(DateTime date) {
    return _getEventsForDate(date)
        .where((event) => event.isAllDay == true)
        .toList();
  }

  // Get all-day reminders for the current date - NEW METHOD
  List<DatumForRemainders> _getAllDayReminders(DateTime date) {
    return _getRemindersForDate(date)
        .where((reminder) =>
            reminder.time == null ||
            reminder.time == "00:00" ||
            reminder.time == "")
        .toList();
  }

  // Get timed events for the current date
  List<Datum> _getTimedEvents(DateTime date) {
    return _getEventsForDate(date)
        .where((event) => event.isAllDay != true)
        .toList();
  }

  // Get timed reminders for the current date - NEW METHOD
  List<DatumForRemainders> _getTimedReminders(DateTime date) {
    return _getRemindersForDate(date)
        .where((reminder) =>
            reminder.time != null &&
            reminder.time != "00:00" &&
            reminder.time != "")
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final hijri = _getAdjustedHijriDate(selectedDate);
    final gregorian = selectedDate;

    return Scaffold(
     floatingActionButton: FloatingActionButton(
         backgroundColor: TColors.primary,
         onPressed: (){
Get.to(CreateEventScreen());
     },child: SvgPicture.asset(
       'assets/icons/Plus.svg',
       height: 48,
       width: 48,
       color: Colors.white,
     ),),
      appBar: CustomAppBar(

        title: displayService.isIslamicPrimary
            ? hijri.getLongMonthName() // Islamic month name
            : DateFormat('MMMM').format(gregorian), // Gregorian month name
        showLeading: true,

        showSearch: true,
        onLeadingTap: () {
          Get.back();
        },
        showViewTypeIcon: false, // Hide only the view type icon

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

            // All day events and reminders
            _buildAllDaySection(),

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

                    // Get events and reminders for this date to show indicators
                    final dayEvents = _getEventsForDate(date);
                    final dayReminders = _getRemindersForDate(date);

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
                                    : TColors.textHintColor,
                                fontWeight: isSelected
                                    ? FontWeight.w400
                                    : FontWeight.normal,
                              ),
                            ),

                            const SizedBox(height: 8),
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

                            // Event and reminder indicators
                            const SizedBox(height: 4),
                            if (dayEvents.isNotEmpty || dayReminders.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Show event indicators
                                  ...dayEvents.take(2).map((event) => Container(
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
                                      )),
                                  // Show reminder indicators
                                  ...dayReminders
                                      .take(2)
                                      .map((reminder) => Container(
                                            width: 5,
                                            height: 5,
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 1),
                                            decoration: BoxDecoration(
                                              color: _getReminderColor(
                                                  reminder.type),
                                              borderRadius:
                                                  BorderRadius.circular(2.5),
                                            ),
                                          )),
                                ],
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

  // UPDATED: Combined all-day section for both events and reminders
  Widget _buildAllDaySection() {
    final allDayEvents = _getAllDayEvents(selectedDate);
    final allDayReminders = _getAllDayReminders(selectedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            "allDay".tr,
            style: TextStyle(color: TColors.black, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: (allDayEvents.isEmpty && allDayReminders.isEmpty)
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: TColors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: TColors.grey.withOpacity(0.3)),
                    ),
                    child: Text(
                      "noAllDayEvents".tr,
                      style: TextStyle(
                        fontFamily: "PublicSans",
                        color: TColors.grey,
                        fontSize: 12,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        // All-day events
                        ...allDayEvents.map((event) => GestureDetector(
                              onTap: () => _navigateToEventDetails(event),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(112, 205, 187, 1),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 9,
                                      width: 9,
                                      decoration: BoxDecoration(
                                        color: TColors.allDayEvent,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        event.title ?? "untitledEvent".tr,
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
                            )),
                        // All-day reminders
                        ...allDayReminders.map((reminder) => GestureDetector(
                              onTap: () => _navigateToReminderDetails(reminder),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Colors.purple, Colors.pink],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 9,
                                      width: 9,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        "${reminder.title ?? "untitledReminder".tr} ${'reminderSuffix'.tr}",
                                        style: const TextStyle(
                                          color: Colors.white,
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
                            )),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // New _buildTimeSlots method

  Widget _buildTimeSlots() {
    final timedEvents = _getTimedEvents(selectedDate);
    final timedReminders = _getTimedReminders(selectedDate);

    // Combine and sort events and reminders by time
    final List<dynamic> allTimedItems = [...timedEvents, ...timedReminders];
    allTimedItems.sort((a, b) {
      final timeA = a is Datum ? a.eventTime : (a as DatumForRemainders).time;
      final timeB = b is Datum ? b.eventTime : (b as DatumForRemainders).time;
      return TimeUtils.compareTimes(timeA, timeB);
    });

    return Column(
      children: List.generate(24, (index) {
        final hour = index % 12 == 0 ? 12 : index % 12;
        final period = index < 12 ? 'am' : 'pm';

        final hourItems = allTimedItems.where((item) {
          final time = item is Datum
              ? item.eventTime
              : (item as DatumForRemainders).time;
          return TimeUtils.isTimeInHourSlot(
              time, index); // <-- Changed this line
        }).toList();

        return Container(
          height:
              44 + (hourItems.length > 1 ? (hourItems.length - 1) * 44.0 : 0.0),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      baseline: 18,
                      baselineType: TextBaseline.alphabetic,
                      child: Text(
                        '$period',
                        style: const TextStyle(
                            color: Color.fromRGBO(33, 43, 54, 1),
                            fontSize: 10,
                            height: 1.5,
                            fontFamily: 'PublicSans',
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: CustomGradientLine(),
                    ),
                    if (hourItems.isNotEmpty)
                      ...hourItems.asMap().entries.map((entry) {
                        final itemIndex = entry.key;
                        final item = entry.value;
                        final title = item is Datum
                            ? item.title
                            : (item as DatumForRemainders).title;
                        final location =
                            item is Datum ? item.location?.name : null;
                        final color = item is Datum
                            ? _getEventColor(item.eventType)
                            : _getReminderColor(
                                (item as DatumForRemainders).type);
                        final isReminder = item is DatumForRemainders;

                        return Positioned(
                          top: 2 + (itemIndex * 44.0),
                          left: 3,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              if (isReminder) {
                                _navigateToReminderDetails(
                                    item as DatumForRemainders);
                              } else {
                                _navigateToEventDetails(item as Datum);
                              }
                            },
                            child: Container(
                                height: 41,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(left: 13.0),
                                      child: Container(
                                        width: 1,
                                        height: 28,
                                        color: color,
                                        margin: const EdgeInsets.only(right: 6),
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  title ?? "untitled".tr,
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
                                          const SizedBox(height: 6),
                                          if (location != null &&
                                              location.isNotEmpty)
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
                                                    location,
                                                    style: const TextStyle(
                                                      color: TColors.darkGrey,
                                                      fontSize: 9,
                                                      fontFamily: 'PublicSans',
                                                      fontWeight:
                                                          FontWeight.w400,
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
