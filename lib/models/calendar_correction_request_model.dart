class CalendarCorrectionRequestModel {
  final String deviceId;
  final String? fcmId;
  final int offset;
  final LocationData location;
  final int radius;
  final String name;
  final String country;

  CalendarCorrectionRequestModel({
    required this.deviceId,
    this.fcmId,
    required this.offset,
    required this.location,
    required this.radius,
    required this.name,
    required this.country,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'device_id': deviceId, // Changed from deviceId to device_id to match API
      'offset': offset,
      'location': location.toJson(),
      'radius': radius,
      'name': name,
      'country': country
    };

    // Add fcmId if available
    if (fcmId != null && fcmId!.isNotEmpty) {
      json['fcm_id'] = fcmId;
    }

    return json;
  }

  factory CalendarCorrectionRequestModel.fromJson(Map<String, dynamic> json) {
    return CalendarCorrectionRequestModel(
        deviceId: json['device_id'],
        fcmId: json['fcm_id'],
        offset: json['offset'],
        location: LocationData.fromJson(json['location']),
        radius: json['radius'],
        name: json['name'],
        country: json['country']);
  }
}

class LocationData {
  final String type;
  final List<double> coordinates;
  final String name;
  final String city;
  final String country;

  LocationData({
    required this.type,
    required this.coordinates,
    required this.name,
    required this.city,
    required this.country,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
      'name': name,
      'city': city,
      'country': country,
    };
  }

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      type: json['type'],
      coordinates: List<double>.from(json['coordinates']),
      name: json['name'],
      city: json['city'],
      country: json['country'],
    );
  }
}
