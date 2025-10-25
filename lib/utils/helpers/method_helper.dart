import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class MethodService {
  final String apiUrl = 'https://api.aladhan.com/v1/methods';

  /// Haversine formula to calculate distance between two coordinates in km
  double _distanceInKm(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371; // Earth radius in km
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * pi / 180;

  /// Fetch all calculation methods from Aladhan API
  Future<List<Map<String, dynamic>>> fetchMethods() async {
    final url = Uri.parse(apiUrl);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'] as Map<String, dynamic>;

      return data.values.map((method) {
        final location = method['location'] ?? {};
        return {
          'id': method['id'],
          'name': method['name'],
          'latitude': location['latitude'],
          'longitude': location['longitude'],
        };
      }).toList();
    } else {
      throw Exception('Failed to load calculation methods');
    }
  }

  /// Returns the ID of the nearest convention based on user's location
  Future<String> getNearestMethodId(double userLat, double userLng) async {
    try {
      final methods = await fetchMethods();
      String nearestId = "1"; // default fallback
      double minDistance = double.infinity;

      for (var method in methods) {
        if (method['latitude'] != null && method['longitude'] != null) {
          final lat = method['latitude'] as double;
          final lng = method['longitude'] as double;
          final dist = _distanceInKm(userLat, userLng, lat, lng);

          if (dist < minDistance) {
            minDistance = dist;
            nearestId = method['id'].toString();
          }
        }
      }

      return nearestId;
    } catch (e) {
      print('Error fetching methods: $e');
      return "1";
    }
  }
}
