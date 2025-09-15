import 'dart:convert';

GetEventResponseModel getEventResponseModelFromJson(String str) =>
    GetEventResponseModel.fromJson(json.decode(str));

String getEventResponseModelToJson(GetEventResponseModel data) =>
    json.encode(data.toJson());

class GetEventResponseModel {
  List<Datum> data;
  String? error;
  String? message;
  int statusCode;

  GetEventResponseModel({
    required this.data,
    this.error,
    this.message,
    required this.statusCode,
  });

  factory GetEventResponseModel.fromJson(Map<String, dynamic> json) =>
      GetEventResponseModel(
        data: json["data"] != null
            ? List<Datum>.from(json["data"].map((x) => Datum.fromJson(x)))
            : [],
        error: json["error"],
        message: json["message"],
        statusCode: json["statusCode"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "error": error,
        "message": message,
        "statusCode": statusCode,
      };
}

class Datum {
  String? id;
  String? userId;
  String? eventType;
  String? title;
  String? description;
  LocationForEvents? location;
  String? eventTime;
  DateTime? eventDate;
  String? endRecurring;
  bool isAllDay;
  String? notes;
  DateTime? createdAt;

  Datum({
    this.id,
    this.userId,
    this.eventType,
    this.title,
    this.description,
    this.location,
    this.eventTime,
    this.eventDate,
    this.endRecurring,
    this.isAllDay = false,
    this.notes,
    this.createdAt,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        eventType: json["event_type"],
        title: json["title"],
        description: json["description"],
        location: json["location"] != null
            ? LocationForEvents.fromJson(json["location"])
            : null,
        eventTime: json["event_time"],
        eventDate: json["event_date"] != null
            ? DateTime.tryParse(json["event_date"])
            : null,
        endRecurring: json["end_recurring"],
        isAllDay: json["is_all_day"] ?? false,
        notes: json["notes"],
        createdAt: json["created_at"] != null
            ? DateTime.tryParse(json["created_at"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "event_type": eventType,
        "title": title,
        "description": description,
        "location": location?.toJson(),
        "event_time": eventTime,
        "event_date": eventDate?.toIso8601String(),
        "end_recurring": endRecurring,
        "is_all_day": isAllDay,
        "notes": notes,
        "created_at": createdAt?.toIso8601String(),
      };
}

class LocationForEvents {
  String? city;
  String? name;
  String? type;
  String? country;
  List<double> coordinates;
  dynamic id;

  LocationForEvents({
    this.city,
    this.name,
    this.type,
    this.country,
    this.coordinates = const [],
    this.id,
  });

  factory LocationForEvents.fromJson(Map<String, dynamic> json) =>
      LocationForEvents(
        city: json["city"],
        name: json["name"],
        type: json["type"],
        country: json["country"] == "null" ? null : json["country"],
        coordinates: json["coordinates"] != null
            ? List<double>.from(
                json["coordinates"].map((x) => x?.toDouble() ?? 0.0))
            : [],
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
