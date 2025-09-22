// To parse this JSON data, do
//
//     final loginRequestModel = loginRequestModelFromJson(jsonString);

import 'dart:convert';

LoginRequestModel loginRequestModelFromJson(String str) =>
    LoginRequestModel.fromJson(json.decode(str));

String loginRequestModelToJson(LoginRequestModel data) =>
    json.encode(data.toJson());

class LoginRequestModel {
  LoginDetails loginDetails;
  DeviceDetails deviceDetails;

  LoginRequestModel({
    required this.loginDetails,
    required this.deviceDetails,
  });

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) =>
      LoginRequestModel(
        loginDetails: LoginDetails.fromJson(json["login_details"]),
        deviceDetails: DeviceDetails.fromJson(json["device_details"]),
      );

  Map<String, dynamic> toJson() => {
        "login_details": loginDetails.toJson(),
        "device_details": deviceDetails.toJson(),
      };
}

class DeviceDetails {
  String deviceId;
  String fcmId;
  String appVersion;
  String osVersion;

  DeviceDetails({
    required this.deviceId,
    required this.fcmId,
    required this.appVersion,
    required this.osVersion,
  });

  factory DeviceDetails.fromJson(Map<String, dynamic> json) => DeviceDetails(
        deviceId: json["device_id"],
        fcmId: json["fcm_id"],
        appVersion: json["app_version"],
        osVersion: json["os_version"],
      );

  Map<String, dynamic> toJson() => {
        "device_id": deviceId,
        "fcm_id": fcmId,
        "app_version": appVersion,
        "os_version": osVersion,
      };
}

class LoginDetails {
  String email;
  String password;

  LoginDetails({
    required this.email,
    required this.password,
  });

  factory LoginDetails.fromJson(Map<String, dynamic> json) => LoginDetails(
        email: json["email"],
        password: json["password"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "password": password,
      };
}
