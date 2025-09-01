// To parse this JSON data, do
//
//     final createReminderRequestModel = createReminderRequestModelFromJson(jsonString);

import 'dart:convert';

CreateReminderRequestModel createReminderRequestModelFromJson(String str) =>
    CreateReminderRequestModel.fromJson(json.decode(str));

String createReminderRequestModelToJson(CreateReminderRequestModel data) =>
    json.encode(data.toJson());

class CreateReminderRequestModel {
  String? deviceId;
  String? title;
  String? type;
  String? time;
  bool? repeat;
  String? daysOfWeek;
  String? date;
  String? endDate;
  String? notes;

  CreateReminderRequestModel({
    this.deviceId,
    this.title,
    this.type,
    this.time,
    this.repeat,
    this.daysOfWeek,
    this.date,
    this.endDate,
    this.notes,
  });

  factory CreateReminderRequestModel.fromJson(Map<String, dynamic> json) =>
      CreateReminderRequestModel(
        deviceId: json["device_id"],
        title: json["title"],
        type: json["type"],
        time: json["time"],
        repeat: json["repeat"],
        daysOfWeek: json["days_of_week"],
        date: json["date"],
        endDate: json["end_date"],
        notes: json["notes"],
      );

  Map<String, dynamic> toJson() => {
        "device_id": deviceId,
        "title": title,
        "type": type,
        "time": time,
        "repeat": repeat,
        "days_of_week": daysOfWeek,
        "date": date,
        "end_date": endDate,
        "notes": notes,
      };
}
