import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hijri/hijri_calendar.dart';

class HijriEvent {
  final String id;
  final String title;
  final int day;
  final int month;
  final DateTime? date; // optional Gregorian date if needed
  final String eventType;
  final bool isAllDay;
  final String location;
  final String? description;

  HijriEvent({
    required this.id,
    required this.title,
    required this.day,
    required this.month,
    this.date,
    this.description,
    this.eventType = "Islamic",
    this.isAllDay = true,
    this.location = "Global",
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'day': day,
        'month': month,
        'date': date?.toIso8601String(),
        'eventType': eventType,
        'isAllDay': isAllDay,
        'location': location,
        'description': description,
      };

  factory HijriEvent.fromJson(Map<String, dynamic> json) => HijriEvent(
        id: json['id'] ?? "",
        title: json['title'] ?? json['name'] ?? "Untitled Event",
        day: json['day'] ?? 1,
        month: json['month'] ?? 1,
        date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
        description: json['description'] ?? "",
        eventType: json['eventType'] ?? "islamic",
        isAllDay: json['isAllDay'] ?? true,
        location: json['location'] ?? "Global",
      );
}

class IslamicEventsController extends GetxController {
  final RxList<HijriEvent> events = <HijriEvent>[].obs;
  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    loadEvents();
  }

  void loadEvents() {
    final stored = box.read<List>('hijri_events');
    if (stored != null) {
      events.assignAll(
        stored.map((e) => HijriEvent.fromJson(Map<String, dynamic>.from(e))),
      );
    } else {
      // ✅ Default universal Islamic events
      events.assignAll([
        HijriEvent(id: "1", title: 'Islamic New Year', day: 1, month: 1),
        HijriEvent(id: "2", title: 'Day of Ashura', day: 10, month: 1),
        HijriEvent(id: "4", title: 'Isra and Mi’raj', day: 27, month: 7),
        HijriEvent(id: "5", title: 'Nisf Sha’ban', day: 15, month: 8),
        HijriEvent(id: "6", title: 'Start of Ramadan', day: 1, month: 9),
        HijriEvent(id: "7", title: 'Battle of Badr', day: 17, month: 9),
        HijriEvent(
            id: "8",
            title: 'Laylat al-Qadr (commonly observed)',
            day: 27,
            month: 9),
        HijriEvent(id: "9", title: 'Eid al-Fitr', day: 1, month: 10),
        HijriEvent(
            id: "10",
            title: 'Day of Tarwiyah (Hajj begins)',
            day: 8,
            month: 12),
        HijriEvent(id: "11", title: 'Day of Arafah', day: 9, month: 12),
        HijriEvent(id: "12", title: 'Eid al-Adha', day: 10, month: 12),
      ]);
      saveEvents();
    }
  }

  void saveEvents() {
    box.write('hijri_events', events.map((e) => e.toJson()).toList());
  }

  HijriEvent? getEvent(int hDay, int hMonth) {
    try {
      return events.firstWhere((e) => e.day == hDay && e.month == hMonth);
    } catch (_) {
      return null;
    }
  }

  bool isEventDay(int hDay, int hMonth) {
    return getEvent(hDay, hMonth) != null;
  }
}
