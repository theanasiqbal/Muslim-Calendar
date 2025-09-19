// hijri_adjustment_request_model.dart
class HijriAdjustmentRequestModel {
  final String deviceId;
  final String osVersion;
  final String appVersion;
  final String fcmId;
  final LocationData location;

  HijriAdjustmentRequestModel({
    required this.deviceId,
    required this.osVersion,
    required this.appVersion,
    required this.fcmId,
    required this.location,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      "os_version": osVersion,
      "app_version": appVersion,
      'fcm_id': fcmId,
      'location': location.toJson(),
    };
  }
}

class LocationData {
  // final String city;
  // final String name;
  // final String type;
  // final String country;
  final List<double> coordinates;

  LocationData({
    // required this.city,
    // required this.name,
    // this.type = "Point",
    // required this.country,
    required this.coordinates,
  });

  Map<String, dynamic> toJson() {
    return {
      // 'city': city,
      // 'name': name,
      // 'type': type,
      // 'country': country,
      'coordinates': coordinates,
    };
  }
}
