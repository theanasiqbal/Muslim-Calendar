// To parse this JSON data, do
//
//     final createEventRequestModel = createEventRequestModelFromJson(jsonString);

import 'dart:convert';

CreateEventRequestModel createEventRequestModelFromJson(String str) => CreateEventRequestModel.fromJson(json.decode(str));

String createEventRequestModelToJson(CreateEventRequestModel data) => json.encode(data.toJson());

class CreateEventRequestModel {
  String title;
  String endTime;
  bool isAllDay;
  String description;
  Location location;
  String daysOfWeek;
  String alert;
  String tags;
  String eventType;
  String startTime;
  String eventDate;
  String eventTime;
  String endRecurring;
  String notes;
  String deviceId;

  CreateEventRequestModel({
    required this.title,
    required this.endTime,
    required this.isAllDay,
    required this.description,
    required this.location,
    required this.daysOfWeek,
    required this.alert,
    required this.tags,
    required this.eventType,
    required this.startTime,
    required this.eventDate,
    required this.eventTime,
    required this.endRecurring,
    required this.notes,
    required this.deviceId,
  });

  factory CreateEventRequestModel.fromJson(Map<String, dynamic> json) => CreateEventRequestModel(
    title: json["title"],
    endTime: json["end_time"],
    isAllDay: json["is_all_day"],
    description: json["description"],
    location: Location.fromJson(json["location"]),
    daysOfWeek: json["days_of_week"],
    alert: json["alert"],
    tags: json["tags"],
    eventType: json["event_type"],
    startTime: json["start_time"],
    eventDate: json["event_date"],
    eventTime: json["event_time"],
    endRecurring: json["end_recurring"],
    notes: json["notes"],
    deviceId: json["device_id"],
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "end_time": endTime,
    "is_all_day": isAllDay,
    "description": description,
    "location": location.toJson(),
    "days_of_week": daysOfWeek,
    "alert": alert,
    "tags": tags,
    "event_type": eventType,
    "start_time": startTime,
    "event_date": eventDate,
    "event_time": eventTime,
    "end_recurring": endRecurring,
    "notes": notes,
    "device_id": deviceId,
  };
}

class Location {
  int id;
  String type;
  List<double> coordinates;
  String name;
  String city;
  String country;

  Location({
    required this.id,
    required this.type,
    required this.coordinates,
    required this.name,
    required this.city,
    required this.country,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    id: json["id"],
    type: json["type"],
    coordinates: List<double>.from(json["coordinates"].map((x) => x?.toDouble())),
    name: json["name"],
    city: json["city"],
    country: json["country"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "coordinates": List<dynamic>.from(coordinates.map((x) => x)),
    "name": name,
    "city": city,
    "country": country,
  };
}
