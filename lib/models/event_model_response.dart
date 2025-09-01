// models/eventModel.dart
class Event {
  final String title;
  final String? time;
  final String? location;
  final DateTime date;
  final String eventType;
  final bool isAllDay;
  final String? description;
  final String? id;

  Event({
    required this.title,
    this.time,
    this.location,
    required this.date,
    required this.eventType,
    this.isAllDay = false,
    this.description,
    this.id,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'time': time,
      'location': location,
      'date': date.toIso8601String(),
      'eventType': eventType,
      'isAllDay': isAllDay,
      'description': description,
      'id': id,
    };
  }

  // Create from JSON
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      title: json['title'],
      time: json['time'],
      location: json['location'],
      date: DateTime.parse(json['date']),
      eventType: json['eventType'],
      isAllDay: json['isAllDay'] ?? false,
      description: json['description'],
      id: json['id'],
    );
  }

  // Copy with method for easy updates
  Event copyWith({
    String? title,
    String? time,
    String? location,
    DateTime? date,
    String? eventType,
    bool? isAllDay,
    String? description,
    String? id,
  }) {
    return Event(
      title: title ?? this.title,
      time: time ?? this.time,
      location: location ?? this.location,
      date: date ?? this.date,
      eventType: eventType ?? this.eventType,
      isAllDay: isAllDay ?? this.isAllDay,
      description: description ?? this.description,
      id: id ?? this.id,
    );
  }
}

class EventsDataService {
  // Sample events data - you can replace this with actual data source
  static List<Event> getSampleEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      Event(
        title: 'Recite Surah Mulk',
        time: '7:30 PM',
        location: 'Anywhere',
        date: today,
        eventType: 'you',
        isAllDay: false,
      ),
      Event(
        title: 'Kids new session',
        time: '5:30 PM - 6:30 PM',
        location: 'Online',
        date: today,
        eventType: 'noor',
        isAllDay: false,
      ),
      Event(
        title: 'Checkup Dad',
        time: '1:00 PM - 2:00 PM',
        location: 'Srinagar',
        date: today,
        eventType: 'family',
        isAllDay: false,
      ),
      Event(
        title: 'Checkup Dad',
        time: '2:30 PM - 3:30 PM',
        location: 'Srinagar',
        date: today.add(const Duration(days: 1)),
        eventType: 'family',
        isAllDay: false,
      ),
      Event(
        title: 'Muharram',
        date: today,
        eventType: 'islamic',
        isAllDay: true,
        location: 'Islamic Calendar',
      ),
      Event(
        title: 'Fasting Day',
        date: today.add(const Duration(days: 2)),
        eventType: 'islamic',
        isAllDay: true,
      ),
      Event(
        title: 'Family Gathering',
        date: today.add(const Duration(days: 3)),
        eventType: 'family',
        isAllDay: true,
        location: 'Home',
      ),
      Event(
        title: 'Morning Prayer',
        time: '5:30 AM',
        date: today.add(const Duration(days: 1)),
        eventType: 'you',
        isAllDay: false,
      ),
      Event(
        title: 'Quran Study',
        time: '8:00 PM - 9:00 PM',
        date: today.add(const Duration(days: 4)),
        eventType: 'noor',
        isAllDay: false,
        location: 'Mosque',
      ),
    ];
  }

  // You can add methods to fetch from database, API, etc.
  static Future<List<Event>> getEventsFromDatabase() async {
    // Implement database fetching logic
    // For now, return sample events
    return getSampleEvents();
  }

  // Get events for a specific date
  static List<Event> getEventsForDate(List<Event> allEvents, DateTime date) {
    return allEvents
        .where((event) =>
            DateTime(event.date.year, event.date.month, event.date.day) ==
            DateTime(date.year, date.month, date.day))
        .toList();
  }

  // Get events for a date range
  static List<Event> getEventsForDateRange(
      List<Event> allEvents, DateTime startDate, DateTime endDate) {
    return allEvents.where((event) {
      final eventDate =
          DateTime(event.date.year, event.date.month, event.date.day);
      final start = DateTime(startDate.year, startDate.month, startDate.day);
      final end = DateTime(endDate.year, endDate.month, endDate.day);

      return eventDate.isAfter(start.subtract(const Duration(days: 1))) &&
          eventDate.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }
}
