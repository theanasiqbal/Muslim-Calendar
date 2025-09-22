// To parse this JSON data, do
//
//     final forgotPasswordRequestModel = forgotPasswordRequestModelFromJson(jsonString);

import 'dart:convert';

ForgotPasswordRequestModel forgotPasswordRequestModelFromJson(String str) =>
    ForgotPasswordRequestModel.fromJson(json.decode(str));

String forgotPasswordRequestModelToJson(ForgotPasswordRequestModel data) =>
    json.encode(data.toJson());

class ForgotPasswordRequestModel {
  String email;
  String deviceId;

  ForgotPasswordRequestModel({
    required this.email,
    required this.deviceId,
  });

  factory ForgotPasswordRequestModel.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordRequestModel(
        email: json["email"],
        deviceId: json["device_id"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "device_id": deviceId,
      };
}
