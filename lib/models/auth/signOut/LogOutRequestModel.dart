// To parse this JSON data, do
//
//     final logOutRequestModel = logOutRequestModelFromJson(jsonString);

import 'dart:convert';

LogOutRequestModel logOutRequestModelFromJson(String str) =>
    LogOutRequestModel.fromJson(json.decode(str));

String logOutRequestModelToJson(LogOutRequestModel data) =>
    json.encode(data.toJson());

class LogOutRequestModel {
  String deviceId;

  LogOutRequestModel({
    required this.deviceId,
  });

  factory LogOutRequestModel.fromJson(Map<String, dynamic> json) =>
      LogOutRequestModel(
        deviceId: json["device_id"],
      );

  Map<String, dynamic> toJson() => {
        "device_id": deviceId,
      };
}
