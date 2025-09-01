// To parse this JSON data, do
//
//     final resetPasswordRequestModel = resetPasswordRequestModelFromJson(jsonString);

import 'dart:convert';

ResetPasswordRequestModel resetPasswordRequestModelFromJson(String str) => ResetPasswordRequestModel.fromJson(json.decode(str));

String resetPasswordRequestModelToJson(ResetPasswordRequestModel data) => json.encode(data.toJson());

class ResetPasswordRequestModel {
  String otp;
  String email;
  String deviceId;
  String password;

  ResetPasswordRequestModel({
    required this.otp,
    required this.email,
    required this.deviceId,
    required this.password,
  });

  factory ResetPasswordRequestModel.fromJson(Map<String, dynamic> json) => ResetPasswordRequestModel(
    otp: json["otp"],
    email: json["email"],
    deviceId: json["device_id"],
    password: json["password"],
  );

  Map<String, dynamic> toJson() => {
    "otp": otp,
    "email": email,
    "device_id": deviceId,
    "password": password,
  };
}
