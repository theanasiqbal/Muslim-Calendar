import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:timeline_tile/timeline_tile.dart';

/// Reusable function to show events in a bottom sheet
void showEventBottomSheet(
  BuildContext context,
  DateTime date,
  List<Datum> events,
) {
  final dayEvents =
      events.where((e) => DateUtils.isSameDay(e.eventDate, date)).toList();
  final hijriDate = HijriCalendar.fromDate(date);

  // Helper function for suffix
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
          maxHeight: MediaQuery.of(context).size.height * 0.85,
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
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: dayEvents.length,
                itemBuilder: (context, index) {
                  final event = dayEvents[index];

                  final safeEventType =
                      (event.eventType ?? "N/A").capitalizeFirst ?? "N/A";
                  final safeTitle =
                      (event.title != null && event.title!.isNotEmpty)
                          ? (event.title!.length > 30
                              ? '${event.title!.substring(0, 30)}...'
                              : event.title!)
                          : "N/A";
                  final safeStartTime = event.eventTime ?? "N/A";
                  final safeLocation = event.location?.name ?? "N/A";

                  return TimelineTile(
                    isFirst: index == 0,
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
                              color: _getEventColor(event.eventType ?? "N/A"),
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
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                safeStartTime,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              Text(
                                safeLocation,
                                style: TextStyle(color: Colors.grey[600]),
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
  );
}
