// To parse this JSON data, do
//
//     final getReminderResponseModel = getReminderResponseModelFromJson(jsonString);

import 'dart:convert';

GetReminderResponseModel getReminderResponseModelFromJson(String str) => GetReminderResponseModel.fromJson(json.decode(str));

String getReminderResponseModelToJson(GetReminderResponseModel data) => json.encode(data.toJson());

class GetReminderResponseModel {
  String data;
  String error;
  String message;
  int statusCode;

  GetReminderResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory GetReminderResponseModel.fromJson(Map<String, dynamic> json) => GetReminderResponseModel(
    data: json["data"],
    error: json["error"],
    message: json["message"],
    statusCode: json["statusCode"],
  );

  Map<String, dynamic> toJson() => {
    "data": data,
    "error": error,
    "message": message,
    "statusCode": statusCode,
  };
}
