// controllers/islamic_events_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hijri/hijri_calendar.dart';

class HijriEvent {
  final String name;
  final int day;
  final int month; // Hijri month number (1 = Muharram, ... 12 = Dhul-Hijjah)

  HijriEvent({
    required this.name,
    required this.day,
    required this.month,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'day': day,
        'month': month,
      };

  factory HijriEvent.fromJson(Map<String, dynamic> json) => HijriEvent(
        name: json['name'],
        day: json['day'],
        month: json['month'],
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
      // ✅ Default universal events (expanded)
      events.assignAll([
        HijriEvent(name: 'Islamic New Year', day: 1, month: 1),
        HijriEvent(name: 'Day of Ashura', day: 10, month: 1),
        HijriEvent(name: 'Mawlid an-Nabi', day: 12, month: 3),
        HijriEvent(name: 'Isra and Mi’raj', day: 27, month: 7),
        HijriEvent(name: 'Nisf Sha’ban', day: 15, month: 8),
        HijriEvent(name: 'Start of Ramadan', day: 1, month: 9),
        HijriEvent(name: 'Battle of Badr', day: 17, month: 9),
        HijriEvent(
            name: 'Laylat al-Qadr (commonly observed)', day: 27, month: 9),
        HijriEvent(name: 'Eid al-Fitr', day: 1, month: 10),
        HijriEvent(name: 'Day of Tarwiyah (Hajj begins)', day: 8, month: 12),
        HijriEvent(name: 'Day of Arafah', day: 9, month: 12),
        HijriEvent(name: 'Eid al-Adha', day: 10, month: 12),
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
