import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class QiblaController extends GetxController {
  final qiblaDirection = RxDouble(0.0); // Locked Kaaba direction
  final currentHeading = RxDouble(0.0); // Real-time heading
  final angleDifference = RxDouble(0.0);
  final isAligned = false.obs;
  final loading = true.obs;
  var position;
  // final cityPosition = Rxn<Position>();
  final city = ''.obs;

  bool isQiblahLocked = false;
  bool hasVibrated = false;

  StreamSubscription<QiblahDirection>? _qiblahSubscription;

  @override
  void onInit() {
    super.onInit();
    _initLocationAndCompass().then((position) {
      fetchCityFromCoordinates(position.latitude, position.longitude);
    });
  }

  Future<Position> _initLocationAndCompass() async {
    loading.value = true;

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      position = await Geolocator.getCurrentPosition();

      final targetDirection =
      _calculateQiblaDirection(position.latitude, position.longitude);

      _qiblahSubscription = FlutterQiblah.qiblahStream.listen((event) {
        currentHeading.value = event.direction;

        if (!isQiblahLocked) {
          qiblaDirection.value = targetDirection;
          isQiblahLocked = true;
        }

        final diff = _circularDiff(qiblaDirection.value, currentHeading.value);
        angleDifference.value = diff;
        isAligned.value = diff < 5;

        if (isAligned.value) {
          doVibrate();
        } else {
          hasVibrated = false;
        }

        print("Qibla: ${qiblaDirection.value.toStringAsFixed(2)}, "
            "Heading: ${currentHeading.value.toStringAsFixed(2)}, "
            "Diff: ${diff.toStringAsFixed(2)}, "
            "Aligned: ${isAligned.value}");
      });

      return position; // ✅ You must return this
    } catch (e) {
      print("Error initializing Qibla: $e");
      rethrow;
    } finally {
      loading.value = false;
    }
  }


  double _calculateQiblaDirection(double lat, double lng) {
    const kaabaLat = 21.4225;
    const kaabaLng = 39.8262;

    final deltaLng = _toRadians(kaabaLng - lng);
    final userLatRad = _toRadians(lat);
    final kaabaLatRad = _toRadians(kaabaLat);

    final x = math.sin(deltaLng);
    final y = math.cos(userLatRad) * math.tan(kaabaLatRad) -
        math.sin(userLatRad) * math.cos(deltaLng);

    final direction = math.atan2(x, y);
    return (_toDegrees(direction) + 360) % 360;
  }

  double _circularDiff(double angle1, double angle2) {
    double diff = (angle1 - angle2).abs() % 360;
    return diff > 180 ? 360 - diff : diff;
  }

  double _toRadians(double degree) => degree * (math.pi / 180);
  double _toDegrees(double radian) => radian * (180 / math.pi);

  void doVibrate() {
    // You can use Get.dialog or Get.snackbar here if needed
    if (!hasVibrated) {
      HapticFeedback.heavyImpact(); // Add vibration
      hasVibrated = true;

      print("🧭 Aligned with Qibla!");
    }
  }

  Future<void> fetchCityFromCoordinates(double lat, double long) async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final placemarks = await placemarkFromCoordinates(
        lat,
        long,
      );



      if (placemarks.isNotEmpty) {
        city.value = placemarks.first.locality ?? 'Unknown';
      } else {
        city.value = 'Unknown';
      }
    } catch (e) {
      print("City fetch error: $e");
      city.value = 'Unknown';
    }
  }

  @override
  void onClose() {
    _qiblahSubscription?.cancel();
    super.onClose();
  }
}
