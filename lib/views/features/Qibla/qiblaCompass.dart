import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:muslim_calendar/common/widgets/TIconSvg.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

class QiblaCompass extends StatelessWidget {
  final double qiblaDirection; // Qibla from North in degrees
  final double currentHeading; // Device heading in degrees
  final bool isAligned;

  const QiblaCompass({
    super.key,
    required this.qiblaDirection,
    required this.currentHeading,
    required this.isAligned,
  });

  @override
  Widget build(BuildContext context) {
    final needleAngle =
        (qiblaDirection - currentHeading) * (math.pi / 180) * -1;

    // Colors based on alignment
    final borderColor = isAligned ? TColors.secondary : TColors.primary;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating Compass
          Transform.rotate(
            angle: needleAngle,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TColors.primary,
                border: Border.all(
                  color: borderColor, // dynamic border color
                  width: 4,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(40.0), // inner SVG padding
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor, // same color as outer border
                      width: 3,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(0.0), // image padding
                    child: TIconSvg.buildSvgPicture(
                      src: 'assets/icons/innerCompass.svg',
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Needle pointing to Qibla
          Transform.rotate(
            angle: isAligned
                ? needleAngle
                : needleAngle +
                    11.6 * math.pi / 180, // convert degrees to radians,
            child: isAligned
                ? TIconSvg.buildSvgPicture(src: 'assets/icons/foundNeedle.svg')
                : TIconSvg.buildSvgPicture(src: 'assets/icons/findNeedle.svg'),
          ),
          Transform.rotate(
            angle: needleAngle,
            child: Transform.translate(
              offset: const Offset(0, -155), // distance from center
              child: TIconSvg.buildSvgPicture(
                src: 'assets/icons/kaaba_compass.svg',
                height: 36,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
