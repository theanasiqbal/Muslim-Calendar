// hijri_adjustment_response_model.dart
class HijriAdjustmentResponseModel {
  final HijriData data;
  final String? error;
  final String message;
  final int statusCode;

  HijriAdjustmentResponseModel({
    required this.data,
    this.error,
    required this.message,
    required this.statusCode,
  });

  factory HijriAdjustmentResponseModel.fromJson(Map<String, dynamic> json) {
    return HijriAdjustmentResponseModel(
      data: HijriData.fromJson(json['data']),
      error: json['error'],
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }
}

class HijriData {
  final int offset;
  final bool defaultValue;

  HijriData({
    required this.offset,
    required this.defaultValue,
  });

  factory HijriData.fromJson(Map<String, dynamic> json) {
    return HijriData(
      offset: json['offset'],
      defaultValue: json['default'],
    );
  }
}
