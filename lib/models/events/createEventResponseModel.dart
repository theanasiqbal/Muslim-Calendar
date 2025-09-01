// To parse this JSON data, do
//
//     final createEventResponseModel = createEventResponseModelFromJson(jsonString);

import 'dart:convert';

CreateEventResponseModel createEventResponseModelFromJson(String str) => CreateEventResponseModel.fromJson(json.decode(str));

String createEventResponseModelToJson(CreateEventResponseModel data) => json.encode(data.toJson());

class CreateEventResponseModel {
  dynamic data;
  dynamic error;
  String message;
  int statusCode;

  CreateEventResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory CreateEventResponseModel.fromJson(Map<String, dynamic> json) => CreateEventResponseModel(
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
