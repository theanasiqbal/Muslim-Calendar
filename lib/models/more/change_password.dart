class ChangePasswordRequestModel {
  final String oldPassword;
  final String newPassword;
  final String deviceId;

  ChangePasswordRequestModel({
    required this.oldPassword,
    required this.newPassword,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      "old_password": oldPassword,
      "new_password": newPassword,
      "device_id": deviceId,
    };
  }
}

class ChangePasswordResponseModel {
  final bool success;
  final String message;

  ChangePasswordResponseModel({
    required this.success,
    required this.message,
  });

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ChangePasswordResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
