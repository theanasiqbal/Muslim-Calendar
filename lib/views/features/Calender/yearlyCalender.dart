import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/CustomGraidentLine.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/viewTypeSelector.dart';
import '../../../controllers/commonControllers/ViewTypeController.dart';
import '../../../controllers/commonControllers/CalendarDisplayServiceController.dart';
import '../../../controllers/features/calenderController.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart'; // ADD THIS IMPORT
import '../../../utils/constants/colors.dart';

class YearlyCalendar extends StatefulWidget {
  const YearlyCalendar({
    super.key,
  });

  @override
  State<YearlyCalendar> createState() => _YearlyCalendarState();
}

class _YearlyCalendarState extends State<YearlyCalendar>
    with TickerProviderStateMixin {
  final HijriCalendarController controller = Get.put(HijriCalendarController());
  final ViewTypeController viewTypeController = Get.put(ViewTypeController());
  final CalendarDisplayService displayService =
      Get.put(CalendarDisplayService());

  // ADD HIJRI ADJUSTMENT CONTROLLER
  late final HijriAdjustmentController hijriAdjustmentController;

  late ScrollController _scrollController;
  late AnimationController _animationController;
  final GlobalKey _yearKey = GlobalKey();
  double _yearHeight = 0.0;
  bool _isInitialScroll = true;
  bool _isScrolling = false;

  // Cache for optimization
  final Map<String, Widget> _cachedMonthWidgets = {};
  final Map<String, Widget> _cachedHeaderWidgets = {};

  @override
  void initState() {
    super.initState();

    // INITIALIZE HIJRI ADJUSTMENT CONTROLLER
    try {
      hijriAdjustmentController = Get.find<HijriAdjustmentController>();
    } catch (e) {
      hijriAdjustmentController = Get.put(HijriAdjustmentController());
    }

    // Initialize with better physics for smoother scrolling
    _scrollController = ScrollController();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Add scroll listener for performance monitoring
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateYearHeight();
      _smoothScrollToCurrentYear();
    });
  }

  // ADD HELPER METHODS FOR ADJUSTED HIJRI DATES
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    final offset = hijriAdjustmentController.offset;
    final adjustedDate = gregorianDate.add(Duration(days: offset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  HijriCalendar _getOriginalHijriDate(DateTime gregorianDate) {
    return HijriCalendar.fromDate(gregorianDate);
  }

  void _onScroll() {
    if (!_isScrolling && _scrollController.position.isScrollingNotifier.value) {
      _isScrolling = true;
    } else if (_isScrolling &&
        !_scrollController.position.isScrollingNotifier.value) {
      _isScrolling = false;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _animationController.dispose();
    _cachedMonthWidgets.clear();
    _cachedHeaderWidgets.clear();
    super.dispose();
  }

  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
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

  void _calculateYearHeight() {
    final RenderBox? renderBox =
        _yearKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null && _isInitialScroll) {
      _yearHeight = renderBox.size.height;
    }
  }

  // UPDATED TO USE ADJUSTED HIJRI DATE
  Future<void> _smoothScrollToCurrentYear() async {
    if (!_scrollController.hasClients) return;

    final isIslamicPrimary = displayService.isIslamicPrimary;
    int targetYearIndex = -1;

    if (isIslamicPrimary) {
      // USE ADJUSTED HIJRI DATE FOR CURRENT YEAR
      final currentHijriYear = _getAdjustedHijriDate(DateTime.now()).hYear;
      Map<int, List<DateTime>> monthsByYear = {};

      for (var month in controller.monthList) {
        // USE ADJUSTED HIJRI DATE FOR GROUPING
        final hijri = _getAdjustedHijriDate(month);
        if (!monthsByYear.containsKey(hijri.hYear)) {
          monthsByYear[hijri.hYear] = [];
        }
        monthsByYear[hijri.hYear]!.add(month);
      }

      var yearEntries = monthsByYear.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));

      targetYearIndex =
          yearEntries.indexWhere((entry) => entry.key == currentHijriYear);
    } else {
      final currentGregorianYear = DateTime.now().year;
      Map<int, List<DateTime>> gregorianMonthsByYear = {};

      for (var month in controller.monthList) {
        if (!gregorianMonthsByYear.containsKey(month.year)) {
          gregorianMonthsByYear[month.year] = [];
        }
        gregorianMonthsByYear[month.year]!.add(month);
      }

      var gregorianYearEntries = gregorianMonthsByYear.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));

      targetYearIndex = gregorianYearEntries
          .indexWhere((entry) => entry.key == currentGregorianYear);
    }

    if (targetYearIndex != -1 && _yearHeight > 0) {
      final targetPosition = (targetYearIndex * _yearHeight).clamp(
        0.0,
        _scrollController.position.maxScrollExtent,
      );

      await _scrollController.animateTo(
        targetPosition,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );

      _isInitialScroll = false;
    }
  }

  // CLEAR CACHE WHEN OFFSET CHANGES (ADD THIS METHOD)
  void _clearCacheOnOffsetChange() {
    _cachedMonthWidgets.clear();
    _cachedHeaderWidgets.clear();
  }

  Widget _buildCachedHeader(String cacheKey, Widget Function() builder) {
    if (!_cachedHeaderWidgets.containsKey(cacheKey)) {
      _cachedHeaderWidgets[cacheKey] = builder();
    }
    return _cachedHeaderWidgets[cacheKey]!;
  }

  // UPDATED HEADER TO USE ADJUSTED HIJRI DATE AND MAKE IT REACTIVE
  Widget _buildIslamicYearViewHeader(int hijriYear, int gregorianYear) {
    // DON'T CACHE HEADERS ANYMORE FOR REACTIVITY, OR USE OFFSET IN CACHE KEY
    final offset = hijriAdjustmentController.offset;
    final cacheKey = 'islamic_${hijriYear}_${gregorianYear}_$offset';

    return _buildCachedHeader(cacheKey, () {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                onTap: () => displayService.setIslamicPrimary(),
                child: Obx(() {
                  final isIslamicPrimary = displayService.isIslamicPrimary;
                  // GET ADJUSTED CURRENT HIJRI DATE
                  final hijriNow = _getAdjustedHijriDate(DateTime.now());

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isIslamicPrimary
                          ? TColors.grey.withOpacity(0.6)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$hijriYear AH",
                          style: const TextStyle(
                            fontFamily: 'Pontano Sans',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: TColors.primary,
                          ),
                        ),
                        if (isIslamicPrimary && hijriYear == hijriNow.hYear)
                          Text(
                            "${hijriNow.hDay}${_getOrdinalSuffix(hijriNow.hDay)} ${"dayOrdinal".tr} ${hijriNow.getLongMonthName()}",
                            style: const TextStyle(
                                fontFamily: 'Pontano Sans',
                                fontSize: 8,
                                fontWeight: FontWeight.w300,
                                color: TColors.textHintColor),
                          ),
                        if (!isIslamicPrimary) const CustomGradientLine(),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => displayService.setGregorianPrimary(),
                child: Obx(() {
                  final isGregorianPrimary = displayService.isGregorianPrimary;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$gregorianYear",
                          style: const TextStyle(
                              fontFamily: 'Pontano Sans',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: TColors.primary,
                              letterSpacing: 0.03),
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
    });
  }

// UPDATED GREGORIAN HEADER TO USE ADJUSTED HIJRI DATE
  Widget _buildGregorianYearViewHeader(int year, int hijriYear) {
    final offset = hijriAdjustmentController.offset;
    final cacheKey = 'gregorian_${year}_${hijriYear}_$offset';

    return _buildCachedHeader(cacheKey, () {
      final gregorianNow = DateTime.now();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: InkWell(
                onTap: () => displayService.setIslamicPrimary(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      // GET ADJUSTED HIJRI DATE
                      final hijriNow = _getAdjustedHijriDate(DateTime.now());

                      return Row(
                        children: [
                          Text(
                            "$hijriYear AH",
                            style: const TextStyle(
                              fontFamily: 'Pontano Sans',
                              fontSize: 18,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: TColors.primary,
                            ),
                          ),
                          // Add spacing between year and day info
                          if (displayService.isGregorianPrimary &&
                              year == gregorianNow.year) ...[
                            const SizedBox(width: 8),
                            Text(
                              "${hijriNow.hDay}${_getOrdinalSuffix(hijriNow.hDay)} ${"dayOrdinal".tr} ${hijriNow.getLongMonthName()}",
                              style: const TextStyle(
                                fontFamily: 'Pontano Sans',
                                fontSize: 8,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ],
                      );
                    }),
                    // Move the gradient line outside the Row to appear below
                    Obx(() => !displayService.isIslamicPrimary
                        ? const CustomGradientLine()
                        : const SizedBox.shrink()),
                  ],
                ),
              ),
            ),
            // Add some spacing to push the year more to the right
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: InkWell(
                onTap: () => displayService.setGregorianPrimary(),
                child: Obx(() => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: displayService.isGregorianPrimary
                            ? TColors.grey.withOpacity(0.6)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.only(
                          left: 19, top: 10, right: 70, bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "$year",
                            style: const TextStyle(
                              fontFamily: 'Pontano Sans',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: TColors.primary,
                            ),
                          ),
                        ],
                      ),
                    )),
              ),
            ),
          ],
        ),
      );
    });
  }

  // UPDATED MONTH WIDGET TO USE ADJUSTED HIJRI DATE AND INCLUDE OFFSET IN CACHE KEY
  Widget _buildOptimizedMonthWidget({
    required String monthName,
    required DateTime firstDisplayDate,
    required DateTime firstDayOfMonth,
    required DateTime lastDayOfMonth,
    required bool isHijri,
    required VoidCallback onTap,
  }) {
    final offset = hijriAdjustmentController.offset;
    final cacheKey =
        '${monthName}_${firstDayOfMonth.toString()}_${isHijri}_$offset';

    if (!_cachedMonthWidgets.containsKey(cacheKey)) {
      _cachedMonthWidgets[cacheKey] = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4),
            child: Text(
              monthName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Pontano Sans',
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(33, 43, 54, 1)),
            ),
          ),
          Expanded(
            child: Card(
              color: TColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    const SizedBox(height: 6),
                    // Weekday headers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                          .map((e) => Expanded(
                                child: Center(
                                  child: Text(
                                    e,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      height: 1.2,
                                      color: TColors.textHintColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 3),
                    // Calendar days
                    Expanded(
                      child: _buildCalendarGrid(
                        firstDisplayDate: firstDisplayDate,
                        firstDayOfMonth: firstDayOfMonth,
                        lastDayOfMonth: lastDayOfMonth,
                        isHijri: isHijri,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return InkWell(
      onTap: onTap,
      child: _cachedMonthWidgets[cacheKey]!,
    );
  }

  // UPDATED CALENDAR GRID TO USE ADJUSTED HIJRI DATE
  Widget _buildCalendarGrid({
    required DateTime firstDisplayDate,
    required DateTime firstDayOfMonth,
    required DateTime lastDayOfMonth,
    required bool isHijri,
  }) {
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: 1.2,
      ),
      itemCount: 42,
      itemBuilder: (context, index) {
        final currentDate = firstDisplayDate.add(Duration(days: index));
        final isCurrentMonth = !currentDate.isBefore(firstDayOfMonth) &&
            !currentDate.isAfter(lastDayOfMonth);
        final isToday = DateUtils.isSameDay(currentDate, DateTime.now());
        final shouldHighlightToday = isToday && isCurrentMonth;

        String dayText = '';
        if (isCurrentMonth) {
          dayText = isHijri
              ? '${_getAdjustedHijriDate(currentDate).hDay}' // USE ADJUSTED DATE
              : '${currentDate.day}';
        }

        return Container(
          decoration: BoxDecoration(
            color: shouldHighlightToday ? TColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              dayText,
              style: TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 6,
                height: 1.2,
                color: shouldHighlightToday
                    ? Colors.white
                    : isCurrentMonth
                        ? Color.fromRGBO(33, 43, 54, 1)
                        : Colors.transparent,
              ),
            ),
          ),
        );
      },
    );
  }

  // UPDATED ISLAMIC YEAR VIEW TO USE ADJUSTED HIJRI DATES
  Widget _buildIslamicYearView(
      List<MapEntry<int, List<DateTime>>> yearEntries) {
    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      cacheExtent: 1000,
      itemCount: yearEntries.length,
      itemBuilder: (context, yearIndex) {
        final yearEntry = yearEntries[yearIndex];
        final year = yearEntry.key;
        final months = yearEntry.value;

        final key = yearIndex == 0 ? _yearKey : null;
        final firstMonth = months.isNotEmpty ? months.first : null;
        final gregorianYear = firstMonth != null ? firstMonth.year : 0;

        return Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIslamicYearViewHeader(year, gregorianYear),
            const SizedBox(height: 10),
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
                // USE ADJUSTED HIJRI DATE FOR DISPLAY
                final hijri = _getAdjustedHijriDate(gregorianMonth);
                // USE ORIGINAL HIJRI DATE FOR BOUNDARIES
                final originalHijri = _getOriginalHijriDate(gregorianMonth);

                final firstDayOfHijriMonth = HijriCalendar()
                  ..hYear = originalHijri.hYear
                  ..hMonth = originalHijri.hMonth
                  ..hDay = 1;
                final firstGregorianDate =
                    firstDayOfHijriMonth.hijriToGregorian(
                        firstDayOfHijriMonth.hYear,
                        firstDayOfHijriMonth.hMonth,
                        firstDayOfHijriMonth.hDay);

                final lastDayOfHijriMonth = HijriCalendar()
                  ..hYear = originalHijri.hYear
                  ..hMonth = originalHijri.hMonth
                  ..hDay = originalHijri.lengthOfMonth;
                final lastGregorianDate = lastDayOfHijriMonth.hijriToGregorian(
                    lastDayOfHijriMonth.hYear,
                    lastDayOfHijriMonth.hMonth,
                    lastDayOfHijriMonth.hDay);

                final firstDisplayDate = firstGregorianDate.subtract(
                  Duration(days: firstGregorianDate.weekday % 7),
                );

                return _buildOptimizedMonthWidget(
                  monthName: hijri
                      .getLongMonthName(), // USE ADJUSTED HIJRI FOR DISPLAY
                  firstDisplayDate: firstDisplayDate,
                  firstDayOfMonth: firstGregorianDate,
                  lastDayOfMonth: lastGregorianDate,
                  isHijri: true,
                  onTap: () {
                    controller.setTargetHijriDate(hijri.hYear, hijri.hMonth);
                    viewTypeController.selectedViewType.value = 'Compact';
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildGregorianYearView() {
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
      controller: _scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      cacheExtent: 1000,
      itemCount: gregorianYearEntries.length,
      itemBuilder: (context, yearIndex) {
        final yearEntry = gregorianYearEntries[yearIndex];
        final year = yearEntry.key;
        final months = yearEntry.value;

        final key = yearIndex == 0 ? _yearKey : null;
        final firstDayOfGregorianYear = DateTime(year, 1, 1);
        // USE ADJUSTED HIJRI DATE FOR CORRESPONDING YEAR
        final correspondingHijriYear =
            _getAdjustedHijriDate(firstDayOfGregorianYear).hYear;

        return Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGregorianYearViewHeader(year, correspondingHijriYear),
            const SizedBox(height: 10),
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
                final firstDayOfMonth =
                    DateTime(gregorianMonth.year, gregorianMonth.month, 1);
                final lastDayOfMonth =
                    DateTime(gregorianMonth.year, gregorianMonth.month + 1, 0);
                final firstDisplayDate = firstDayOfMonth.subtract(
                  Duration(days: firstDayOfMonth.weekday % 7),
                );

                return _buildOptimizedMonthWidget(
                  monthName: DateFormat('MMMM').format(gregorianMonth),
                  firstDisplayDate: firstDisplayDate,
                  firstDayOfMonth: firstDayOfMonth,
                  lastDayOfMonth: lastDayOfMonth,
                  isHijri: false,
                  onTap: () {
                    // USE ADJUSTED HIJRI DATE FOR NAVIGATION
                    final hijri = _getAdjustedHijriDate(gregorianMonth);
                    controller.setTargetHijriDate(hijri.hYear, hijri.hMonth);
                    viewTypeController.selectedViewType.value = 'Compact';
                  },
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
        },
      ),
      // WRAP BODY IN OBX TO MAKE IT REACTIVE TO OFFSET CHANGES
      body: Obx(() {
        // FORCE REBUILD WHEN OFFSET CHANGES
        final currentOffset = hijriAdjustmentController.offset;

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
                    Map<int, List<DateTime>> monthsByYear = {};
                    for (var month in controller.monthList) {
                      // USE ADJUSTED HIJRI DATE FOR GROUPING
                      final hijri = _getAdjustedHijriDate(month);
                      if (!monthsByYear.containsKey(hijri.hYear)) {
                        monthsByYear[hijri.hYear] = [];
                      }
                      monthsByYear[hijri.hYear]!.add(month);
                    }
                    var yearEntries = monthsByYear.entries.toList()
                      ..sort((a, b) => a.key.compareTo(b.key));

                    return _buildIslamicYearView(yearEntries);
                  } else {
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
