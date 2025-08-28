// To parse this JSON data, do
//
//     final logOutResponseModel = logOutResponseModelFromJson(jsonString);

import 'dart:convert';

LogOutResponseModel logOutResponseModelFromJson(String str) => LogOutResponseModel.fromJson(json.decode(str));

String logOutResponseModelToJson(LogOutResponseModel data) => json.encode(data.toJson());

class LogOutResponseModel {
  dynamic data;
  dynamic error;
  String message;
  int statusCode;

  LogOutResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory LogOutResponseModel.fromJson(Map<String, dynamic> json) => LogOutResponseModel(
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
