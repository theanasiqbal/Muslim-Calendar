/*import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/controllers/commonControllers/islamic_events_package_controller.dart';
import 'package:muslim_calendar/controllers/features/event_controller/eventController.dart';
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

// Add this method in EventDetailsScreen class (after the _getAdjustedHijriDate method):

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TColors.white,
        title: const Text(
          'Delete Event',
          style: TextStyle(
            fontFamily: 'PublicSans',
            fontWeight: FontWeight.w600,
            color: TColors.textSecondary,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this event? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'PublicSans',
            color: TColors.darkerGrey,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: TColors.darkerGrey),
            ),
          ),
          TextButton(
            onPressed: () async {
              Get.back(); // Close dialog first
              try {
                final eventController = Get.find<EventController>();
                await eventController.deleteEvent(
                  eventId: event!.id.toString(),
                );
                Get.back(); // Go back to previous screen after deletion
              } catch (e) {
                // Handle case where EventController is not found
                Get.snackbar(
                  'Error',
                  'Unable to delete event at this time',
                  backgroundColor: TColors.error,
                  colorText: TColors.white,
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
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

// Title row with 3-dot menu for Event model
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

                // Show 3-dot menu only if event (not hijriEvent)
                if (event != null)
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: TColors.primary,
                      size: 22,
                    ),
                    color: TColors.white,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: TColors.primary, size: 20),
                            SizedBox(width: 12),
                            Text(
                              'Edit',
                              style: TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: TColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'share',
                        child: Row(
                          children: [
                            Icon(Icons.share, color: TColors.primary, size: 20),
                            SizedBox(width: 12),
                            Text(
                              'Share',
                              style: TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: TColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red, size: 20),
                            SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: TextStyle(
                                fontFamily: 'PublicSans',
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (String value) {
                      switch (value) {
                        case 'edit':
                          Get.to(() => EditEventScreen(event: event!));
                          break;
                        case 'share':
                          // Add your share functionality here
                          // Get.snackbar(
                          //   'Share',
                          //   'Share functionality will be implemented',
                          //   backgroundColor: TColors.primary,
                          //   colorText: TColors.white,
                          // );
                          break;
                        case 'delete':
                          _showDeleteConfirmation(context);
                          break;
                      }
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
 */

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/controllers/commonControllers/islamic_events_package_controller.dart';
import 'package:muslim_calendar/controllers/features/event_controller/eventController.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart'; // Import the reminder model
import 'package:muslim_calendar/views/features/Event/edit_event_screen.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../controllers/commonControllers/hijri_adjustment_controller.dart';
import '../../../utils/constants/colors.dart';

class EventDetailsScreen extends StatelessWidget {
  final Datum? event;
  final HijriEvent? hijriEvent;
  final DatumForRemainders? reminder; // ✅ New optional parameter for reminders
  final Color eventColor;

  const EventDetailsScreen({
    super.key,
    this.event,
    this.hijriEvent,
    this.reminder, // ✅ Add to constructor
    required this.eventColor,
  });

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

  void _showDeleteConfirmation(BuildContext context,
      {bool isReminder = false}) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: TColors.white,
          insetPadding: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),

                // Title
                Text(
                  isReminder ? 'Delete Reminder' : 'Delete Event',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: TColors.primary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Warning Message
                Text(
                  isReminder
                      ? 'Are you sure you want to delete this reminder? This action cannot be undone.'
                      : 'Are you sure you want to delete this event? This action cannot be undone.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontFamily: 'PublicSans',
                  ),
                ),
                const SizedBox(height: 16),

                // Action Buttons (side-by-side)
                Row(
                  children: [
                    // Cancel
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromRGBO(157, 157, 157, 1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          side: BorderSide.none,
                          shadowColor: Colors.transparent,
                        ).copyWith(
                          overlayColor:
                              MaterialStateProperty.all(Colors.transparent),
                          foregroundColor:
                              MaterialStateProperty.all(Colors.white),
                        ),
                        onPressed: () => Get.back(),
                        child: const Text("Cancel"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Delete
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: TColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                        ),
                        onPressed: () async {
                          Get.back(); // close dialog first
                          try {
                            final eventController = Get.find<EventController>();
                            if (isReminder) {
                              await eventController.deleteReminder(
                                  reminderId: reminder!.id.toString());
                            } else {
                              await eventController.deleteEvent(
                                  eventId: event!.id.toString());
                            }
                          } catch (e) {
                            Get.snackbar(
                              'Error',
                              'Unable to delete ${isReminder ? "reminder" : "event"} at this time',
                              backgroundColor: TColors.error,
                              colorText: TColors.white,
                            );
                          }
                        },
                        child: Text(
                          isReminder ? "Yes, Delete " : "Yes, Delete ",
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build method of details screen from where i am navigating ..
  @override
  Widget build(BuildContext context) {
    final bool isHijri = hijriEvent != null;
    final bool isReminder = reminder != null; // ✅ Check if it's a reminder

    // ✅ Use a single item variable for simplified logic
    final dynamic item = event ?? reminder ?? hijriEvent;

    // ✅ Conditionally assign values based on the item type
    final String? title = isReminder
        ? reminder!.title
        : isHijri
            ? hijriEvent!.title
            : event!.title;

    final String? description = isReminder
        ? reminder!.notes
        : isHijri
            ? hijriEvent!.description
            : event!.description;

    final dynamic location = isReminder
        ? null // Reminders don't have a location field
        : isHijri
            ? hijriEvent!.location
            : event!.location;

    final bool isAllDay = isReminder
        ? false
        : isHijri
            ? hijriEvent!.isAllDay
            : event!.isAllDay;

    final DateTime? date = isReminder
        ? reminder!.date
        : isHijri
            ? hijriEvent!.date
            : event!.eventDate;

    // Hijri date
    HijriCalendar? hijriDate;
    if (date != null) {
      hijriDate = _getAdjustedHijriDate(date);
    } else if (isHijri) {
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
        padding: const EdgeInsets.only(top: 5.0, right: 16, left: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                isReminder
                    ? 'Reminder Details'
                    : 'Event Details', // ✅ Dynamic heading
                style: const TextStyle(
                  fontFamily: 'Pontano Sans',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.5,
                  color: TColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 22),

            // Title row with 3-dot menu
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

                // Show 3-dot menu only if it's an app event or reminder
                if (event != null || reminder != null)
                  PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert,
                        color: TColors.primary,
                        size: 22,
                      ),
                      color: TColors.white,
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (BuildContext context) => [
                            // Edit is only available for events
                            if (event != null || reminder != null)
                              const PopupMenuItem<String>(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit,
                                        color: TColors.primary, size: 20),
                                    SizedBox(width: 12),
                                    Text(
                                      'Edit',
                                      style: TextStyle(
                                        fontFamily: 'PublicSans',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: TColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const PopupMenuItem<String>(
                              value: 'share',
                              child: Row(
                                children: [
                                  Icon(Icons.share,
                                      color: TColors.primary, size: 20),
                                  SizedBox(width: 12),
                                  Text(
                                    'Share',
                                    style: TextStyle(
                                      fontFamily: 'PublicSans',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: TColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete,
                                      color: Colors.red, size: 20),
                                  SizedBox(width: 12),
                                  Text(
                                    'Delete',
                                    style: TextStyle(
                                      fontFamily: 'PublicSans',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                      onSelected: (String value) {
                        switch (value) {
                          case 'edit':
                            if (event != null) {
                              // Navigate to edit event
                              Get.to(() => EditEventScreen(
                                  event: event!, isReminder: false));
                            } else if (reminder != null) {
                              // Navigate to edit reminder
                              Get.to(() => EditEventScreen(
                                  reminder: reminder!, isReminder: true));
                            }
                            break;
                          case 'share':
                            // Add your share functionality here
                            break;
                          case 'delete':
                            _showDeleteConfirmation(context,
                                isReminder: isReminder);
                            break;
                        }
                      }),
              ],
            ),
            const SizedBox(height: 8),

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
                  : isReminder
                      ? (reminder!.time ?? 'No time')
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

            // Type
            Text(
              isReminder
                  ? (reminder!.type ?? "General Reminder")
                  : isHijri
                      ? (hijriEvent!.eventType ?? "Islamic Event")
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
                      isReminder
                          ? 'Islamic Calendar'
                          : isHijri
                              ? 'Islamic Calendar'
                              : 'Islamic Calendar',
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
            // if (location != null) ...[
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
            //           isHijri ? location : location.name ?? "N/A",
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

            // // Description
            // if (description != null && description.isNotEmpty) ...[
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
