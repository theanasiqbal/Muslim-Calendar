import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/views/features/Calender/compactCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/islamic_events_package_controller.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';

import '../../../controllers/features/event_controller/eventController.dart';
import '../../../utils/constants/colors.dart';
import 'calender_settings_screen.dart';

class CompactMainCalendar extends StatefulWidget {
  const CompactMainCalendar({super.key});

  @override
  State<CompactMainCalendar> createState() => _ComapactMainCalendarState();
}

class _ComapactMainCalendarState extends State<CompactMainCalendar>
    with TickerProviderStateMixin {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final CalendarDisplayService displayService =
      Get.put(CalendarDisplayService());
  late final HijriAdjustmentController hijriAdjustmentController;
  late final IslamicEventsController islamicEventsController;
  final ScrollController _scrollController = ScrollController();
  late final EventController eventController;
  final GlobalKey _monthKey = GlobalKey();
  double _monthHeight = 300.0;

  // Animation controllers for flower opening effect
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Track if initial positioning is done
  bool _isInitialPositionSet = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers - More smooth, quick and easy
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    //Initialize controllers
    eventController = Get.put(EventController());

    // ✅ Only FIND already initialized controllers
    islamicEventsController = Get.find<IslamicEventsController>();
    try {
      hijriAdjustmentController = Get.find<HijriAdjustmentController>();
    } catch (e) {
      hijriAdjustmentController = Get.put(HijriAdjustmentController());
    }
    // Load real events from API
    eventController.getEvents();
    eventController.getReminders();
    // Set initial position and start flower opening animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateMonthHeight();
      _setInitialScrollPositionSilently();
      _startFlowerOpeningAnimation();
    });
  }

  // This method sets the initial scroll position silently (without any visual jump)
  void _setInitialScrollPositionSilently() {
    if (_isInitialPositionSet) return;

    // Get the current Islamic date using the adjusted date.
    final adjustedCurrentHijri = _getAdjustedHijriDate(DateTime.now());

    // Find the index of the month that matches the current Hijri month and year.
    final targetMonthIndex = controller.monthList.indexWhere((date) {
      final hijri = _getAdjustedHijriDate(date);
      return hijri.hMonth == adjustedCurrentHijri.hMonth &&
          hijri.hYear == adjustedCurrentHijri.hYear;
    });

    if (targetMonthIndex != -1 && _scrollController.hasClients) {
      // Calculate the position to scroll to.
      final position = targetMonthIndex * _monthHeight;

      // Set the scroll position instantly without any animation or visual effect
      _scrollController.jumpTo(position);
      _isInitialPositionSet = true;
    }
  }

  // Start the flower opening animation - More smooth and quick
  void _startFlowerOpeningAnimation() {
    // Start both animations almost simultaneously for smoother effect
    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 50), () {
      _fadeController.forward();
    });
  }

  @override
  void dispose() {
    // Clear the target values when leaving the screen
    controller.clearTargetHijriDate();
    _scrollController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  // Helper method to get adjusted Hijri date with offset - MADE REACTIVE
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    // This now reactively gets the current offset from the controller
    final offset = hijriAdjustmentController.offset; // This is reactive!
    final adjustedDate = gregorianDate.add(Duration(days: offset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  // Helper method to get the original Hijri date for month boundary checks
  HijriCalendar _getOriginalHijriDate(DateTime gregorianDate) {
    return HijriCalendar.fromDate(gregorianDate);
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

  void _navigateToCompactCalendar(DateTime selectedDate) {
    // Check if the selected date has reminders
    final dayReminders = eventController.reminders
        .where((reminder) => DateUtils.isSameDay(reminder.date, selectedDate))
        .toList();

    Get.to(
      () => CompactCalendar(
        selectedDate: selectedDate,
        events: eventController.events, // Pass the real events list
        reminders: eventController.reminders, // Pass all reminders
        hasReminders: dayReminders
            .isNotEmpty, // Add this flag to indicate if this date has reminders
      ),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _scrollToTargetMonth() {
    int targetMonthIndex;

    // Get target values from controller
    final targetHijriYear = controller.targetHijriYear.value;
    final targetHijriMonth = controller.targetHijriMonth.value;

    // If we have a target month/year from the controller, scroll to that
    if (targetHijriMonth != null && targetHijriYear != null) {
      targetMonthIndex = controller.monthList.indexWhere((date) {
        final hijri = _getAdjustedHijriDate(date); // Use adjusted date
        return hijri.hMonth == targetHijriMonth &&
            hijri.hYear == targetHijriYear;
      });
    } else {
      // OTHERWISE SCROLL TO CURRENT ISLAMIC MONTH (FIXED)
      final currentHijriDate = HijriCalendar.now();
      final adjustedCurrentHijri = _getAdjustedHijriDate(DateTime.now());

      targetMonthIndex = controller.monthList.indexWhere((date) {
        final hijri = _getAdjustedHijriDate(date);
        return hijri.hMonth == adjustedCurrentHijri.hMonth &&
            hijri.hYear == adjustedCurrentHijri.hYear;
      });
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
        return TColors.grey;
    }
  }

// Helper function to create gradient color for reminders
  LinearGradient _getReminderGradient() {
    return const LinearGradient(
      colors: [
        Colors.purple,
        Colors.pink,
        Colors.orange,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // Helper function to calculate the maximum height needed for a week
  double _calculateWeekHeight(List<List<Datum>> weekEvents) {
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

  // In your _buildCalendarWeeks method, wrap the events access with Obx()

  List<List<Widget>> _buildCalendarWeeks(
    DateTime firstGregorianDate,
    int daysInHijriMonth,
    int firstWeekday,
    HijriCalendar originalHijri,
    HijriCalendar displayHijri,
  ) {
    List<List<Widget>> weeks = [];
    List<Widget> currentWeek = [];

    // Add empty cells before first day of month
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

      // Hijri conversions
      final originalCurrentHijri = _getOriginalHijriDate(currentDate);
      final adjustedCurrentHijri = _getAdjustedHijriDate(currentDate);
      final isToday = DateUtils.isSameDay(currentDate, DateTime.now());

      // Skip if outside current month
      if (originalCurrentHijri.hMonth != originalHijri.hMonth ||
          originalCurrentHijri.hYear != originalHijri.hYear) {
        currentWeek.add(const SizedBox());
      } else {
        // 🔥 WRAP THIS ENTIRE CELL IN Obx() FOR REACTIVITY
        currentWeek.add(
          Obx(() {
            // ✅ Now this will reactively rebuild when events change
            final dayEvents = eventController.events
                .where((datum) =>
                    DateUtils.isSameDay(datum.eventDate, currentDate))
                .toList();

            // ✅ Reminder events
            final dayReminders = eventController.reminders
                .where((reminder) =>
                    DateUtils.isSameDay(reminder.date, currentDate))
                .toList();

            // ✅ Islamic (Hijri) events
            final islamicEvent = islamicEventsController.getEvent(
              adjustedCurrentHijri.hDay,
              adjustedCurrentHijri.hMonth,
            );

            return GestureDetector(
              onTap: () {
                final dayReminders = eventController.reminders
                    .where((reminder) =>
                        DateUtils.isSameDay(reminder.date, currentDate))
                    .toList();

                if (dayEvents.isNotEmpty || dayReminders.isNotEmpty) {
                  _navigateToCompactCalendar(currentDate);
                } else if (islamicEvent != null) {
                  Get.to(() => EventDetailsScreen(
                        hijriEvent: islamicEvent,
                        eventColor: Colors.green,
                      ));
                }
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 📅 Date display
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
                            padding:
                                const EdgeInsets.symmetric(horizontal: 3.0),
                            child: Obx(() => Text(
                                  displayService.isIslamicPrimary
                                      ? '${adjustedCurrentHijri.hDay}'
                                      : '${currentDate.day}',
                                  style: TextStyle(
                                    color: isToday ? TColors.white : null,
                                    fontSize: 14,
                                    fontFamily: 'PublicSans',
                                    fontWeight: islamicEvent != null
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                )),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Obx(() => Text(
                              displayService.isIslamicPrimary
                                  ? '${currentDate.day}'
                                  : '${adjustedCurrentHijri.hDay}',
                              style: const TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 2),

                    // 🔥 Event indicators (App + Islamic) - Now reactive!
                    if (dayEvents.isNotEmpty ||
                        islamicEvent != null ||
                        dayReminders.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // App events
                          ...dayEvents.map(
                            (event) => Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      _getEventColor(event.eventType ?? "N/A"),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                height: 5,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                  vertical: 4,
                                ),
                              ),
                            ),
                          ),
                          // Islamic events (green dot)
                          if (islamicEvent != null)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),

                    // 🔥 Optional: show Islamic event name
                    if (islamicEvent != null)
                      Text(
                        islamicEvent.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8,
                          fontFamily: 'PublicSans',
                          color: Colors.green,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    // Reminder events (gradient dot)
                    if (dayReminders.isNotEmpty)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: _getReminderGradient(),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        );
      }

      // Complete the week
      if (currentWeek.length == 7) {
        weeks.add([...currentWeek]);
        currentWeek.clear();
      }
    }

    // Add last incomplete week
    if (currentWeek.isNotEmpty) {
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
      // WRAP THE ENTIRE BODY IN ANIMATED BUILDER FOR FLOWER OPENING EFFECT
      body: AnimatedBuilder(
        animation: Listenable.merge([_fadeAnimation, _scaleAnimation]),
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Obx(() {
                // This line forces the widget to rebuild when hijriAdjustmentController.offset changes
                final currentOffset = hijriAdjustmentController.offset;

                // Get target values from controller
                final targetHijriYear = controller.targetHijriYear.value;
                final targetHijriMonth = controller.targetHijriMonth.value;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(bottom: 40),
                            itemCount: controller.monthList.length,
                            // Replace your ListView.builder itemBuilder method with this corrected version:

                            itemBuilder: (context, monthIndex) {
                              final gregorianMonth =
                                  controller.monthList[monthIndex];

                              // Use ADJUSTED hijri date for BOTH display and boundary calculations
                              final adjustedHijri =
                                  _getAdjustedHijriDate(gregorianMonth);

                              // Get the first day of the ADJUSTED Hijri month
                              final firstDayOfHijriMonth = HijriCalendar()
                                ..hYear = adjustedHijri.hYear
                                ..hMonth = adjustedHijri.hMonth
                                ..hDay = 1;

                              // Convert back to Gregorian but subtract the offset to get the correct Gregorian date
                              final tempFirstGregorianDate =
                                  firstDayOfHijriMonth.hijriToGregorian(
                                      firstDayOfHijriMonth.hYear,
                                      firstDayOfHijriMonth.hMonth,
                                      firstDayOfHijriMonth.hDay);

                              // Subtract the offset to get the actual Gregorian date that corresponds to this Hijri date
                              final firstGregorianDate =
                                  tempFirstGregorianDate.subtract(Duration(
                                      days: hijriAdjustmentController.offset));

                              // Get the last day of the ADJUSTED Hijri month
                              final lastDayOfHijriMonth = HijriCalendar()
                                ..hYear = adjustedHijri.hYear
                                ..hMonth = adjustedHijri.hMonth
                                ..hDay = adjustedHijri.lengthOfMonth;

                              final tempLastGregorianDate =
                                  lastDayOfHijriMonth.hijriToGregorian(
                                      lastDayOfHijriMonth.hYear,
                                      lastDayOfHijriMonth.hMonth,
                                      lastDayOfHijriMonth.hDay);

                              // Subtract the offset to get the actual Gregorian date
                              final lastGregorianDate =
                                  tempLastGregorianDate.subtract(Duration(
                                      days: hijriAdjustmentController.offset));

                              // Calculate the days to show
                              final daysInHijriMonth = lastGregorianDate
                                      .difference(firstGregorianDate)
                                      .inDays +
                                  1;
                              final firstWeekday =
                                  firstGregorianDate.weekday % 7; // Sunday=0

                              // Build calendar weeks using ADJUSTED boundaries for consistency
                              final calendarWeeks = _buildCalendarWeeks(
                                firstGregorianDate,
                                daysInHijriMonth,
                                firstWeekday,
                                adjustedHijri, // Use adjusted for BOTH boundary checks AND display
                                adjustedHijri, // Use adjusted for display
                              );

                              return Padding(
                                key: monthIndex == 0 ? _monthKey : null,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Column(
                                  children: [
                                    // Header - Updated with new switching logic
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Row(
                                        children: [
                                          Obx(() => InkWell(
                                                onTap: () {
                                                  displayService
                                                      .setIslamicPrimary();
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: displayService
                                                            .isIslamicPrimary
                                                        ? TColors.grey
                                                            .withOpacity(0.6)
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: displayService
                                                            .isIslamicPrimary
                                                        ? 16
                                                        : 0,
                                                    vertical: displayService
                                                            .isIslamicPrimary
                                                        ? 8
                                                        : 0,
                                                  ),
                                                  child: Text(
                                                    adjustedHijri
                                                        .getLongMonthName(), // Use adjustedHijri
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: TColors.primary,
                                                    ),
                                                  ),
                                                ),
                                              )),
                                          const SizedBox(width: 5),
                                          Text(
                                            '${adjustedHijri.hYear} AH', // Use adjustedHijri
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontFamily: 'PublicSans',
                                              color: TColors.darkGrey,
                                            ),
                                          ),
                                          const Spacer(),
                                          Obx(() => InkWell(
                                                onTap: () {
                                                  displayService
                                                      .setGregorianPrimary();
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: displayService
                                                            .isGregorianPrimary
                                                        ? TColors.grey
                                                            .withOpacity(0.6)
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                  ),
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: displayService
                                                            .isGregorianPrimary
                                                        ? 16
                                                        : 0,
                                                    vertical: displayService
                                                            .isGregorianPrimary
                                                        ? 8
                                                        : 0,
                                                  ),
                                                  child: Text(
                                                    DateFormat('MMM yyyy')
                                                        .format(gregorianMonth),
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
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
                                        List<List<Datum>> weekEvents = [];
                                        for (int i = 0; i < 7; i++) {
                                          int dayIndex =
                                              calendarWeeks.indexOf(week) * 7 +
                                                  i -
                                                  firstWeekday;
                                          if (dayIndex >= 0 &&
                                              dayIndex < daysInHijriMonth) {
                                            final currentDate = DateTime(
                                              firstGregorianDate.year,
                                              firstGregorianDate.month,
                                              firstGregorianDate.day + dayIndex,
                                            );
                                            final dayEvents = eventController
                                                .events
                                                .where((datum) =>
                                                    DateUtils.isSameDay(
                                                        datum.eventDate,
                                                        currentDate))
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
                            }),
                      ),
                    ],
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
