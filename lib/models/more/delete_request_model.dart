class DeleteAccountRequestModel {
  final String deviceId;

  DeleteAccountRequestModel({
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      "device_id": deviceId,
    };
  }
}

class DeleteAccountResponseModel {
  final bool success;
  final String message;

  DeleteAccountResponseModel({
    required this.success,
    required this.message,
  });

  factory DeleteAccountResponseModel.fromJson(Map<String, dynamic> json) {
    return DeleteAccountResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
