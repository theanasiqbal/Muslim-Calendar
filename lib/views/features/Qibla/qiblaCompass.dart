import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';
import 'package:muslim_calendar/utils/device/device_utility.dart';

import '../../../controllers/features/qiblaController.dart';

class QiblaCompass extends StatelessWidget {
  final double qiblaDirection;
  final double currentHeading;
  final bool isAligned;

  const QiblaCompass({
    super.key,
    required this.qiblaDirection,
    required this.currentHeading,
    required this.isAligned,
  });

  @override
  Widget build(BuildContext context) {
    final cWidth = TDeviceUtils.getScreenWidth(context);
    final cHeight = TDeviceUtils.getScreenHeight();
    final QiblaController controller = Get.put(QiblaController());
    final angle = (qiblaDirection - currentHeading) * (math.pi / 180) * -1;

    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 280.w,
                height: 280.h,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: TColors.primary,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: TIconSvg.buildSvgPicture(src: 'assets/icons/innerCompass.svg'),
                ),
              ),
              // Positioned(
              //   top: 10,
              //   child: CircleAvatar(
              //     backgroundColor: Colors.green,
              //     child: const Icon(Icons.mosque_outlined, color: Colors.white),
              //   ),
              // ),
              Transform.rotate(
                angle: angle,
                child: controller.isAligned.value ? TIconSvg.buildSvgPicture(src: 'assets/icons/foundNeedle.svg', ) : TIconSvg.buildSvgPicture(src: 'assets/icons/findNeedle.svg') ,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
