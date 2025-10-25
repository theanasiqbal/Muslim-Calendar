class RegisterRequestModel {
  UserDetails userDetails;
  DeviceDetails deviceDetails;

  RegisterRequestModel({
    required this.userDetails,
    required this.deviceDetails,
  });

  factory RegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      RegisterRequestModel(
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

class UserDetails {
  String email;
  String name;
  String password;
  double latitude;
  double longitude;
  String language;
  String schoolOfThought;
  String country;

  UserDetails({
    required this.email,
    required this.name,
    required this.password,
    required this.latitude,
    required this.longitude,
    required this.language,
    required this.schoolOfThought,
    required this.country,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
        email: json["email"],
        name: json["name"],
        password: json["password"],
        latitude: (json["latitude"] ?? 0).toDouble(),
        longitude: (json["longitude"] ?? 0).toDouble(),
        language: json["language"] ?? "",
        schoolOfThought: json["school_of_thought"] ?? "",
        country: json["country"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "name": name,
        "password": password,
        "latitude": latitude,
        "longitude": longitude,
        "language": language,
        "school_of_thought": schoolOfThought,
        "country": country,
      };
}
