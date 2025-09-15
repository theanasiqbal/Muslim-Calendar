import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/helpers/time_util.dart';
import 'package:muslim_calendar/controllers/commonControllers/hijri_adjustment_controller.dart';
import 'package:timeline_tile/timeline_tile.dart';

/// Reusable function to show events and reminders in a bottom sheet
void showEventBottomSheet(
  BuildContext context,
  DateTime date,
  List<Datum> events,
  List<DatumForRemainders> reminders,
) {
  // Get the hijri adjustment controller
  final hijriAdjustmentController = Get.find<HijriAdjustmentController>();

  // Helper methods for consistent offset handling
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    final offset = hijriAdjustmentController.offset;
    final adjustedDate = gregorianDate.add(Duration(days: offset));
    return HijriCalendar.fromDate(adjustedDate);
  }

  HijriCalendar _getOriginalHijriDate(DateTime gregorianDate) {
    return HijriCalendar.fromDate(gregorianDate);
  }

  // Get the adjusted Hijri date for the selected date (what's displayed in calendar)
  final adjustedDateHijri = _getAdjustedHijriDate(date);

  // Filter events using Hijri-based comparison (same logic as CompactCalendar)
  final dayEvents = events.where((event) {
    if (event.eventDate == null) return false;
    final eventHijri = _getOriginalHijriDate(event.eventDate!);
    return eventHijri.hDay == adjustedDateHijri.hDay &&
        eventHijri.hMonth == adjustedDateHijri.hMonth &&
        eventHijri.hYear == adjustedDateHijri.hYear;
  }).toList();

  // Filter reminders using Hijri-based comparison (same logic as CompactCalendar)
  final dayReminders = reminders.where((reminder) {
    if (reminder.date == null) return false;
    final reminderHijri = _getOriginalHijriDate(reminder.date!);
    return reminderHijri.hDay == adjustedDateHijri.hDay &&
        reminderHijri.hMonth == adjustedDateHijri.hMonth &&
        reminderHijri.hYear == adjustedDateHijri.hYear;
  }).toList();

  // Combine and sort events and reminders by time
  final List<dynamic> allDayItems = [...dayEvents, ...dayReminders];
  allDayItems.sort((a, b) {
    final timeA = a is Datum ? a.eventTime : (a as DatumForRemainders).time;
    final timeB = b is Datum ? b.eventTime : (b as DatumForRemainders).time;
    return TimeUtils.compareTimes(timeA, timeB);
  });

  // Use the adjusted Hijri date for display (shows the same date as calendar)
  final hijriDate = adjustedDateHijri;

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

  Color _getReminderColor() {
    return TColors.accent; // A distinct color for reminders
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    barrierColor: TColors.transparent,
    backgroundColor: TColors.primary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(30.0),
      ),
    ),
    builder: (_) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.40,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Header
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                '${hijriDate.hDay}${_getOrdinalSuffix(hijriDate.hDay)} '
                                '${hijriDate.getLongMonthName()}, ${hijriDate.hYear} AH',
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

            /// Timeline Container
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
                child: allDayItems.isEmpty
                    ? const Center(
                        child: Text(
                          "No events or reminders for this day.",
                          style: TextStyle(
                            color: TColors.grey,
                            fontFamily: 'PublicSans',
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: allDayItems.length,
                        itemBuilder: (context, index) {
                          final item = allDayItems[index];

                          final isEvent = item is Datum;
                          final isReminder = item is DatumForRemainders;

                          final safeEventType = isEvent
                              ? (item.eventType ?? "N/A").capitalizeFirst ??
                                  "N/A"
                              : "Reminder";
                          final safeTitle =
                              (isEvent ? item.title : item.title) ?? "N/A";
                          final safeTime = isEvent ? item.eventTime : item.time;
                          final safeLocation =
                              isEvent ? item.location?.name : null;

                          return TimelineTile(
                            isFirst: index == 0,
                            isLast: index == allDayItems.length - 1,
                            indicatorStyle: IndicatorStyle(
                              width: 20,
                              color: isEvent
                                  ? _getEventColor(safeEventType)
                                  : _getReminderColor(),
                              padding: const EdgeInsets.all(6),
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
                                      color: isEvent
                                          ? _getEventColor(safeEventType)
                                          : _getReminderColor(),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14.0, vertical: 4),
                                    child: Text(
                                      safeEventType,
                                      style: const TextStyle(
                                        fontFamily: 'PublicSans',
                                        fontWeight: FontWeight.w600,
                                        color: TColors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    safeTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        safeTime ?? "N/A",
                                        style:
                                            TextStyle(color: Colors.grey[600]),
                                      ),
                                      if (safeLocation != null)
                                        Text(
                                          safeLocation,
                                          style: TextStyle(
                                              color: Colors.grey[600]),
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
            ),
          ],
        ),
      );
    },
  );
}
