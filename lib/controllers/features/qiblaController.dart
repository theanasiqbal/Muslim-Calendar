import 'dart:async';
import 'dart:math' as math;
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../../utils/helpers/location_Helper.dart';
import '../../utils/helpers/user_preference.dart';

class QiblaController extends GetxController {
  final qiblaDirection = RxDouble(0.0);
  final currentHeading = RxDouble(0.0);
  final angleDifference = RxDouble(0.0);
  final isAligned = false.obs;
  final loading = true.obs;

  var position;
  Position? get currentPosition => position;
  final city = ''.obs;

  bool isQiblahLocked = false;
  bool hasVibrated = false;

  StreamSubscription<QiblahDirection>? _qiblahSubscription;

  @override
  void onInit() {
    super.onInit();
    initQibla();
  }

  Future<void> initQibla() async {
    loading.value = true;
    log("🔄 QiblaController.initQibla() started");

    try {
      // Check if we have stored location data
      if (UserPreferencesUtils.hasStoredLocation) {
        log("✅ Using stored location data for Qibla");

        final storedLat = UserPreferencesUtils.latitude;
        final storedLng = UserPreferencesUtils.longitude;
        final storedCity = UserPreferencesUtils.city;

        log("📦 Stored Qibla data - Lat: $storedLat, Lng: $storedLng, City: $storedCity");

        if (storedLat != null && storedLng != null) {
          // Create a mock position object from stored data
          position = Position(
            latitude: storedLat,
            longitude: storedLng,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );

          city.value = storedCity ?? "Unknown";

          log("🎯 Calculating Qibla direction from stored location");
          final targetDirection =
              _calculateQiblaDirection(storedLat, storedLng);
          _setupQiblahStream(targetDirection);
          return;
        } else {
          log("⚠️ Stored Qibla data is incomplete, falling back to fresh location");
        }
      } else {
        log("📭 No stored location data found for Qibla, fetching fresh location");
      }

      // Fallback: Get fresh location data if stored data is unavailable
      log("📍 Fetching fresh location data for Qibla...");
      position = await LocationService.getCurrentPosition();

      if (position == null) {
        log("❌ Failed to get current position for Qibla");
        loading.value = false;
        return;
      }

      log("📍 Fresh Qibla position obtained - Lat: ${position.latitude}, Lng: ${position.longitude}");

      log("🏙️ Fetching city name for Qibla...");
      city.value = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      log("✅ Qibla city obtained: ${city.value}");

      log("🧭 Calculating Qibla direction from fresh location");
      final targetDirection =
          _calculateQiblaDirection(position.latitude, position.longitude);
      _setupQiblahStream(targetDirection);
    } catch (e) {
      log("❌ Qibla Init Error: $e");
    } finally {
      loading.value = false;
      log("🏁 QiblaController.initQibla() completed");
    }
  }

  void _setupQiblahStream(double targetDirection) {
    log("📡 Setting up Qibla direction stream with target: ${targetDirection.toStringAsFixed(2)}°");

    _qiblahSubscription = FlutterQiblah.qiblahStream.listen((event) {
      currentHeading.value = event.direction;

      if (!isQiblahLocked) {
        qiblaDirection.value = targetDirection;
        isQiblahLocked = true;
        log("🔒 Qibla direction locked at: ${targetDirection.toStringAsFixed(2)}°");
      }

      final diff = _circularDiff(qiblaDirection.value, currentHeading.value);
      angleDifference.value = diff;
      isAligned.value = diff < 5;

      log("🧭 Current: ${currentHeading.value.toStringAsFixed(2)}°, "
          "Target: ${qiblaDirection.value.toStringAsFixed(2)}°, "
          "Diff: ${diff.toStringAsFixed(2)}°, "
          "Aligned: ${isAligned.value}");

      if (isAligned.value) {
        log("🎯 Qibla aligned! (Difference: ${diff.toStringAsFixed(2)}°)");
        doVibrate();
      } else {
        hasVibrated = false;
      }
    }, onError: (error) {
      log("❌ Qibla stream error: $error");
    }, onDone: () {
      log("✅ Qibla stream completed");
    });
  }

  // FIXED: Using the correct bearing formula from QiblaFinderWidget
  double _calculateQiblaDirection(double userLat, double userLon) {
    const double kaabaLat = 21.422487;
    const double kaabaLon = 39.826206;

    final double userLatRad = _toRadians(userLat);
    final double userLonRad = _toRadians(userLon);
    final double kaabaLatRad = _toRadians(kaabaLat);
    final double kaabaLonRad = _toRadians(kaabaLon);

    final double dLon = kaabaLonRad - userLonRad;

    final double y = math.sin(dLon) * math.cos(kaabaLatRad);
    final double x = math.cos(userLatRad) * math.sin(kaabaLatRad) -
        math.sin(userLatRad) * math.cos(kaabaLatRad) * math.cos(dLon);

    final double bearing = math.atan2(y, x);
    final double degrees = (_toDegrees(bearing) + 360) % 360;

    log("🕋 Qibla direction calculated: ${degrees.toStringAsFixed(2)}° "
        "(from Lat: $userLat, Lng: $userLon)");

    return degrees;
  }

  double _circularDiff(double angle1, double angle2) {
    double diff = (angle1 - angle2).abs() % 360;
    return diff > 180 ? 360 - diff : diff;
  }

  double _toRadians(double degree) => degree * (math.pi / 180);
  double _toDegrees(double radian) => radian * (180 / math.pi);

  void doVibrate() {
    if (!hasVibrated) {
      log("📳 Triggering haptic feedback for Qibla alignment");
      HapticFeedback.heavyImpact();
      hasVibrated = true;
    }
  }

  @override
  void onClose() {
    log("⏹️ QiblaController closing, canceling stream");
    _qiblahSubscription?.cancel();
    super.onClose();
  }

  // Optional: Method to refresh location data
  Future<void> refreshLocation() async {
    log("🔄 Refreshing Qibla location data");
    isQiblahLocked = false;
    hasVibrated = false;
    _qiblahSubscription?.cancel();
    await initQibla();
  }
}
