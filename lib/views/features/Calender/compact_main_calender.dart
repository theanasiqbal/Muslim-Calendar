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

  // Enhanced animation controllers
  late AnimationController _loadingController;
  late AnimationController _contentController;
  late AnimationController _shimmerController;

  // Enhanced animations
  late Animation<double> _loadingOpacity;
  late Animation<double> _contentOpacity;
  late Animation<double> _contentScale;
  late Animation<double> _shimmerAnimation;

  // Loading state management
  bool _isLoading = true;
  bool _isInitialPositionSet = false;
  late DateTime firstGregorianDate;
  late int actualDaysInMonth;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeControllers();
    _startInitialization();
  }

  void _initializeAnimations() {
    // Loading overlay animation (fade out when content is ready)
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Content animation (fade in and scale up)
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Shimmer animation for loading skeleton
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    // Animation curves for smooth transitions
    _loadingOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeInOut),
    );

    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );

    _contentScale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutBack),
    );

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  void _initializeControllers() {
    eventController = Get.find<EventController>();
    islamicEventsController = Get.find<IslamicEventsController>();
    hijriAdjustmentController = Get.find<HijriAdjustmentController>();
  }

  void _startInitialization() {
    // Start the loading animation immediately
    _loadingController.forward();

    // Defer heavy operations to next frame to avoid blocking UI
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _performHeavyInitialization();
    });
  }

  Future<void> _performHeavyInitialization() async {
    // Add small delays between operations to keep UI responsive
    await Future.delayed(const Duration(milliseconds: 50));
    _calculateMonthHeight();

    await Future.delayed(const Duration(milliseconds: 50));
    _setInitialScrollPositionSilently();

    await Future.delayed(const Duration(milliseconds: 100));
    _showContent();
  }

  void _showContent() {
    setState(() {
      _isLoading = false;
    });

    // Start content animations
    _contentController.forward();
    _loadingController.reverse();
    _shimmerController.stop();
  }

  void _setInitialScrollPositionSilently() {
    if (_isInitialPositionSet) return;

    final adjustedCurrentHijri = _getAdjustedHijriDate(DateTime.now());
    final targetMonthIndex = controller.monthList.indexWhere((date) {
      final hijri = _getAdjustedHijriDate(date);
      return hijri.hMonth == adjustedCurrentHijri.hMonth &&
          hijri.hYear == adjustedCurrentHijri.hYear;
    });

    if (targetMonthIndex != -1 && _scrollController.hasClients) {
      final position = targetMonthIndex * _monthHeight;
      _scrollController.jumpTo(position);
      _isInitialPositionSet = true;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _loadingController.dispose();
    _contentController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // Updated _getAdjustedHijriDate method with proper initialization
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    final offset = hijriAdjustmentController.offset;

    // Convert to Hijri first
    HijriCalendar hijri = HijriCalendar.fromDate(gregorianDate);

    // If no offset, return as is
    if (offset == 0) {
      return hijri;
    }

    // Apply offset to Hijri day
    int adjustedDay = hijri.hDay + offset;
    int adjustedMonth = hijri.hMonth;
    int adjustedYear = hijri.hYear;

    // Handle month boundaries
    if (adjustedDay < 1) {
      // Move to previous month
      adjustedMonth--;
      if (adjustedMonth < 1) {
        adjustedMonth = 12;
        adjustedYear--;
      }

      // Create a proper HijriCalendar for the previous month to get its length
      HijriCalendar prevMonth = HijriCalendar()
        ..hYear = adjustedYear
        ..hMonth = adjustedMonth
        ..hDay = 1;

      // Convert to Gregorian and back to get a fully initialized HijriCalendar
      DateTime tempDate =
          prevMonth.hijriToGregorian(adjustedYear, adjustedMonth, 1);
      HijriCalendar fullPrevMonth = HijriCalendar.fromDate(tempDate);

      adjustedDay = fullPrevMonth.lengthOfMonth + adjustedDay;
    } else if (adjustedDay > hijri.lengthOfMonth) {
      // Move to next month
      adjustedDay = adjustedDay - hijri.lengthOfMonth;
      adjustedMonth++;
      if (adjustedMonth > 12) {
        adjustedMonth = 1;
        adjustedYear++;
      }
    }

    // Create the adjusted HijriCalendar by converting through Gregorian
    // This ensures all fields are properly initialized
    try {
      DateTime adjustedGregorian = HijriCalendar()
          .hijriToGregorian(adjustedYear, adjustedMonth, adjustedDay);
      return HijriCalendar.fromDate(adjustedGregorian);
    } catch (e) {
      // Fallback to original if adjustment fails
      return hijri;
    }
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
    final dayReminders = eventController.reminders
        .where((reminder) => DateUtils.isSameDay(reminder.date, selectedDate))
        .toList();

    Get.to(
      () => CompactCalendar(
        selectedDate: selectedDate,
        events: eventController.events,
        reminders: eventController.reminders,
        hasReminders: dayReminders.isNotEmpty,
      ),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 300),
    );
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

  LinearGradient _getReminderGradient() {
    return const LinearGradient(
      colors: [Colors.purple, Colors.pink, Colors.orange],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  double _calculateWeekHeight(List<List<Datum>> weekEvents) {
    int maxEventsInWeek = 0;
    for (var dayEvents in weekEvents) {
      if (dayEvents.length > maxEventsInWeek) {
        maxEventsInWeek = dayEvents.length;
      }
    }

    double baseHeight = 25.0;
    double eventHeight = maxEventsInWeek * 8.0;
    double minHeight = 55.0;

    return (baseHeight + eventHeight) > minHeight
        ? (baseHeight + eventHeight)
        : minHeight;
  }

  // Loading skeleton widget
  Widget _buildLoadingSkeleton() {
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0, 0.0),
              end: Alignment(1.0, 0.0),
              colors: [
                Colors.grey[300]!,
                Colors.grey[100]!,
                Colors.grey[300]!,
              ],
              stops: [
                _shimmerAnimation.value - 0.3,
                _shimmerAnimation.value,
                _shimmerAnimation.value + 0.3,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Loading header skeleton
            Container(
              height: 60,
              child: _buildLoadingSkeleton(),
            ),
            const SizedBox(height: 20),

            // Loading calendar skeleton
            Expanded(
              child: ListView.builder(
                itemCount: 3,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Column(
                      children: [
                        // Month header skeleton
                        Container(
                          height: 30,
                          margin: const EdgeInsets.only(bottom: 16),
                          child: _buildLoadingSkeleton(),
                        ),

                        // Calendar grid skeleton
                        ...List.generate(
                          6,
                          (weekIndex) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: List.generate(
                                7,
                                (dayIndex) => Expanded(
                                  child: Container(
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    child: _buildLoadingSkeleton(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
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
  }

// Updated _buildCalendarWeeks method - replace the existing method
  List<List<Widget>> _buildCalendarWeeksIslamic(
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

    // Track the current Hijri month we're building
    final targetMonth = originalHijri.hMonth;
    final targetYear = originalHijri.hYear;

    // Add all days of the month
    for (int dayIndex = 0; dayIndex < daysInHijriMonth; dayIndex++) {
      final currentDate = DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        firstGregorianDate.day + dayIndex,
      );

      // Get the Hijri date for this gregorian date
      final currentHijri = HijriCalendar.fromDate(currentDate);

      // Check if this date is actually in our target month
      if (currentHijri.hMonth != targetMonth ||
          currentHijri.hYear != targetYear) {
        // This date is not in our target month, add empty cell
        currentWeek.add(const SizedBox());
      } else {
        // This date IS in our target month, add the actual day widget
        final adjustedCurrentHijri = _getAdjustedHijriDate(currentDate);
        final isToday = DateUtils.isSameDay(currentDate, DateTime.now());

        currentWeek.add(
          Obx(() {
            // Re-calculate adjusted Hijri inside Obx for reactivity
            final adjustedCurrentHijri = _getAdjustedHijriDate(currentDate);

            final dayEvents = eventController.events.where((datum) {
              final eventHijri = HijriCalendar.fromDate(datum.eventDate!);
              return eventHijri.hDay == currentHijri.hDay &&
                  eventHijri.hMonth == currentHijri.hMonth &&
                  eventHijri.hYear == currentHijri.hYear;
            }).toList();

            final dayReminders = eventController.reminders.where((reminder) {
              final reminderHijri = HijriCalendar.fromDate(reminder.date!);
              return reminderHijri.hDay == currentHijri.hDay &&
                  reminderHijri.hMonth == currentHijri.hMonth &&
                  reminderHijri.hYear == currentHijri.hYear;
            }).toList();

            final islamicEvent = islamicEventsController.getEvent(
              adjustedCurrentHijri.hDay,
              adjustedCurrentHijri.hMonth,
            );

            return GestureDetector(
              onTap: () {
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
                            child: Text(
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
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          displayService.isIslamicPrimary
                              ? '${currentDate.day}'
                              : '${adjustedCurrentHijri.hDay}',
                          style: const TextStyle(
                            fontFamily: 'PublicSans',
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    // Rest of the widget remains the same...
                    const SizedBox(height: 2),
                    if (dayEvents.isNotEmpty ||
                        islamicEvent != null ||
                        dayReminders.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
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

      if (currentWeek.length == 7) {
        weeks.add([...currentWeek]);
        currentWeek.clear();
      }
    }

    if (currentWeek.isNotEmpty) {
      while (currentWeek.length < 7) {
        currentWeek.add(const SizedBox());
      }
      weeks.add(currentWeek);
    }

    return weeks;
  }

  List<List<Widget>> _buildCalendarWeeksGregorian(
    DateTime firstGregorianDate,
    int daysInGregorianMonth,
    int firstWeekday,
  ) {
    List<List<Widget>> weeks = [];
    List<Widget> currentWeek = [];

    // Add empty cells before the first day
    for (int i = 0; i < firstWeekday; i++) {
      currentWeek.add(const SizedBox());
    }

    for (int day = 1; day <= daysInGregorianMonth; day++) {
      final currentDate = DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        day,
      );

      currentWeek.add(
        // ✅ FIX: Wrap each day in Obx for real-time updates
        Obx(() {
          final hijriDate = _getAdjustedHijriDate(currentDate);
          final isToday = DateUtils.isSameDay(currentDate, DateTime.now());

          final dayEvents = eventController.events.where((datum) {
            return DateUtils.isSameDay(datum.eventDate, currentDate);
          }).toList();

          final dayReminders = eventController.reminders.where((reminder) {
            return DateUtils.isSameDay(reminder.date, currentDate);
          }).toList();

          final islamicEvent = islamicEventsController.getEvent(
            hijriDate.hDay,
            hijriDate.hMonth,
          );

          return GestureDetector(
            onTap: () {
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: isToday ? TColors.primary : null,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Text(
                          // ✅ FIX: Show primary/secondary dates based on current mode
                          displayService.isGregorianPrimary
                              ? '${currentDate.day}'
                              : '${hijriDate.hDay}',
                          style: TextStyle(
                            color: isToday ? Colors.white : null,
                            fontSize: 14,
                            fontWeight: islamicEvent != null
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        // ✅ FIX: Show secondary date based on current mode
                        displayService.isGregorianPrimary
                            ? '${hijriDate.hDay}'
                            : '${currentDate.day}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Event indicators remain the same...
                  if (dayEvents.isNotEmpty ||
                      islamicEvent != null ||
                      dayReminders.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...dayEvents.map(
                          (event) => Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: _getEventColor(event.eventType ?? "N/A"),
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                          ),
                        ),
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
                  if (islamicEvent != null)
                    Text(
                      islamicEvent.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.green,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

      if (currentWeek.length == 7) {
        weeks.add([...currentWeek]);
        currentWeek.clear();
      }
    }

    // Fill the last week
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
            : "1447",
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
          Get.to(() => const CalendarSettingsScreen());
        },
      ),
      body: Stack(
        children: [
          // Main content with animations
          AnimatedBuilder(
            animation: Listenable.merge([_contentOpacity, _contentScale]),
            builder: (context, child) {
              return FadeTransition(
                opacity: _contentOpacity,
                child: ScaleTransition(
                  scale: _contentScale,
                  child: Obx(() {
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
                                itemBuilder: (context, monthIndex) {
                                  final gregorianMonth =
                                      controller.monthList[monthIndex];

                                  // Use adjusted Hijri date for display
                                  final hijriForDisplay =
                                      _getAdjustedHijriDate(gregorianMonth);

                                  // Create first day safely using conversion
                                  DateTime firstGregorianDate;
                                  try {
                                    firstGregorianDate = HijriCalendar()
                                        .hijriToGregorian(hijriForDisplay.hYear,
                                            hijriForDisplay.hMonth, 1);
                                  } catch (e) {
                                    // Fallback to the original gregorian month if conversion fails
                                    firstGregorianDate = DateTime(
                                        gregorianMonth.year,
                                        gregorianMonth.month,
                                        1);
                                  }

                                  // Create last day safely
                                  DateTime lastGregorianDate;
                                  try {
                                    // First get the length of month from a properly initialized HijriCalendar
                                    HijriCalendar tempHijri = HijriCalendar
                                        .fromDate(HijriCalendar().hijriToGregorian(
                                            hijriForDisplay.hYear,
                                            hijriForDisplay.hMonth,
                                            15 // Use middle of month as safe reference
                                            ));

                                    lastGregorianDate = HijriCalendar()
                                        .hijriToGregorian(
                                            hijriForDisplay.hYear,
                                            hijriForDisplay.hMonth,
                                            tempHijri.lengthOfMonth);
                                  } catch (e) {
                                    // Fallback calculation
                                    lastGregorianDate = DateTime(
                                        firstGregorianDate.year,
                                        firstGregorianDate.month + 1,
                                        0 // Last day of month
                                        );
                                  }

                                  HijriCalendar tempHijri = HijriCalendar
                                      .fromDate(HijriCalendar().hijriToGregorian(
                                          hijriForDisplay.hYear,
                                          hijriForDisplay.hMonth,
                                          15 // Use middle of month as safe reference
                                          ));

                                  try {
                                    firstGregorianDate = HijriCalendar()
                                        .hijriToGregorian(hijriForDisplay.hYear,
                                            hijriForDisplay.hMonth, 1);

                                    // Get the actual number of days in this Hijri month
                                    actualDaysInMonth =
                                        hijriForDisplay.lengthOfMonth;
                                  } catch (e) {
                                    // Fallback to the original gregorian month if conversion fails
                                    firstGregorianDate = DateTime(
                                        gregorianMonth.year,
                                        gregorianMonth.month,
                                        1);
                                    actualDaysInMonth =
                                        29; // Default Hijri month length
                                  }

                                  final daysInHijriMonth = actualDaysInMonth;
                                  final firstWeekday =
                                      firstGregorianDate.weekday % 7;

                                  // Use adjusted dates for consistent month boundary handling
                                  final calendarWeeks =
                                      _buildCalendarWeeksIslamic(
                                    firstGregorianDate,
                                    daysInHijriMonth,
                                    firstWeekday,
                                    hijriForDisplay,
                                    hijriForDisplay,
                                  );

                                  return Padding(
                                    key: monthIndex == 0 ? _monthKey : null,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10),
                                    child: Column(
                                      children: [
                                        // Header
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
                                                                .withOpacity(
                                                                    0.6)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                      ),
                                                      padding:
                                                          EdgeInsets.symmetric(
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
                                                        hijriForDisplay
                                                            .getLongMonthName(),
                                                        style: const TextStyle(
                                                          fontSize: 18,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              TColors.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  )),
                                              const SizedBox(width: 5),
                                              Text(
                                                '${hijriForDisplay.hYear} AH',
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
                                                                .withOpacity(
                                                                    0.6)
                                                            : Colors
                                                                .transparent,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                      ),
                                                      padding:
                                                          EdgeInsets.symmetric(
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
                                                        // ✅ FIX: Only show current month name when Gregorian is primary
                                                        displayService
                                                                .isGregorianPrimary
                                                            ? DateFormat(
                                                                    'MMM yyyy')
                                                                .format(
                                                                    gregorianMonth)
                                                            : "${DateFormat('MMM').format(gregorianMonth)}-"
                                                                "${DateFormat('MMM').format(DateTime(gregorianMonth.year, gregorianMonth.month + 1))} "
                                                                "${gregorianMonth.year}",
                                                        style: TextStyle(
                                                          fontSize: displayService
                                                                  .isGregorianPrimary
                                                              ? 16
                                                              : 13,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              TColors.primary,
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
                                            List<List<Datum>> weekEvents = [];
                                            for (int i = 0; i < 7; i++) {
                                              int dayIndex =
                                                  calendarWeeks.indexOf(week) *
                                                          7 +
                                                      i -
                                                      firstWeekday;
                                              if (dayIndex >= 0 &&
                                                  dayIndex < daysInHijriMonth) {
                                                final currentDate = DateTime(
                                                  firstGregorianDate.year,
                                                  firstGregorianDate.month,
                                                  firstGregorianDate.day +
                                                      dayIndex,
                                                );
                                                final dayEvents =
                                                    eventController.events
                                                        .where((datum) {
                                                  final originalHijriDate =
                                                      _getOriginalHijriDate(
                                                          datum.eventDate!);
                                                  final currentHijriDate =
                                                      _getAdjustedHijriDate(
                                                          currentDate);

                                                  return originalHijriDate
                                                              .hDay ==
                                                          currentHijriDate
                                                              .hDay &&
                                                      originalHijriDate
                                                              .hMonth ==
                                                          currentHijriDate
                                                              .hMonth &&
                                                      originalHijriDate.hYear ==
                                                          currentHijriDate
                                                              .hYear;
                                                }).toList();
                                                weekEvents.add(dayEvents);
                                              } else {
                                                weekEvents.add([]);
                                              }
                                            }

                                            double weekHeight =
                                                _calculateWeekHeight(
                                                    weekEvents);

                                            return Container(
                                              height: weekHeight,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 4),
                                              child: Row(
                                                children: week
                                                    .map((dayWidget) =>
                                                        Expanded(
                                                            child: dayWidget))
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

          // Loading overlay
          if (_isLoading)
            FadeTransition(
              opacity: _loadingOpacity,
              child: _buildLoadingOverlay(),
            ),
        ],
      ),
    );
  }
}
