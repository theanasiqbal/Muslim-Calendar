import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import 'package:muslim_calendar/controllers/view_controller/view_type.dart';
import 'package:muslim_calendar/routes/app_routes.dart';
import 'package:muslim_calendar/views/features/Calender/event_details_screen.dart';

import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/event/_showEventBottomSheet.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../controllers/commonControllers/islamic_events_package_controller.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/features/event_controller/eventController.dart';
import '../../../controllers/view_controller/ViewTypeController.dart';
import '../../../utils/constants/colors.dart';
import '../../../viewmodels/main_calendar_screen_viewmodel.dart';
import 'calender_settings_screen.dart';
import 'compactCalendar.dart';

class MainCalendar extends StatefulWidget {
  const MainCalendar({super.key});

  @override
  State<MainCalendar> createState() => MainCalendarState();
}

class MainCalendarState extends State<MainCalendar>
    with TickerProviderStateMixin {
  late final HijriCalendarController controller;
  late final ViewTypeController viewTypeController;
  late final CalendarDisplayService displayService;
  late final HijriAdjustmentController hijriAdjustmentController;
  late final IslamicEventsController islamicEventsController;
  late final EventController eventController;
  late final MainCalendarViewModel vm;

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
  bool _hasScrolledToToday = false;

  Future<void> _scrollToTodayWhenReady({int retries = 10}) async {
    if (_hasScrolledToToday) return;

    for (int i = 0; i < retries; i++) {
      await Future.delayed(Duration(milliseconds: i == 0 ? 100 : 60));

      if (!mounted) return;

      if (_scrollController.hasClients && controller.monthList.isNotEmpty) {
        // Force measure all months
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _measureMonthExtent();
          }
        });

        await Future.delayed(const Duration(milliseconds: 50));

        if (_monthExtent > 0) {
          _scrollToToday(animated: false);
          _hasScrolledToToday = true;
          return;
        }
      }
    }
  }

  ViewType get _currentEventStyle {
    return viewTypeController.selectedView.value;
  }

  double _cellMainExtent(BuildContext context) {
    final double tsf =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.15);

    switch (_currentEventStyle) {
      case ViewType.COMPACT:
      case ViewType.LIST:
        return (40 * tsf) + 2;
      case ViewType.STACKED:
        return (66 * tsf) + 6;
      case ViewType.DETAILED:
        return (90 * tsf) + 6;
    }
  }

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
    viewTypeController = Get.find();
    displayService = Get.find();
    controller = Get.find();
    vm = Get.put(
      MainCalendarViewModel(
        hijriAdjustmentController: hijriAdjustmentController,
        displayService: displayService,
        hijriCalendarController: controller,
      ),
      permanent: true,
    );

    ever<ViewType>(viewTypeController.selectedView, (_) {
      if (mounted) {
        setState(() {});
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _measureMonthExtent();
      });
    });

    ever<int>(hijriAdjustmentController.offsetObs, (_) {
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        _measureMonthExtent();
        await Future.delayed(const Duration(milliseconds: 32));
        if (mounted) {
          _scrollToToday(animated: true);
        }
      });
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
      _measureMonthExtent();
      await _scrollToTodayWhenReady();
      await Future.delayed(const Duration(milliseconds: 120));
      _revealContent();
    });
    refreshEvents();
  }

  void _revealContent() {
    if (mounted) {
      setState(() => _isLoading = false);
      _contentController.forward();
      _loadingController.reverse();
      _shimmerController.stop();
    }
  }

  void refreshEvents() {
    eventController.getEvents();
    eventController.getReminders();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _loadingController.dispose();
    _contentController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _measureMonthExtent() {
    final box = _firstMonthKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _monthExtent = box.size.height;
    }
  }

  void _scrollToToday({required bool animated}) {
    if (!_scrollController.hasClients) return;
    if (controller.monthList.isEmpty) return;

    final today = DateTime.now();
    int monthIndex = -1;

    // Find exact month index
    if (displayService.isIslamicPrimary) {
      final todayHijri = vm.adjustedHijri(today);
      for (int i = 0; i < controller.monthList.length; i++) {
        final monthHijri = vm.adjustedHijri(controller.monthList[i]);
        if (monthHijri.hMonth == todayHijri.hMonth &&
            monthHijri.hYear == todayHijri.hYear) {
          monthIndex = i;
          break;
        }
      }
    } else {
      for (int i = 0; i < controller.monthList.length; i++) {
        final month = controller.monthList[i];
        if (month.year == today.year && month.month == today.month) {
          monthIndex = i;
          break;
        }
      }
    }

    if (monthIndex == -1) return;

    // Ensure we have measured the extent
    if (_monthExtent <= 0) {
      _measureMonthExtent();
    }

    final spacing = Responsive.height(context, 0.02);
    final leftPadding =
        Responsive.width(context, 0.05); // More padding on small devices

    final offset = (monthIndex * (_monthExtent + spacing) - leftPadding).clamp(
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

      final HijriCalendar adjusted = vm.adjustedHijri(currentGreg);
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
      final hijri = vm.adjustedHijri(currentGreg);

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
              final eventAdj = vm.adjustedHijri(e.eventDate!);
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

      void _open() {
        setState(() {
          _selectedDate = currentGreg;
        });

        final hasContent = dayEvents.isNotEmpty || dayReminders.isNotEmpty;

        if (_currentEventStyle == ViewType.LIST) {
          if (hasContent) {
            showEventBottomSheet(
              context,
              currentGreg,
              eventController.events,
              eventController.reminders,
            );
          } else if (islamicEvent != null) {
            Get.to(() => EventDetailsScreen(
                  hijriEvent: islamicEvent,
                  eventColor: Colors.green,
                ));
          } else {
            _navigateToCompactCalendar(currentGreg);
          }
          return;
        }

        if (islamicEvent != null) {
          Get.to(() => EventDetailsScreen(
                hijriEvent: islamicEvent,
                eventColor: Colors.green,
              ));
        } else {
          _navigateToCompactCalendar(currentGreg);
        }
      }

      Widget badgesRow() {
        if (dayEvents.isEmpty && dayReminders.isEmpty && islamicEvent == null) {
          return const SizedBox.shrink();
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...dayEvents.map(
              (event) => Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: _getEventColor(event.eventType ?? "N/A"),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  height: 4,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                ),
              ),
            ),
            if (islamicEvent != null)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        );
      }

      Widget _datePill() {
        return Container(
          decoration: BoxDecoration(
            color: isToday
                ? TColors.primary
                : (isSelected ? TColors.primary.withValues(alpha: 0.10) : null),
            shape: BoxShape.circle,
            border: isSelected || isToday
                ? Border.all(color: TColors.primary, width: 1)
                : null,
          ),
          padding: const EdgeInsets.all(7),
          child: Text(
            primaryLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isToday ? TColors.white : null,
              fontSize: 15,
              fontFamily: 'PublicSans',
              fontWeight:
                  islamicEvent != null ? FontWeight.bold : FontWeight.normal,
              height: 1.0,
            ),
          ),
        );
      }

      Widget compactCell() {
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _datePill(),
                  const SizedBox(width: 2),
                  Text(
                    secondaryLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: const TextStyle(
                      fontFamily: 'PublicSans',
                      fontSize: 9,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 1),
            SizedBox(height: 6, child: Center(child: badgesRow())),
            if (dayReminders.isNotEmpty)
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  gradient: _getReminderGradient(),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        );
      }

      Widget stackedCell() {
        return LayoutBuilder(builder: (context, constraints) {
          final double cellH = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : _cellMainExtent(context);

          const double headerH = 22.0;
          const double barH = 5.0;
          const double barGap = 3.0;
          const double footRoom = 6.0;

          final double availableForBars =
              (cellH - headerH - footRoom).clamp(0.0, cellH);

          final int maxBars = availableForBars <= 0
              ? 0
              : ((availableForBars + barGap) ~/ (barH + barGap)).clamp(0, 3);

          final visible = dayEvents.take(maxBars).toList();
          final remaining = (dayEvents.length - visible.length).clamp(0, 9999);

          final bool canShowMore =
              (headerH + (visible.length * (barH + barGap)) + 9.0) <= cellH &&
                  remaining > 0;

          final bool canShowDot = (headerH +
                      (visible.length * (barH + barGap)) +
                      (canShowMore ? 9.0 : 7.0)) <=
                  cellH &&
              islamicEvent != null;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _datePill(),
                    const SizedBox(width: 2),
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 0, maxWidth: 64),
                      child: Text(
                        secondaryLabel,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.grey, height: 1.0),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              ...visible.map((e) => Container(
                    height: barH,
                    margin: const EdgeInsets.symmetric(
                        vertical: 1.5, horizontal: 6),
                    decoration: BoxDecoration(
                      color: _getEventColor(e.eventType ?? 'N/A'),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )),
              if (canShowMore)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    '+$remaining more',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9, color: Colors.grey, height: 1.0),
                  ),
                ),
              if (canShowDot)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          );
        });
      }

      Widget detailedCell() {
        return LayoutBuilder(builder: (context, constraints) {
          final double h = constraints.hasBoundedHeight
              ? constraints.maxHeight
              : _cellMainExtent(context);
          const double headerH = 18.0;
          const double lineH = 11.0;
          const double bottomPad = 2.0;

          final double available = h - headerH - bottomPad;
          final int maxRows =
              available <= 0 ? 0 : (available / lineH).floor().clamp(0, 2);

          final visible = dayEvents.take(maxRows).toList();
          final int remaining = dayEvents.length - visible.length;
          final bool canShowMoreLine =
              (headerH + bottomPad + (visible.length + 1) * lineH) <= h;
          final bool showPlusMore = remaining > 0 && canShowMoreLine;

          final bool showIslamicTitle = islamicEvent != null &&
              !showPlusMore &&
              (headerH + bottomPad + (visible.length + 1) * lineH) <= h;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _datePill(),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 0, maxWidth: 70),
                      child: Text(
                        secondaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.grey, height: 1.0),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              ...visible.map((e) => Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 1.0, vertical: 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1.2),
                          decoration: BoxDecoration(
                            color: _getEventColor(e.eventType ?? 'N/A'),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          constraints: const BoxConstraints(minWidth: 0),
                          child: Text(
                            (e.title ?? "eventTab".tr),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 9, height: 1.0, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  )),
              if (showPlusMore)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    '+$remaining more',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9, color: Colors.grey, height: 1.0),
                  ),
                ),
              if (showIslamicTitle)
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    islamicEvent.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 9, color: Colors.green, height: 1.0),
                  ),
                ),
            ],
          );
        });
      }

      Widget listCell() {
        return compactCell();
      }

      Widget inner;
      switch (_currentEventStyle) {
        case ViewType.STACKED:
          inner = stackedCell();
          break;
        case ViewType.DETAILED:
          inner = detailedCell();
          break;
        case ViewType.LIST:
          inner = listCell();
          break;
        case ViewType.COMPACT:
          inner = compactCell();
      }

      return GestureDetector(
        onTap: _open,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          child: inner,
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
          Get.toNamed(AppRoutes.yearlyCalendar);
        },
        onViewTypeTap: () {
          showViewTypeMenu(Get.context!);
        },
        onInfoTap: () {
          Get.to(() => const CalendarSettingsScreen());
        },
      ),
      body: SafeArea(
        child: Stack(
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
                        padding: const EdgeInsets.only(
                            left: 10.0, right: 10.0, top: 0, bottom: 16),
                        child: Column(
                          children: [
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: EdgeInsets.only(top: 0, bottom: 24),
                                itemCount: controller.monthList.length,
                                itemBuilder: (context, monthIndex) {
                                  final gregorianMonth =
                                      controller.monthList[monthIndex];
                                  final hijriForDisplay =
                                      vm.adjustedHijri(gregorianMonth);
                                  late DateTime firstGregorianDate;
                                  late int daysInMonthForStructure;
                                  late int firstWeekday;
                                  late HijriCalendar originalMonthKeyForHeader;

                                  if (displayService.isIslamicPrimary) {
                                    final int off =
                                        hijriAdjustmentController.offset;

                                    final adjustedForStructure =
                                        vm.adjustedHijri(gregorianMonth);
                                    final int aYear =
                                        adjustedForStructure.hYear;
                                    final int aMonth =
                                        adjustedForStructure.hMonth;

                                    final adjFirstHijri = HijriCalendar()
                                      ..hYear = aYear
                                      ..hMonth = aMonth
                                      ..hDay = 1;

                                    final DateTime adjFirstGregorianNoOffset =
                                        adjFirstHijri.hijriToGregorian(
                                            aYear, aMonth, 1);
                                    firstGregorianDate =
                                        adjFirstGregorianNoOffset
                                            .subtract(Duration(days: off));

                                    final int nextAMonth =
                                        aMonth == 12 ? 1 : aMonth + 1;
                                    final int nextAYear =
                                        aMonth == 12 ? aYear + 1 : aYear;

                                    final DateTime
                                        nextAdjFirstGregorianNoOffset =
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
                                      vm.adjustedHijri(firstGregorianDate),
                                    );

                                    originalMonthKeyForHeader =
                                        vm.adjustedHijri(firstGregorianDate);
                                  } else {
                                    firstGregorianDate = DateTime(
                                        gregorianMonth.year,
                                        gregorianMonth.month,
                                        1);
                                    daysInMonthForStructure =
                                        vm.gregorianMonthLength(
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
                                        vm.adjustedHijri(firstGregorianDate);
                                  }

                                  final int leadingSlots =
                                      firstGregorianDate.weekday % 7;
                                  final int totalCells =
                                      leadingSlots + daysInMonthForStructure;

                                  return Padding(
                                    key:
                                        monthIndex == 0 ? _firstMonthKey : null,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),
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
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: displayService
                                                                .isIslamicPrimary
                                                            ? TColors.grey
                                                                .withValues(
                                                                    alpha: 0.6)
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
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          displayService
                                                                  .isIslamicPrimary
                                                              ? '${originalMonthKeyForHeader.getLongMonthName()}'
                                                              : vm.hijriSpanLabel(
                                                                  firstGregorianDate,
                                                                  daysInMonthForStructure),
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          overflow: TextOverflow
                                                              .visible,
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                TColors.primary,
                                                          ),
                                                          textAlign:
                                                              TextAlign.left,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                flex: 0,
                                                child: Text(
                                                  displayService
                                                          .isIslamicPrimary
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
                                                    },
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: displayService
                                                                .isGregorianPrimary
                                                            ? TColors.grey
                                                                .withValues(
                                                                    alpha: 0.6)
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
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        alignment: Alignment
                                                            .centerRight,
                                                        child: Text(
                                                          displayService
                                                                  .isGregorianPrimary
                                                              ? '${DateFormat('MMM yyyy').format(gregorianMonth)}'
                                                              : vm.gregorianSpanLabel(
                                                                  firstGregorianDate,
                                                                  daysInMonthForStructure),
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          overflow: TextOverflow
                                                              .visible,
                                                          style: TextStyle(
                                                            fontSize: displayService
                                                                    .isGregorianPrimary
                                                                ? 16
                                                                : 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                TColors.primary,
                                                          ),
                                                          textAlign:
                                                              TextAlign.right,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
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
                                                      textAlign:
                                                          TextAlign.center,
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
                                        const SizedBox(height: 6),
                                        AnimatedSize(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          curve: Curves.easeInOut,
                                          alignment: Alignment.topCenter,
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                                milliseconds: 180),
                                            switchInCurve: Curves.easeOut,
                                            switchOutCurve: Curves.easeIn,
                                            transitionBuilder: (child, anim) =>
                                                FadeTransition(
                                                    opacity: anim,
                                                    child: child),
                                            child: GridView.builder(
                                              key: ValueKey(
                                                  '${_currentEventStyle}_${hijriAdjustmentController.offset}'),
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              gridDelegate:
                                                  SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 7,
                                                mainAxisSpacing: 6,
                                                crossAxisSpacing: 6,
                                                mainAxisExtent:
                                                    _cellMainExtent(context),
                                              ),
                                              itemCount: totalCells,
                                              itemBuilder:
                                                  (context, cellIndex) {
                                                if (cellIndex < leadingSlots) {
                                                  return const SizedBox
                                                      .shrink();
                                                }

                                                final int dayNumber =
                                                    cellIndex -
                                                        leadingSlots +
                                                        1;

                                                if (displayService
                                                    .isIslamicPrimary) {
                                                  final DateTime currentGreg =
                                                      DateTime(
                                                    firstGregorianDate.year,
                                                    firstGregorianDate.month,
                                                    firstGregorianDate.day +
                                                        (dayNumber - 1),
                                                  );

                                                  final adjusted =
                                                      vm.adjustedHijri(
                                                          currentGreg);
                                                  final bool isToday =
                                                      DateUtils.isSameDay(
                                                          currentGreg,
                                                          DateTime.now());
                                                  final bool isSelected =
                                                      DateUtils.isSameDay(
                                                          currentGreg,
                                                          _selectedDate);

                                                  return _buildDayCell(
                                                    currentGreg: currentGreg,
                                                    isToday: isToday,
                                                    isSelected: isSelected,
                                                    primaryLabel:
                                                        '${adjusted.hDay}',
                                                    secondaryLabel:
                                                        '${currentGreg.day}',
                                                    useHijriForEvents: true,
                                                    adjustedHijri: adjusted,
                                                  );
                                                } else {
                                                  final DateTime currentGreg =
                                                      DateTime(
                                                    firstGregorianDate.year,
                                                    firstGregorianDate.month,
                                                    dayNumber,
                                                  );

                                                  final bool isToday =
                                                      DateUtils.isSameDay(
                                                          currentGreg,
                                                          DateTime.now());
                                                  final bool isSelected =
                                                      DateUtils.isSameDay(
                                                          currentGreg,
                                                          _selectedDate);
                                                  final hijriAdjusted =
                                                      vm.adjustedHijri(
                                                          currentGreg);
                                                  final hijriOriginal =
                                                      vm.originalHijri(
                                                          currentGreg);

                                                  return _buildDayCell(
                                                    currentGreg: currentGreg,
                                                    isToday: isToday,
                                                    isSelected: isSelected,
                                                    primaryLabel: '$dayNumber',
                                                    secondaryLabel:
                                                        '${hijriOriginal.hDay}',
                                                    useHijriForEvents: false,
                                                    adjustedHijri:
                                                        hijriAdjusted,
                                                  );
                                                }
                                              },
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
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: TColors.primary,
        onPressed: () {
          setState(() {
            _selectedDate = DateTime.now();
          });
          Future.delayed(const Duration(milliseconds: 50), () {
            if (mounted) {
              _scrollToToday(animated: true);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: FittedBox(
            child: Text(
              'today'.tr,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}

class Responsive {
  static double height(BuildContext context, double percentage) {
    return MediaQuery.of(context).size.height * percentage;
  }

  static double width(BuildContext context, double percentage) {
    return MediaQuery.of(context).size.width * percentage;
  }
}
