import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:muslim_calendar/models/events/getReminderResponseModel.dart';

class TimeUtils {
  /// Converts 24-hour time string to 12-hour format with AM/PM
  /// Handles formats like "21:33:15.127Z", "14:30:00", etc.
  static String format24HourTo12Hour(String timeString) {
    try {
      // Remove 'Z' if present and handle milliseconds
      final cleanTimeStr = timeString.replaceAll('Z', '').split('.')[0];
      final timeParts = cleanTimeStr.split(':');

      if (timeParts.length >= 2) {
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final timeOfDay = TimeOfDay(hour: hour, minute: minute);
        return timeOfDay.format(Get.context!);
      }
    } catch (e) {
      print('Error parsing time: $e');
    }
    return timeString; // Return original if parsing fails
  }

  /// Gets formatted time display for any event type
  /// Returns appropriate time string based on event properties
  static String getTimeDisplay(dynamic event,
      {bool isAllDay = true,
      bool isHijriEvent = false,
      bool isDatumEvent = false,
      bool isReminderEvent = false}) {
    // ✅ Add reminder parameter

    if (isAllDay) {
      return 'All-day';
    }

    if (isHijriEvent) {
      return 'Hijri only';
    }

    // ✅ Handle reminder events
    if (isReminderEvent && event is DatumForRemainders) {
      if (false == true) {
        return 'All-day';
      }

      // Check if reminder has a specific time
      if (event.time != null) {
        // Assuming reminderTime is a DateTime or String
        if (event.time is DateTime) {
          return DateFormat('h:mm a').format(event.time as DateTime);
        } else if (event.time is String && (event.time as String).isNotEmpty) {
          return format24HourTo12Hour(event.time as String);
        }
      }

      // If no specific time, check if there's an eventTime property
      if (event.time != null && event.time!.isNotEmpty) {
        return format24HourTo12Hour(event.time!);
      }

      return 'All-day';
    }

    if (isDatumEvent && event is Datum) {
      if (event.eventTime != null && event.eventTime!.isNotEmpty) {
        return format24HourTo12Hour(event.eventTime!);
      }
      return 'No time set';
    }

    return 'No time';
  }

  /// Extracts hour from 24-hour time string for time slot matching
  /// Returns the hour in 24-hour format (0-23)
  static int? getHourFromTimeString(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;

    try {
      // Remove 'Z' if present and handle milliseconds
      final cleanTimeStr = timeString.replaceAll('Z', '').split('.')[0];
      final timeParts = cleanTimeStr.split(':');

      if (timeParts.length >= 1) {
        return int.parse(timeParts[0]);
      }
    } catch (e) {
      print('Error extracting hour from time: $e');
    }
    return null;
  }

  /// Gets minute from 24-hour time string
  static int? getMinuteFromTimeString(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;

    try {
      // Remove 'Z' if present and handle milliseconds
      final cleanTimeStr = timeString.replaceAll('Z', '').split('.')[0];
      final timeParts = cleanTimeStr.split(':');

      if (timeParts.length >= 2) {
        return int.parse(timeParts[1]);
      }
    } catch (e) {
      print('Error extracting minute from time: $e');
    }
    return null;
  }

  /// Formats time for display in event containers
  /// Returns formatted time string or fallback message
  static String formatEventTime(Datum event) {
    if (event.isAllDay == true) {
      return 'All Day';
    }

    if (event.eventTime != null && event.eventTime!.isNotEmpty) {
      return format24HourTo12Hour(event.eventTime!);
    }

    return 'Time not set';
  }

  /// Checks if an event falls within a specific hour slot
  /// Used for positioning events in time slots
  static bool isEventInHourSlot(Datum event, int hourSlot) {
    final eventHour = getHourFromTimeString(event.eventTime);
    return eventHour != null && eventHour == hourSlot;
  }

  /// Checks if a given time string falls within a specific hour slot
  /// Used for positioning events/reminders in time slots
  static bool isTimeInHourSlot(String? timeString, int hourSlot) {
    if (timeString == null || timeString.isEmpty) return false;

    final hour = getHourFromTimeString(timeString);
    return hour != null && hour == hourSlot;
  }

  /// Compares two 24-hour time strings.
  /// Returns a negative integer if timeA is before timeB,
  /// a positive integer if timeA is after timeB,
  /// and zero if they are the same.
  static int compareTimes(String? timeA, String? timeB) {
    if (timeA == null && timeB == null) {
      return 0;
    }
    if (timeA == null) {
      return -1; // Null time comes first
    }
    if (timeB == null) {
      return 1; // Null time comes first
    }

    try {
      // Parse hours and minutes from the time strings
      final partsA = timeA.split(':').map(int.parse).toList();
      final partsB = timeB.split(':').map(int.parse).toList();

      // Compare hours first
      if (partsA[0] != partsB[0]) {
        return partsA[0].compareTo(partsB[0]);
      }

      // Then compare minutes
      if (partsA.length > 1 && partsB.length > 1) {
        return partsA[1].compareTo(partsB[1]);
      }
    } catch (e) {
      print('Error comparing times: $e');
    }

    // Fallback to string comparison if parsing fails
    return timeA.compareTo(timeB);
  }
}
