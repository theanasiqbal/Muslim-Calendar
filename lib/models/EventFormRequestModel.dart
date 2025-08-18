import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventFormRequestModel {
  String title = '';
  String type = 'Reminder';
  String eventTypeBs = 'Event Type Bs';
  String repeatBs = 'Never';
  String alertBs = 'At event time';
  String clientOption = 'Client Option';
  String closureOption = 'Closure Option';
  DateTime? clientDate;
  TimeOfDay? eventTime;
  String player = 'Player';
  String location = '';
  String fasting = 'Fasting';
  String repeat = 'Never';
  bool isAllDay = false;
  String spatialPractice = 'Spatial Practice';
  DateTime? startDate;
  String findRunning = 'Find Running';
  String include = 'Include';
  String personal = 'Personal';
  String alert = 'At event time';
  String burnside = "Burnside #1's Single";
  String other = 'Other';
  String tag = '';
  String custom = 'Custom';
  String notes = '';

  Map<String, dynamic> toJson() => {
    'title': title,
    'type': type,
    'eventTypeBs': eventTypeBs,
    'repeatBs': repeatBs,
    'alertBs': alertBs,
    'clientOption': clientOption,
    'closureOption': closureOption,
    'clientDate': clientDate?.toIso8601String(),
    'eventTime': eventTime?.format(DateFormat.jm() as BuildContext),
    'player': player,
    'location': location,
    'fasting': fasting,
    'repeat': repeat,
    'isAllDay': isAllDay,
    'spatialPractice': spatialPractice,
    'startDate': startDate?.toIso8601String(),
    'findRunning': findRunning,
    'include': include,
    'personal': personal,
    'alert': alert,
    'burnside': burnside,
    'other': other,
    'tag': tag,
    'custom': custom,
    'notes': notes,
  };
}