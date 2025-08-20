import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../../utils/helpers/location_Helper.dart';


class QiblaController extends GetxController {
  final qiblaDirection = RxDouble(0.0);
  final currentHeading = RxDouble(0.0);
  final angleDifference = RxDouble(0.0);
  final isAligned = false.obs;
  final loading = true.obs;

  var position;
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
    try {
      position = await LocationService.getCurrentPosition();
      if (position == null) {
        loading.value = false;
        return;
      }

      city.value = await LocationService.getCityFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final targetDirection = _calculateQiblaDirection(position.latitude, position.longitude);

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
      });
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
    if (!hasVibrated) {
      HapticFeedback.heavyImpact();
      hasVibrated = true;
    }
  }

  @override
  void onClose() {
    _qiblahSubscription?.cancel();
    super.onClose();
  }
}
