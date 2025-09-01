// To parse this JSON data, do
//
//     final getEventResponseModel = getEventResponseModelFromJson(jsonString);

import 'dart:convert';

GetEventResponseModel getEventResponseModelFromJson(String str) => GetEventResponseModel.fromJson(json.decode(str));

String getEventResponseModelToJson(GetEventResponseModel data) => json.encode(data.toJson());

class GetEventResponseModel {
  List<Datum> data;
  String error;
  String message;
  int statusCode;

  GetEventResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory GetEventResponseModel.fromJson(Map<String, dynamic> json) => GetEventResponseModel(
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    error: json["error"],
    message: json["message"],
    statusCode: json["statusCode"],
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "error": error,
    "message": message,
    "statusCode": statusCode,
  };
}

class Datum {
  String id;
  String userId;
  String eventType;
  String title;
  String description;
  Location location;
  String startTime;
  DateTime eventDate;
  String endTime;
  bool isAllDay;
  String notes;
  DateTime createdAt;

  Datum({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.title,
    required this.description,
    required this.location,
    required this.startTime,
    required this.eventDate,
    required this.endTime,
    required this.isAllDay,
    required this.notes,
    required this.createdAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    userId: json["user_id"],
    eventType: json["event_type"],
    title: json["title"],
    description: json["description"],
    location: Location.fromJson(json["location"]),
    startTime: json["start_time"],
    eventDate: DateTime.parse(json["event_date"]),
    endTime: json["end_time"],
    isAllDay: json["is_all_day"],
    notes: json["notes"],
    createdAt: DateTime.parse(json["created_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "event_type": eventType,
    "title": title,
    "description": description,
    "location": location.toJson(),
    "start_time": startTime,
    "event_date": eventDate.toIso8601String(),
    "end_time": endTime,
    "is_all_day": isAllDay,
    "notes": notes,
    "created_at": createdAt.toIso8601String(),
  };
}

class Location {
  String city;
  String name;
  String type;
  String country;
  List<double> coordinates;
  dynamic id;

  Location({
    required this.city,
    required this.name,
    required this.type,
    required this.country,
    required this.coordinates,
    required this.id,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    city: json["city"],
    name: json["name"],
    type: json["type"],
    country: json["country"],
    coordinates: List<double>.from(json["coordinates"].map((x) => x?.toDouble())),
    id: json["id"],
  );

  Map<String, dynamic> toJson() => {
    "city": city,
    "name": name,
    "type": type,
    "country": country,
    "coordinates": List<dynamic>.from(coordinates.map((x) => x)),
    "id": id,
  };
}
