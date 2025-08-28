// To parse this JSON data, do
//
//     final verifyOtpRequestModel = verifyOtpRequestModelFromJson(jsonString);

import 'dart:convert';

VerifyOtpRequestModel verifyOtpRequestModelFromJson(String str) => VerifyOtpRequestModel.fromJson(json.decode(str));

String verifyOtpRequestModelToJson(VerifyOtpRequestModel data) => json.encode(data.toJson());

class VerifyOtpRequestModel {
  Otp otp;
  DeviceDetails deviceDetails;

  VerifyOtpRequestModel({
    required this.otp,
    required this.deviceDetails,
  });

  factory VerifyOtpRequestModel.fromJson(Map<String, dynamic> json) => VerifyOtpRequestModel(
    otp: Otp.fromJson(json["otp"]),
    deviceDetails: DeviceDetails.fromJson(json["device_details"]),
  );

  Map<String, dynamic> toJson() => {
    "otp": otp.toJson(),
    "device_details": deviceDetails.toJson(),
  };
}

class DeviceDetails {
  String? os;
  String deviceId;

  DeviceDetails({
    this.os,
    required this.deviceId,
  });

  factory DeviceDetails.fromJson(Map<String, dynamic> json) => DeviceDetails(
    os: json["os"],
    deviceId: json["device_id"],
  );

  Map<String, dynamic> toJson() => {
    "os": os,
    "device_id": deviceId,
  };
}

class Otp {
  String email;
  String code;

  Otp({
    required this.email,
    required this.code,
  });

  factory Otp.fromJson(Map<String, dynamic> json) => Otp(
    email: json["email"],
    code: json["code"],
  );

  Map<String, dynamic> toJson() => {
    "email": email,
    "code": code,
  };
}
