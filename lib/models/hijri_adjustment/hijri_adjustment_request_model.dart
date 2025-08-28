// hijri_adjustment_request_model.dart
class HijriAdjustmentRequestModel {
  final int offset;
  final LocationData location;
  final double radius;
  final String name;

  HijriAdjustmentRequestModel({
    required this.offset,
    required this.location,
    this.radius = 0,
    this.name = "",
  });

  Map<String, dynamic> toJson() {
    return {
      'offset': offset,
      'location': location.toJson(),
      'radius': radius,
      'name': name,
    };
  }
}

class LocationData {
  final String type;
  final List<double> coordinates;
  final String name;
  final String city;
  final String country;

  LocationData({
    required this.city,
    required this.name,
    this.type = "Point",
    required this.country,
    required this.coordinates,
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
}
