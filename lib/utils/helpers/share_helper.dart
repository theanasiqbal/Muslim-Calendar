import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:muslim_calendar/models/events/getEventResponseModel.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static Future<void> shareEvent({
    required Datum event,
    HijriCalendar? hijriDate,
  }) async {
    try {
      // Format the event information
      String eventInfo = _formatEventInfo(event, hijriDate);

      // Share the formatted event information
      await Share.share(
        eventInfo,
        subject: 'Event: ${event.title}',
      );
    } catch (e) {
      print('Error sharing event: $e');
      // You can add error handling here if needed
    }
  }

  static String _formatEventInfo(Datum event, HijriCalendar? hijriDate) {
    StringBuffer eventText = StringBuffer();

    eventText.writeln('📅 *${event.title ?? "Event"}*');
    eventText.writeln('');

    // Date information
    if (event.eventDate != null) {
      String gregorianDate =
          DateFormat('EEEE, MMMM d, yyyy').format(event.eventDate!);
      eventText.writeln('📆 Date: $gregorianDate');

      if (hijriDate != null) {
        eventText.writeln(
            '🌙 Hijri Date: ${hijriDate.hDay} ${hijriDate.getLongMonthName()}, ${hijriDate.hYear} H');
      }
    }

    // Time information
    if (event.isAllDay == true) {
      eventText.writeln('⏰ Time: All Day');
    } else if (event.eventTime != null && event.eventTime!.isNotEmpty) {
      eventText.writeln('⏰ Time: ${event.eventTime}');
    }

    // Event type
    if (event.eventType != null && event.eventType!.isNotEmpty) {
      eventText.writeln('🏷️ Type: ${event.eventType}');
    }

    // Location
    if (event.location?.name != null && event.location!.name!.isNotEmpty) {
      eventText.writeln('📍 Location: ${event.location!.name}');
    }

    // Description
    if (event.description != null && event.description!.isNotEmpty) {
      eventText.writeln('');
      eventText.writeln('📝 Description:');
      eventText.writeln(event.description);
    }

    eventText.writeln('');
    eventText.writeln('Shared via Muslim Calendar App');

    return eventText.toString();
  }
}
