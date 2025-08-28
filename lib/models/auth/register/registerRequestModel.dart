// To parse this JSON data, do
//
//     final registerRequestModel = registerRequestModelFromJson(jsonString);

import 'dart:convert';

RegisterRequestModel registerRequestModelFromJson(String str) => RegisterRequestModel.fromJson(json.decode(str));

String registerRequestModelToJson(RegisterRequestModel data) => json.encode(data.toJson());

class RegisterRequestModel {
  UserDetails userDetails;
  DeviceDetails deviceDetails;

  RegisterRequestModel({
    required this.userDetails,
    required this.deviceDetails,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) => RegisterRequestModel(
    userDetails: UserDetails.fromJson(json["user_details"]),
    deviceDetails: DeviceDetails.fromJson(json["device_details"]),
  );

  Map<String, dynamic> toJson() => {
    "user_details": userDetails.toJson(),
    "device_details": deviceDetails.toJson(),
  };
}

class DeviceDetails {
  String deviceId;
  String fcmId;

  DeviceDetails({
    required this.deviceId,
    required this.fcmId,
  });

  factory DeviceDetails.fromJson(Map<String, dynamic> json) => DeviceDetails(
    deviceId: json["device_id"],
    fcmId: json["fcm_id"],
  );

  Map<String, dynamic> toJson() => {
    "device_id": deviceId,
    "fcm_id": fcmId,
  };
}

class UserDetails {
  String email;
  String name;
  String password;

  UserDetails({
    required this.email,
    required this.name,
    required this.password,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
    email: json["email"],
    name: json["name"],
    password: json["password"],
  );

  Map<String, dynamic> toJson() => {
    "email": email,
    "name": name,
    "password": password,
  };
}
