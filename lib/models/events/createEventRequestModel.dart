// To parse this JSON data, do
//
//     final createEventRequestModel = createEventRequestModelFromJson(jsonString);

import 'dart:convert';

CreateEventRequestModel createEventRequestModelFromJson(String str) =>
    CreateEventRequestModel.fromJson(json.decode(str));

String createEventRequestModelToJson(CreateEventRequestModel data) =>
    json.encode(data.toJson());

class CreateEventRequestModel {
  String? deviceId;
  String? title;
  bool? isAllDay;
  String? description;
  Location? location;
  String? daysOfWeek;
  String? alert;
  String? tags;
  String? eventType;
  String? startDate;
  String? endDate;
  String? eventTime;
  String? eventDate;
  String? endRecurring;
  String? notes;

  CreateEventRequestModel({
    this.deviceId,
    this.title,
    this.isAllDay,
    this.description,
    this.location,
    this.daysOfWeek,
    this.alert,
    this.tags,
    this.eventType,
    this.startDate,
    this.endDate,
    this.eventTime,
    this.eventDate,
    this.endRecurring,
    this.notes,
  });

  factory CreateEventRequestModel.fromJson(Map<String, dynamic> json) =>
      CreateEventRequestModel(
        deviceId: json["device_id"],
        title: json["title"],
        isAllDay: json["is_all_day"],
        description: json["description"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        daysOfWeek: json["days_of_week"],
        alert: json["alert"],
        tags: json["tags"],
        eventType: json["event_type"],
        startDate: json["start_date"],
        endDate: json["end_date"],
        eventTime: json["event_time"],
        eventDate: json["event_date"],
        endRecurring: json["end_recurring"],
        notes: json["notes"],
      );

  Map<String, dynamic> toJson() => {
        "device_id": deviceId,
        "title": title,
        "is_all_day": isAllDay,
        "description": description,
        "location": location?.toJson(),
        "days_of_week": daysOfWeek,
        "alert": alert,
        "tags": tags,
        "event_type": eventType,
        "start_date": startDate,
        "end_date": endDate,
        "event_time": eventTime,
        "event_date": eventDate,
        "end_recurring": endRecurring,
        "notes": notes,
      };
}

class Location {
  int? id;
  String? type;
  List<double>? coordinates;
  String? name;
  String? city;
  String? country;

  Location({
    this.id,
    this.type,
    this.coordinates,
    this.name,
    this.city,
    this.country,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        id: json["id"],
        type: json["type"],
        coordinates: json["coordinates"] == null
            ? []
            : List<double>.from(json["coordinates"]!.map((x) => x?.toDouble())),
        name: json["name"],
        city: json["city"],
        country: json["country"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "coordinates": coordinates == null
            ? []
            : List<dynamic>.from(coordinates!.map((x) => x)),
        "name": name,
        "city": city,
        "country": country,
      };
}
