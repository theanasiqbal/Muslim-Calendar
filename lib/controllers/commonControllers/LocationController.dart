import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/helpers/location_Helper.dart';

class LocationController extends GetxController {
  final RxDouble latitude = 0.0.obs;
  final RxDouble longitude = 0.0.obs;
  final RxString cityName = 'Unknown'.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasLocation = false.obs;

  // Initialize location data
  Future<void> initializeLocation() async {
    if (hasLocation.value) return; // Already have location

    isLoading.value = true;

    try {
      // Try to load from local storage first
      await loadLocationFromStorage();

      // If not found in storage, fetch from service
      if (!hasLocation.value) {
        await fetchNewLocation();
      }
    } catch (e) {
      log("Location initialization error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch new location data
  Future<void> fetchNewLocation() async {
    isLoading.value = true;

    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        final city = await LocationService.getCityFromCoordinates(
          position.latitude,
          position.longitude,
        );

        latitude.value = position.latitude;
        longitude.value = position.longitude;
        cityName.value = city;
        hasLocation.value = true;

        // Save to local storage
        await saveLocationToStorage();
      }
    } catch (e) {
      log("Fetch location error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // Save location to local storage
  Future<void> saveLocationToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('latitude', latitude.value);
      await prefs.setDouble('longitude', longitude.value);
      await prefs.setString('cityName', cityName.value);
    } catch (e) {
      log("Save location error: $e");
    }
  }

  // Load location from local storage
  Future<void> loadLocationFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLat = prefs.getDouble('latitude');
      final savedLng = prefs.getDouble('longitude');
      final savedCity = prefs.getString('cityName');

      if (savedLat != null && savedLng != null && savedCity != null) {
        latitude.value = savedLat;
        longitude.value = savedLng;
        cityName.value = savedCity;
        hasLocation.value = true;
      }
    } catch (e) {
      log("Load location error: $e");
    }
  }

  // Clear stored location
  Future<void> clearLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('latitude');
      await prefs.remove('longitude');
      await prefs.remove('cityName');

      latitude.value = 0.0;
      longitude.value = 0.0;
      cityName.value = 'Unknown';
      hasLocation.value = false;
    } catch (e) {
      log("Clear location error: $e");
    }
  }
}
