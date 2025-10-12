import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/views/features/Calender/compactCalendar.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';

import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../controllers/commonControllers/islamic_events_package_controller.dart';
import '../../../controllers/features/calenderController.dart';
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
  late final EventController eventController;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _firstMonthKey = GlobalKey();
  double _monthExtent = 300.0;

  late AnimationController _loadingController;
  late AnimationController _contentController;
  late AnimationController _shimmerController;

  late Animation<double> _loadingOpacity;
  late Animation<double> _contentOpacity;
  late Animation<double> _contentScale;
  late Animation<double> _shimmerAnimation;

  bool _isLoading = true;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initControllers();
    _initAnimations();
    _kickstart();
  }

  void _initControllers() {
    eventController = Get.find<EventController>();
    islamicEventsController = Get.find<IslamicEventsController>();
    hijriAdjustmentController = Get.find<HijriAdjustmentController>();

    ever<int>(hijriAdjustmentController.offsetObs, (_) {
      _scrollToToday(animated: false);
      setState(() {});
    });
  }

  void _initAnimations() {
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _loadingOpacity = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeInOut),
    );
    _contentOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentScale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutBack),
    );
    _shimmerAnimation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  void _kickstart() {
    _loadingController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 32));
      _measureMonthExtent();
      await Future.delayed(const Duration(milliseconds: 32));
      _scrollToToday(animated: false);
      await Future.delayed(const Duration(milliseconds: 120));
      _revealContent();
    });
  }

  void _revealContent() {
    if (mounted) {
      setState(() => _isLoading = false);
      _contentController.forward();
      _loadingController.reverse();
      _shimmerController.stop();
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

  HijriCalendar _adjustedHijri(DateTime gregorian) {
    final off = hijriAdjustmentController.offset;
    return HijriCalendar.fromDate(gregorian.add(Duration(days: off)));
  }

  HijriCalendar _originalHijri(DateTime gregorian) {
    return HijriCalendar.fromDate(gregorian);
  }

  int _gregorianMonthLength(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _gregorianSpanLabel(DateTime firstGregorianDate, int totalDays) {
    final lastGregorianDate =
        firstGregorianDate.add(Duration(days: totalDays - 1));
    final startMon = DateFormat('MMM').format(firstGregorianDate);
    final endMon = DateFormat('MMM').format(lastGregorianDate);
    final yearText = firstGregorianDate.year == lastGregorianDate.year
        ? '${firstGregorianDate.year}'
        : '${firstGregorianDate.year}/${lastGregorianDate.year}';
    return startMon == endMon
        ? '$startMon $yearText'
        : '$startMon–$endMon $yearText';
  }

  String _hijriSpanLabel(DateTime firstGregorianDate, int totalDays) {
    final int off = hijriAdjustmentController.offset;
    final DateTime startG = firstGregorianDate;
    final DateTime endG = firstGregorianDate.add(Duration(days: totalDays - 1));

    final HijriCalendar startH =
        HijriCalendar.fromDate(startG.add(Duration(days: off)));
    final HijriCalendar endH =
        HijriCalendar.fromDate(endG.add(Duration(days: off)));

    final String startName = startH.getLongMonthName();
    final String endName = endH.getLongMonthName();

    if (startH.hYear == endH.hYear && startH.hMonth == endH.hMonth) {
      return '$startName ${startH.hYear} AH';
    }

    if (startH.hYear == endH.hYear) {
      return '$startName–$endName ${startH.hYear} AH';
    }

    return '$startName ${startH.hYear} AH – $endName ${endH.hYear} AH';
  }

  void _measureMonthExtent() {
    final box = _firstMonthKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _monthExtent = box.size.height;
    }
  }

  void _scrollToToday({required bool animated}) {
    if (!_scrollController.hasClients) return;
    final today = DateTime.now();
    final index = displayService.isIslamicPrimary
        ? _indexForTodayIslamic(today)
        : _indexForTodayGregorian(today);

    if (index == null) return;

    final offset = (index * _monthExtent).clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );

    if (animated) {
      _scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.jumpTo(offset);
    }
  }

  int? _indexForTodayIslamic(DateTime today) {
    final int off = hijriAdjustmentController.offset;
    for (int i = 0; i < controller.monthList.length; i++) {
      final anchor = controller.monthList[i];

      final adjusted = _adjustedHijri(anchor);
      final aYear = adjusted.hYear;
      final aMonth = adjusted.hMonth;

      final firstAdjHijri = HijriCalendar()
        ..hYear = aYear
        ..hMonth = aMonth
        ..hDay = 1;
      final firstAdjGNoOff = firstAdjHijri.hijriToGregorian(aYear, aMonth, 1);
      final firstG = firstAdjGNoOff.subtract(Duration(days: off));

      final nextAMonth = aMonth == 12 ? 1 : aMonth + 1;
      final nextAYear = aMonth == 12 ? aYear + 1 : aYear;
      final nextAdjGNoOff =
          HijriCalendar().hijriToGregorian(nextAYear, nextAMonth, 1);
      final nextG = nextAdjGNoOff.subtract(Duration(days: off));

      final inRange = !today.isBefore(firstG) && today.isBefore(nextG);
      if (inRange) return i;
    }
    return null;
  }

  int? _indexForTodayGregorian(DateTime today) {
    final y = today.year, m = today.month;
    return controller.monthList.indexWhere((d) => d.year == y && d.month == m);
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

  List<List<Widget>> _buildCalendarWeeksIslamic(
    DateTime firstGregorianDate,
    int daysInHijriMonth,
    int firstWeekday,
    HijriCalendar originalHijriForHeader,
  ) {
    final List<List<Widget>> weeks = [];
    List<Widget> currentWeek = [];

    for (int d = 0; d < daysInHijriMonth; d++) {
      final DateTime currentGreg = DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        firstGregorianDate.day + d,
      );

      final HijriCalendar adjusted = _adjustedHijri(currentGreg);
      final bool inMonth = adjusted.hMonth == originalHijriForHeader.hMonth &&
          adjusted.hYear == originalHijriForHeader.hYear;

      if (inMonth) {
        final bool isToday = DateUtils.isSameDay(currentGreg, DateTime.now());
        final bool isSelected = DateUtils.isSameDay(currentGreg, _selectedDate);
        currentWeek.add(_buildDayCell(
          currentGreg: currentGreg,
          isToday: isToday,
          isSelected: isSelected,
          primaryLabel: '${adjusted.hDay}',
          secondaryLabel: '${currentGreg.day}',
          useHijriForEvents: true,
          adjustedHijri: adjusted,
        ));
      } else {
        currentWeek.add(const SizedBox());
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
    final List<List<Widget>> weeks = [];
    List<Widget> currentWeek = [];

    for (int day = 1; day <= daysInGregorianMonth; day++) {
      final DateTime currentGreg = DateTime(
        firstGregorianDate.year,
        firstGregorianDate.month,
        day,
      );
      final bool isToday = DateUtils.isSameDay(currentGreg, DateTime.now());
      final bool isSelected = DateUtils.isSameDay(currentGreg, _selectedDate);
      final hijri = _adjustedHijri(currentGreg);

      currentWeek.add(_buildDayCell(
        currentGreg: currentGreg,
        isToday: isToday,
        isSelected: isSelected,
        primaryLabel: '$day',
        secondaryLabel: '${hijri.hDay}',
        useHijriForEvents: false,
        adjustedHijri: hijri,
      ));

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

  Widget _buildDayCell({
    required DateTime currentGreg,
    required bool isToday,
    required bool isSelected,
    required String primaryLabel,
    required String secondaryLabel,
    required bool useHijriForEvents,
    required HijriCalendar adjustedHijri,
  }) {
    return Obx(() {
      final dayEvents = useHijriForEvents
          ? eventController.events.where((e) {
              final eventAdj = _adjustedHijri(e.eventDate!);
              return eventAdj.hDay == adjustedHijri.hDay &&
                  eventAdj.hMonth == adjustedHijri.hMonth &&
                  eventAdj.hYear == adjustedHijri.hYear;
            }).toList()
          : eventController.events
              .where((e) => DateUtils.isSameDay(e.eventDate, currentGreg))
              .toList();

      final dayReminders = eventController.reminders.where((r) {
        return DateUtils.isSameDay(r.date, currentGreg);
      }).toList();

      final islamicEvent = islamicEventsController.getEvent(
        adjustedHijri.hDay,
        adjustedHijri.hMonth,
      );

      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedDate = currentGreg;
          });
          if (dayEvents.isNotEmpty || dayReminders.isNotEmpty) {
            _navigateToCompactCalendar(currentGreg);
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
                      color: isToday
                          ? TColors.primary
                          : (isSelected
                              ? TColors.primary.withValues(alpha: 0.10)
                              : null),
                      borderRadius: BorderRadius.circular(50),
                      border: isSelected && !isToday
                          ? Border.all(color: TColors.primary, width: 1.0)
                          : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: Text(
                      primaryLabel,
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
                  const SizedBox(width: 2),
                  Text(
                    secondaryLabel,
                    style: const TextStyle(
                      fontFamily: 'PublicSans',
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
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
                            color: _getEventColor(event.eventType ?? "N/A"),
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
    });
  }

  Widget _buildLoadingSkeleton() {
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: const Alignment(-1.0, 0.0),
              end: const Alignment(1.0, 0.0),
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
            Container(height: 60, child: _buildLoadingSkeleton()),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: 3,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Column(
                      children: [
                        Container(
                          height: 30,
                          margin: const EdgeInsets.only(bottom: 16),
                          child: _buildLoadingSkeleton(),
                        ),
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
                                final hijriForDisplay =
                                    _adjustedHijri(gregorianMonth);
                                late DateTime firstGregorianDate;
                                late int daysInMonthForStructure;
                                late int firstWeekday;
                                late HijriCalendar originalMonthKeyForHeader;

                                if (displayService.isIslamicPrimary) {
                                  final int off =
                                      hijriAdjustmentController.offset;

                                  final adjustedForStructure =
                                      _adjustedHijri(gregorianMonth);
                                  final int aYear = adjustedForStructure.hYear;
                                  final int aMonth =
                                      adjustedForStructure.hMonth;

                                  final adjFirstHijri = HijriCalendar()
                                    ..hYear = aYear
                                    ..hMonth = aMonth
                                    ..hDay = 1;

                                  final DateTime adjFirstGregorianNoOffset =
                                      adjFirstHijri.hijriToGregorian(
                                          aYear, aMonth, 1);
                                  firstGregorianDate = adjFirstGregorianNoOffset
                                      .subtract(Duration(days: off));

                                  final int nextAMonth =
                                      aMonth == 12 ? 1 : aMonth + 1;
                                  final int nextAYear =
                                      aMonth == 12 ? aYear + 1 : aYear;

                                  final DateTime nextAdjFirstGregorianNoOffset =
                                      HijriCalendar().hijriToGregorian(
                                          nextAYear, nextAMonth, 1);
                                  final DateTime nextFirstGregorian =
                                      nextAdjFirstGregorianNoOffset
                                          .subtract(Duration(days: off));

                                  daysInMonthForStructure = nextFirstGregorian
                                      .difference(firstGregorianDate)
                                      .inDays;

                                  firstWeekday = 0;

                                  _buildCalendarWeeksIslamic(
                                    firstGregorianDate,
                                    daysInMonthForStructure,
                                    firstWeekday,
                                    _adjustedHijri(firstGregorianDate),
                                  );

                                  originalMonthKeyForHeader =
                                      _adjustedHijri(firstGregorianDate);
                                } else {
                                  firstGregorianDate = DateTime(
                                      gregorianMonth.year,
                                      gregorianMonth.month,
                                      1);
                                  daysInMonthForStructure =
                                      _gregorianMonthLength(
                                    gregorianMonth.year,
                                    gregorianMonth.month,
                                  );
                                  firstWeekday = 0;

                                  _buildCalendarWeeksGregorian(
                                    firstGregorianDate,
                                    daysInMonthForStructure,
                                    firstWeekday,
                                  );

                                  originalMonthKeyForHeader =
                                      _adjustedHijri(firstGregorianDate);
                                }

                                return Padding(
                                  key: monthIndex == 0 ? _firstMonthKey : null,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Obx(
                                                () => InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      _selectedDate =
                                                          DateTime.now();
                                                    });
                                                    displayService
                                                        .setIslamicPrimary();
                                                    WidgetsBinding.instance
                                                        .addPostFrameCallback(
                                                            (_) {
                                                      _scrollToToday(
                                                          animated: true);
                                                    });
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: displayService
                                                              .isIslamicPrimary
                                                          ? TColors.grey
                                                              .withValues(
                                                                  alpha: 0.6)
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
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
                                                      displayService
                                                              .isIslamicPrimary
                                                          ? originalMonthKeyForHeader
                                                              .getLongMonthName()
                                                          : _hijriSpanLabel(
                                                              firstGregorianDate,
                                                              daysInMonthForStructure),
                                                      maxLines: 1,
                                                      softWrap: false,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: displayService
                                                                .isIslamicPrimary
                                                            ? 18
                                                            : 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: TColors.primary,
                                                      ),
                                                      textAlign: TextAlign.left,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              flex: 0,
                                              child: Text(
                                                displayService.isIslamicPrimary
                                                    ? '${originalMonthKeyForHeader.hYear} AH'
                                                    : '${hijriForDisplay.hYear} AH',
                                                maxLines: 1,
                                                softWrap: false,
                                                overflow: TextOverflow.fade,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontFamily: 'PublicSans',
                                                  color: TColors.darkGrey,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Obx(
                                                () => InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      _selectedDate =
                                                          DateTime.now();
                                                    });
                                                    displayService
                                                        .setGregorianPrimary();
                                                    WidgetsBinding.instance
                                                        .addPostFrameCallback(
                                                            (_) {
                                                      _scrollToToday(
                                                          animated: true);
                                                    });
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: displayService
                                                              .isGregorianPrimary
                                                          ? TColors.grey
                                                              .withValues(
                                                                  alpha: 0.6)
                                                          : Colors.transparent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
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
                                                      displayService
                                                              .isGregorianPrimary
                                                          ? DateFormat(
                                                                  'MMM yyyy')
                                                              .format(
                                                                  gregorianMonth)
                                                          : _gregorianSpanLabel(
                                                              firstGregorianDate,
                                                              daysInMonthForStructure,
                                                            ),
                                                      maxLines: 1,
                                                      softWrap: false,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: displayService
                                                                .isGregorianPrimary
                                                            ? 16
                                                            : 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: TColors.primary,
                                                      ),
                                                      textAlign:
                                                          TextAlign.right,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          'S',
                                          'M',
                                          'T',
                                          'W',
                                          'T',
                                          'F',
                                          'S'
                                        ]
                                            .map(
                                              (e) => Expanded(
                                                child: Center(
                                                  child: Text(
                                                    e,
                                                    maxLines: 1,
                                                    softWrap: false,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        color: Colors.grey),
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 6),
                                      const CustomGradientLine(),
                                      const SizedBox(height: 10),
                                      GridView.builder(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        shrinkWrap: true,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 7,
                                          mainAxisSpacing: 6,
                                          crossAxisSpacing: 6,
                                          childAspectRatio: 1.2,
                                        ),
                                        itemCount: 42,
                                        itemBuilder: (context, cellIndex) {
                                          final int sundayIndex =
                                              firstGregorianDate.weekday % 7;
                                          final DateTime firstGridCell =
                                              firstGregorianDate.subtract(
                                                  Duration(days: sundayIndex));
                                          final DateTime currentGreg =
                                              firstGridCell.add(
                                                  Duration(days: cellIndex));

                                          if (displayService.isIslamicPrimary) {
                                            final adjusted =
                                                _adjustedHijri(currentGreg);
                                            final bool inMonth = adjusted
                                                        .hMonth ==
                                                    originalMonthKeyForHeader
                                                        .hMonth &&
                                                adjusted.hYear ==
                                                    originalMonthKeyForHeader
                                                        .hYear;

                                            if (!inMonth)
                                              return const SizedBox.shrink();

                                            final bool isToday =
                                                DateUtils.isSameDay(currentGreg,
                                                    DateTime.now());
                                            final bool isSelected =
                                                DateUtils.isSameDay(
                                                    currentGreg, _selectedDate);

                                            return _buildDayCell(
                                              currentGreg: currentGreg,
                                              isToday: isToday,
                                              isSelected: isSelected,
                                              primaryLabel: '${adjusted.hDay}',
                                              secondaryLabel:
                                                  '${currentGreg.day}',
                                              useHijriForEvents: true,
                                              adjustedHijri: adjusted,
                                            );
                                          } else {
                                            final bool inMonth = currentGreg
                                                        .month ==
                                                    firstGregorianDate.month &&
                                                currentGreg.year ==
                                                    firstGregorianDate.year;

                                            if (!inMonth)
                                              return const SizedBox.shrink();

                                            final bool isToday =
                                                DateUtils.isSameDay(currentGreg,
                                                    DateTime.now());
                                            final bool isSelected =
                                                DateUtils.isSameDay(
                                                    currentGreg, _selectedDate);
                                            final hijriAdjusted =
                                                _adjustedHijri(currentGreg);
                                            final hijriOriginal =
                                                _originalHijri(currentGreg);

                                            return _buildDayCell(
                                              currentGreg: currentGreg,
                                              isToday: isToday,
                                              isSelected: isSelected,
                                              primaryLabel:
                                                  '${currentGreg.day}',
                                              secondaryLabel:
                                                  '${hijriOriginal.hDay}',
                                              useHijriForEvents: false,
                                              adjustedHijri: hijriAdjusted,
                                            );
                                          }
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
                ),
              );
            },
          ),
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
