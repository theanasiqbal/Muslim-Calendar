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
    // Convert to radians for rotation
    final compassAngle = currentHeading * (math.pi / 180);
    final qiblaAngle = qiblaDirection * (math.pi / 180);

    // Calculate needle angle relative to compass
    final needleAngle = qiblaAngle - compassAngle;

    // Colors based on alignment
    final borderColor = isAligned ? TColors.secondary : TColors.primary;
    final needleColor = isAligned ? TColors.secondary : Colors.red;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating Compass Base (rotates with device heading)
          Transform.rotate(
            angle: -compassAngle, // Negative to rotate counter to device
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TColors.primary,
                border: Border.all(
                  color: borderColor,
                  width: 4,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor,
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: TIconSvg.buildSvgPicture(
                      src: 'assets/icons/innerCompass.svg',
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Needle pointing to Qibla using CustomPaint
          Transform.rotate(
            angle: needleAngle,
            child: CustomPaint(
              size: Size(20, 280 * 0.6), // width, height (60% of compass)
              painter: _NeedlePainter(
                color: needleColor,
                isAligned: isAligned,
              ),
            ),
          ),

          // Kaaba icon (also points to Qibla)
          Transform.rotate(
            angle: needleAngle,
            child: Transform.translate(
              offset: const Offset(0, -155),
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

// Needle Painter with dynamic colors
class _NeedlePainter extends CustomPainter {
  final Color color;
  final bool isAligned;

  _NeedlePainter({required this.color, required this.isAligned});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final needleWidth = 18.0;

    // Top triangle (uses dynamic color)
    final topPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final topPath = Path()
      ..moveTo(centerX, 0)
      ..lineTo(centerX + needleWidth, centerY)
      ..lineTo(centerX - needleWidth, centerY)
      ..close();

    canvas.drawPath(topPath, topPaint);

    // White bottom triangle
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final whitePath = Path()
      ..moveTo(centerX - needleWidth, centerY)
      ..lineTo(centerX + needleWidth, centerY)
      ..lineTo(centerX, size.height)
      ..close();

    canvas.drawPath(whitePath, whitePaint);

    // Center circle (green when aligned, different color otherwise)
    final centerPaint = Paint()
      ..color = isAligned ? Colors.green : Colors.grey
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 6, centerPaint);

    // Black outline for center circle
    final outlinePaint = Paint()
      ..color = TColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(Offset(centerX, centerY), 6, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant _NeedlePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isAligned != isAligned;
  }
}
