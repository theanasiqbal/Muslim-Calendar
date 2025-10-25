import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:muslim_calendar/utils/constants/colors.dart';

class QiblaFinderWidget extends StatefulWidget {
  final double userLatitude;
  final double userLongitude;
  final Function(bool isAligned)? onAlignmentChanged;
  final double alignmentThreshold;
  final Color primaryColor;
  final Color alignedColor;
  final double compassSize;
  final Widget? compassChild;
  final Widget? needleWidget;
  final Widget? kaabaWidget;
  final double needleHeightFactor;

  const QiblaFinderWidget({
    Key? key,
    required this.userLatitude,
    required this.userLongitude,
    this.onAlignmentChanged,
    this.alignmentThreshold = 5.0,
    this.primaryColor = const Color(0xFF2196F3),
    this.alignedColor = const Color(0xFF4CAF50),
    this.compassSize = 280.0,
    this.compassChild,
    this.needleWidget,
    this.kaabaWidget,
    this.needleHeightFactor = 0.6,
  }) : super(key: key);

  @override
  State<QiblaFinderWidget> createState() => _QiblaFinderWidgetState();
}

class _QiblaFinderWidgetState extends State<QiblaFinderWidget> {
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;

  double _currentHeading = 0.0;
  double _qiblaDirection = 0.0;
  bool _isAligned = false;
  bool _hasVibrated = false;

  // Smoothing filter
  double _filteredHeading = 0.0;
  static const double _alpha = 0.1;

  @override
  void initState() {
    super.initState();
    _calculateQiblaDirection();
    _initializeSensors();
  }

  void _calculateQiblaDirection() {
    const double kaabaLat = 21.422487;
    const double kaabaLon = 39.826206;

    final double userLatRad = _toRadians(widget.userLatitude);
    final double userLonRad = _toRadians(widget.userLongitude);
    final double kaabaLatRad = _toRadians(kaabaLat);
    final double kaabaLonRad = _toRadians(kaabaLon);

    final double dLon = kaabaLonRad - userLonRad;

    final double y = math.sin(dLon) * math.cos(kaabaLatRad);
    final double x = math.cos(userLatRad) * math.sin(kaabaLatRad) -
        math.sin(userLatRad) * math.cos(kaabaLatRad) * math.cos(dLon);

    final double bearing = math.atan2(y, x);
    _qiblaDirection = (_toDegrees(bearing) + 360) % 360;
  }

  void _initializeSensors() {
    _magnetometerSubscription =
        magnetometerEvents.listen((MagnetometerEvent event) {
      _updateHeading(event);
    });
  }

  void _updateHeading(MagnetometerEvent event) {
    // Calculate heading from magnetometer (0° = North, clockwise)
    // Using -x because device orientation: x points right, y points forward
    double heading =
        (math.atan2(-event.x, event.y) * 180 / math.pi + 360) % 360;

    // Exponential smoothing filter
    double diff = (heading - _filteredHeading + 540) % 360 - 180;
    _filteredHeading = (_filteredHeading + _alpha * diff + 360) % 360;

    setState(() {
      _currentHeading = _filteredHeading;
      _updateAlignment();
    });
  }

  void _updateAlignment() {
    double diff = _circularDiff(_qiblaDirection, _currentHeading);
    bool nowAligned = diff < widget.alignmentThreshold;

    if (nowAligned != _isAligned) {
      _isAligned = nowAligned;
      widget.onAlignmentChanged?.call(_isAligned);

      if (_isAligned && !_hasVibrated) {
        HapticFeedback.heavyImpact();
        _hasVibrated = true;
      } else if (!_isAligned) {
        _hasVibrated = false;
      }
    }
  }

  double _circularDiff(double angle1, double angle2) {
    double diff = (angle1 - angle2).abs() % 360;
    return diff > 180 ? 360 - diff : diff;
  }

  double _toRadians(double degree) => degree * (math.pi / 180);
  double _toDegrees(double radian) => radian * (180 / math.pi);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.compassSize + 50,
      height: widget.compassSize + 50,
      child: _buildCompass(),
    );
  }

  Widget _buildCompass() {
    final compassAngle = _currentHeading * (math.pi / 180);
    final needleAngle = _qiblaDirection * (math.pi / 180);
    final borderColor = _isAligned ? widget.alignedColor : widget.primaryColor;

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating compass base
          Transform.rotate(
            angle: -compassAngle,
            child: Container(
              width: widget.compassSize,
              height: widget.compassSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.primaryColor,
                border: Border.all(color: borderColor, width: 4),
              ),
              child: widget.compassChild ?? _buildDefaultCompass(borderColor),
            ),
          ),

          // Needle pointing to Qibla
          Transform.rotate(
            angle: needleAngle - compassAngle,
            child: widget.needleWidget ?? _buildDefaultNeedle(),
          ),

          // Kaaba icon
          Transform.rotate(
            angle: needleAngle - compassAngle,
            child: Transform.translate(
              offset: Offset(0, -widget.compassSize * 0.55),
              child: widget.kaabaWidget ??
                  Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 36,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultCompass(Color borderColor) {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 3),
        ),
        child: ClipOval(
          child: Container(
            color: Colors.white,
            child: Center(
              child: Text(
                'N',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: widget.primaryColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultNeedle() {
    return CustomPaint(
      size: Size(20, widget.compassSize * widget.needleHeightFactor),
      painter: _NeedlePainter(
        color: _isAligned ? widget.alignedColor : Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _magnetometerSubscription?.cancel();
    super.dispose();
  }
}

class _NeedlePainter extends CustomPainter {
  final Color color;

  _NeedlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final needleWidth = 18.0;

    // Red top triangle
    final redPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final redPath = Path()
      ..moveTo(centerX, 0)
      ..lineTo(centerX + needleWidth, centerY)
      ..lineTo(centerX - needleWidth, centerY)
      ..close();

    canvas.drawPath(redPath, redPaint);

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

    // Green circle in center
    final greenPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), 6, greenPaint);

    // Black outline
    final outlinePaint = Paint()
      ..color = TColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(Offset(centerX, centerY), 6, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
