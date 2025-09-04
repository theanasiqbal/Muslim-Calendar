/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/models/event_model_response.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';

class EventDetailsScreen extends StatelessWidget {
  final Event event;
  final Color eventColor;

  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.eventColor,
  });

  // Helper method to get adjusted Hijri date with offset
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    try {
      final hijriAdjustmentController = Get.find<HijriAdjustmentController>();
      final offset = hijriAdjustmentController.offset;
      final adjustedDate = gregorianDate.add(Duration(days: offset));
      return HijriCalendar.fromDate(adjustedDate);
    } catch (e) {
      return HijriCalendar.fromDate(gregorianDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hijriDate = _getAdjustedHijriDate(event.date);

    return Scaffold(
      backgroundColor: TColors.white,
      appBar: CustomAppBar(
        title: "",
        showLeading: true,
        showSearch: false,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10.0, right: 16, left: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Center title
            const Center(
              child: Text(
                'Event Details',
                style: TextStyle(
                  fontFamily: 'Pontano Sans',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.5,
                  letterSpacing: 0,
                  color: TColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Event Title
            Text(
              event.title,
              style: const TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: TColors.textSecondary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),

            // Islamic Date
            Text(
              '${DateFormat('EEEE').format(event.date)}, ${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H',
              style: const TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: TColors.darkerGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),

            // All day text
            Text(
              event.isAllDay ? 'All day' : (event.time ?? 'No time specified'),
              style: const TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: TColors.darkerGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            // First Divider
            Container(
              height: 1,
              width: double.infinity,
              color: TColors.mildGrey,
            ),
            const SizedBox(height: 10),

            // Calendar row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Calendar',
                  style: TextStyle(
                    fontFamily: 'PublicSans',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: TColors.textSecondary,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: eventColor,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Islamic Calendar',
                      style: TextStyle(
                        fontFamily: 'PublicSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: TColors.darkerGrey,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Second Divider
            Container(
              height: 1,
              width: double.infinity,
              color: TColors.mildGrey,
            ),
            const SizedBox(height: 10),

            // Location if available
            // if (event.location != null && event.location!.isNotEmpty) ...[
            //   const SizedBox(height: 24),
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       const Text(
            //         'Location',
            //         style: TextStyle(
            //           fontFamily: 'PublicSans',
            //           fontSize: 18,
            //           fontWeight: FontWeight.w600,
            //           color: TColors.textSecondary,
            //         ),
            //       ),
            //       Expanded(
            //         child: Text(
            //           event.location!,
            //           textAlign: TextAlign.end,
            //           style: const TextStyle(
            //             fontFamily: 'PublicSans',
            //             fontSize: 16,
            //             fontWeight: FontWeight.w500,
            //             color: TColors.grey,
            //           ),
            //           overflow: TextOverflow.ellipsis,
            //         ),
            //       ),
            //     ],
            //   ),
            //   const SizedBox(height: 24),
            //   Container(
            //     height: 1,
            //     width: double.infinity,
            //     color: TColors.grey.withOpacity(0.3),
            //   ),
            // ],

            // Description if available
            if (event.description != null && event.description!.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Description',
                style: TextStyle(
                  fontFamily: 'PublicSans',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: TColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                event.description!,
                style: const TextStyle(
                  fontFamily: 'PublicSans',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: TColors.grey,
                  height: 1.6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getCalendarTypeName(String eventType) {
    // Always return "Islamic Calendar" as requested
    return 'Islamic Calendar';
  }
} */

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/controllers/commonControllers/islamic_events_package_controller.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/views/features/Event/edit_event_screen.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';

class EventDetailsScreen extends StatelessWidget {
  final Datum? event; // ✅ Optional
  final HijriEvent? hijriEvent; // ✅ Optional
  final Color eventColor;

  const EventDetailsScreen({
    super.key,
    this.event,
    this.hijriEvent,
    required this.eventColor,
  });

  // Helper method to get adjusted Hijri date with offset
  HijriCalendar _getAdjustedHijriDate(DateTime gregorianDate) {
    try {
      final hijriAdjustmentController = Get.find<HijriAdjustmentController>();
      final offset = hijriAdjustmentController.offset;
      final adjustedDate = gregorianDate.add(Duration(days: offset));
      return HijriCalendar.fromDate(adjustedDate);
    } catch (e) {
      return HijriCalendar.fromDate(gregorianDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isHijri = hijriEvent != null;
    final title = isHijri ? hijriEvent!.title : event!.title;
    final description =
        isHijri ? (hijriEvent!.description ?? "") : (event!.description ?? "");
    final location = isHijri ? hijriEvent!.location : (event!.location ?? "");
    final isAllDay = isHijri ? hijriEvent!.isAllDay : event!.isAllDay;
    final date = isHijri ? hijriEvent!.date : event!.eventDate;

    // Hijri date
    HijriCalendar? hijriDate;
    if (date != null) {
      hijriDate = _getAdjustedHijriDate(date);
    } else if (isHijri) {
      // Build Hijri date manually if no Gregorian date stored
      hijriDate = HijriCalendar()
        ..hDay = hijriEvent!.day
        ..hMonth = hijriEvent!.month
        ..hYear = HijriCalendar.now().hYear;
    }

    return Scaffold(
      backgroundColor: TColors.white,
      appBar: CustomAppBar(
        title: "",
        showLeading: true,
        showSearch: false,
        showOtherIcons: false,
        onLeadingTap: () => Get.back(),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10.0, right: 16, left: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'Event Details',
                style: TextStyle(
                  fontFamily: 'Pontano Sans',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.5,
                  color: TColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Title
            // Title row with Edit button for Event model
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    title ?? "N/A",
                    style: const TextStyle(
                      fontFamily: 'PublicSans',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TColors.textSecondary,
                      height: 1.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Show edit button only if event (not hijriEvent)
                if (event != null)
                  IconButton(
                    icon: const Icon(Icons.edit,
                        color: TColors.primary, size: 22),
                    onPressed: () {
                      Get.to(() => EditEventScreen(event: event!));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Date info
            if (date != null && hijriDate != null)
              Text(
                '${DateFormat('EEEE').format(date)}, ${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H',
                style: const TextStyle(
                  fontFamily: 'PublicSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: TColors.darkerGrey,
                  height: 1.4,
                ),
              )
            else if (hijriDate != null)
              Text(
                '${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H',
                style: const TextStyle(
                  fontFamily: 'PublicSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: TColors.darkerGrey,
                  height: 1.4,
                ),
              ),
            const SizedBox(height: 8),

            // Time or all-day
            Text(
              isAllDay
                  ? 'All day'
                  : (isHijri
                      ? 'Hijri based event'
                      : (event!.eventTime ?? 'No time')),
              style: const TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: TColors.darkerGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),

            // inside your build() => Column(children: [])
// After the "All day" / time section and before the divider
            Text(
              isHijri
                  ? (hijriEvent!.eventType ??
                      "Islamic Event") // fallback if null
                  : (event!.eventType ?? "General Event"),
              style: const TextStyle(
                fontFamily: 'PublicSans',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: TColors.darkerGrey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),

            Container(
                height: 1, width: double.infinity, color: TColors.mildGrey),
            const SizedBox(height: 10),

            // Calendar row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Calendar',
                  style: TextStyle(
                    fontFamily: 'PublicSans',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: TColors.textSecondary,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: eventColor,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isHijri ? 'Islamic Calendar' : 'Islamic Calendar',
                      style: const TextStyle(
                        fontFamily: 'PublicSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: TColors.darkerGrey,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),

            Container(
                height: 1, width: double.infinity, color: TColors.mildGrey),
            const SizedBox(height: 10),

            // // Location
            // if (location.isNotEmpty) ...[
            //   Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //     children: [
            //       const Text(
            //         'Location',
            //         style: TextStyle(
            //           fontFamily: 'PublicSans',
            //           fontSize: 18,
            //           fontWeight: FontWeight.w600,
            //           color: TColors.textSecondary,
            //         ),
            //       ),
            //       Expanded(
            //         child: Text(
            //           location,
            //           textAlign: TextAlign.end,
            //           style: const TextStyle(
            //             fontFamily: 'PublicSans',
            //             fontSize: 16,
            //             fontWeight: FontWeight.w500,
            //             color: TColors.grey,
            //           ),
            //           overflow: TextOverflow.ellipsis,
            //         ),
            //       ),
            //     ],
            //   ),
            //   const SizedBox(height: 24),
            //   Container(
            //     height: 1,
            //     width: double.infinity,
            //     color: TColors.grey.withOpacity(0.3),
            //   ),
            // ],

            // Description
            // if (description.isNotEmpty) ...[
            //   const SizedBox(height: 24),
            //   const Text(
            //     'Description',
            //     style: TextStyle(
            //       fontFamily: 'PublicSans',
            //       fontSize: 18,
            //       fontWeight: FontWeight.w600,
            //       color: TColors.textSecondary,
            //     ),
            //   ),
            //   const SizedBox(height: 16),
            //   Text(
            //     description,
            //     style: const TextStyle(
            //       fontFamily: 'PublicSans',
            //       fontSize: 16,
            //       fontWeight: FontWeight.w500,
            //       color: TColors.grey,
            //       height: 1.6,
            //     ),
            //   ),
            // ],
          ],
        ),
      ),
    );
  }
}
