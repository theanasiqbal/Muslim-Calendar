class UpdateProfileRequest {
  final String name;
  final String deviceId;
  final dynamic avatar; // base64 or multipart depending on backend

  UpdateProfileRequest({
    required this.name,
    required this.deviceId,
    this.avatar,
  });

  Map<String, dynamic> toJson() => {
        "name": name,
        "device_id": deviceId,
        "avatar": avatar ?? {},
      };
}

class UpdateProfileResponse {
  final dynamic data;
  final dynamic error;
  final String message;
  final int statusCode;

  UpdateProfileResponse({
    this.data,
    this.error,
    required this.message,
    required this.statusCode,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) =>
      UpdateProfileResponse(
        data: json["data"],
        error: json["error"],
        message: json["message"],
        statusCode: json["statusCode"],
      );
}
