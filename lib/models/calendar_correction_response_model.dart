class CalendarCorrectionResponseModel {
  final dynamic data;
  final dynamic error;
  final String message;
  final int statusCode;

  CalendarCorrectionResponseModel({
    required this.data,
    required this.error,
    required this.message,
    required this.statusCode,
  });

  factory CalendarCorrectionResponseModel.fromJson(Map<String, dynamic> json) {
    return CalendarCorrectionResponseModel(
      data: json['data'],
      error: json['error'],
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'error': error,
      'message': message,
      'statusCode': statusCode,
    };
  }
}
