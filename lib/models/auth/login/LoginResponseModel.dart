// To parse this JSON data, do
//
//     final loginResponseModel = loginResponseModelFromJson(jsonString);

import 'dart:convert';

LoginResponseModel loginResponseModelFromJson(String str) =>
    LoginResponseModel.fromJson(json.decode(str));

String loginResponseModelToJson(LoginResponseModel data) =>
    json.encode(data.toJson());

class LoginResponseModel {
  Data data;
  dynamic error;
  String message;
  int statusCode;

  LoginResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        data: Data.fromJson(json["data"]),
        error: json["error"],
        message: json["message"],
        statusCode: json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
        "data": data.toJson(),
        "error": error,
        "message": message,
        "statusCode": statusCode,
      };
}

class Data {
  User user;
  String accessToken;
  String refreshToken;

  Data({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        user: User.fromJson(json["user"]),
        accessToken: json["access_token"],
        refreshToken: json["refresh_token"],
      );

  Map<String, dynamic> toJson() => {
        "user": user.toJson(),
        "access_token": accessToken,
        "refresh_token": refreshToken,
      };
}

class User {
  String id;
  String email;
  String name;
  dynamic avatar;
  bool isEmailVerified;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.avatar,
    required this.isEmailVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        email: json["email"],
        name: json["name"],
        avatar: json["avatar"],
        isEmailVerified: json["is_email_verified"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "name": name,
        "avatar": avatar,
        "is_email_verified": isEmailVerified,
      };
}
