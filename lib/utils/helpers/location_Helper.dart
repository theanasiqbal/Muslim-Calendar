import 'dart:developer';
import 'package:country_picker/country_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  /// Get current position (lat/lng)
  static Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        log("❌ Location services disabled");
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        log("❌ Location permission denied");
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      log("❌ Location error: $e");
      return null;
    }
  }

  /// Reverse geocode: Get city name from lat/lng
  static Future<String> getCityFromCoordinates(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        return placemarks.first.locality ?? "Unknown";
      }
    } catch (e) {
      log("❌ City fetch error: $e");
    }
    return "Unknown";
  }

  static Future<String> getCountryFromCoordinates(
      double lat, double lng) async {
    print("🔍 Getting Called with coordinates: $lat, $lng");

    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      print("📍 Placemarks found: ${placemarks.length}");

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;

        print("🔍 Placemark details:");
        print("   Country: ${placemark.country}");
        print("   IsoCountryCode: ${placemark.isoCountryCode}");

        // 1. Direct country name
        if (placemark.country != null &&
            placemark.country!.isNotEmpty &&
            placemark.country! != "Unknown") {
          print("✅ Using direct country: ${placemark.country}");
          return placemark.country!;
        }

        // 2. Fallback: ISO + country_picker (covers all countries globally)
        if (placemark.isoCountryCode != null &&
            placemark.isoCountryCode!.isNotEmpty) {
          final iso = placemark.isoCountryCode!.toUpperCase();

          try {
            final countries = CountryService().getAll();
            final country = countries.firstWhere(
              (c) => c.countryCode.toUpperCase() == iso,
            );
            print("✅ Found via CountryPicker: ${country.name}");
            return country.name;
          } catch (e) {
            print("⚠️ CountryPicker lookup failed for $iso: $e");
          }
        }
      }
    } catch (e) {
      print("❌ Geocoding error: $e");
    }

    // 3. Absolute fallback (only if everything fails)
    print("🌍 Using ultimate fallback → Unknown");
    return "Unknown";
  }
}
