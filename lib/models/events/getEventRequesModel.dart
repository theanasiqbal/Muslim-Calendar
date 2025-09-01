// To parse this JSON data, do
//
//     final getEventRequestModel = getEventRequestModelFromJson(jsonString);

import 'dart:convert';

GetEventRequestModel getEventRequestModelFromJson(String str) => GetEventRequestModel.fromJson(json.decode(str));

String getEventRequestModelToJson(GetEventRequestModel data) => json.encode(data.toJson());

class GetEventRequestModel {
  String deviceId;

  GetEventRequestModel({
    required this.deviceId,
  });

  factory GetEventRequestModel.fromJson(Map<String, dynamic> json) => GetEventRequestModel(
    deviceId: json["device_id"],
  );

  Map<String, dynamic> toJson() => {
    "device_id": deviceId,
  };
}
