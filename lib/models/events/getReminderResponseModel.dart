// To parse this JSON data, do
//
//     final getReminderResponseModel = getReminderResponseModelFromJson(jsonString);

import 'dart:convert';

GetReminderResponseModel getReminderResponseModelFromJson(String str) =>
    GetReminderResponseModel.fromJson(json.decode(str));

String getReminderResponseModelToJson(GetReminderResponseModel data) =>
    json.encode(data.toJson());

class GetReminderResponseModel {
  List<DatumForRemainders>? data;
  String? error;
  String? message;
  int? statusCode;

  GetReminderResponseModel({
    this.data,
    this.error,
    this.message,
    this.statusCode,
  });

  factory GetReminderResponseModel.fromJson(Map<String, dynamic> json) =>
      GetReminderResponseModel(
        data: json["data"] == null
            ? []
            : List<DatumForRemainders>.from(
                json["data"]!.map((x) => DatumForRemainders.fromJson(x))),
        error: json["error"],
        message: json["message"],
        statusCode: json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "error": error,
        "message": message,
        "statusCode": statusCode,
      };
}

class DatumForRemainders {
  String? id;
  String? title;
  String? daysOfWeek;
  String? type;
  String? time;
  DateTime? date;
  DateTime? endDate;
  bool? repeat;
  String? notes;
  DateTime? createdAt;

  DatumForRemainders({
    this.id,
    this.title,
    this.daysOfWeek,
    this.type,
    this.time,
    this.date,
    this.endDate,
    this.repeat,
    this.notes,
    this.createdAt,
  });

  factory DatumForRemainders.fromJson(Map<String, dynamic> json) =>
      DatumForRemainders(
        id: json["id"],
        title: json["title"],
        daysOfWeek: json["days_of_week"],
        type: json["type"],
        time: json["time"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        repeat: json["repeat"],
        notes: json["notes"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "days_of_week": daysOfWeek,
        "type": type,
        "time": time,
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "end_date":
            "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
        "repeat": repeat,
        "notes": notes,
        "created_at": createdAt?.toIso8601String(),
      };
}
