import 'package:flutter/material.dart';
import 'package:muslim_calendar/commons.dart';
import 'package:muslim_calendar/intro/ui/islamic_belief_selection_screen.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor.fromHex('green'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height - 40,
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  _buildHeaderText(),
                  const Spacer(flex: 3),
                  _buildLocationIcon(),
                  const Spacer(flex: 3),
                  _buildActionButtons(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderText() {
    return Column(
      children: [
        Text(
          'Let us guide your moments.',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: Colors.white,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Text(
          'Your location helps us serve your faith moments.',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Colors.white.withOpacity(0.9),
            fontStyle: FontStyle.italic,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLocationIcon() {
    return
    // Globe background
    SizedBox(width: 170, height: 170, child: getAssetImage('location.png'));
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Enable Location Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _handleLocationPermission(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: const Text(
              'Enable Location permission',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Skip Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _handleSkip(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Skip for now',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    );
  }

  void _handleLocationPermission(BuildContext context) {
    // Implement location permission request logic here
    // You can use packages like 'permission_handler' or 'geolocator'
    print('Requesting location permission...');

    // Example navigation after permission granted
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => const HomeScreen()),
    // );
  }

  void _handleSkip(BuildContext context) {
    // Navigate to next screen without location permission
    print('Skipping location permission...');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => IslamicSchoolSelectionScreen()),
    );

    // Example navigation
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => const HomeScreen()),
    // );
  }
}

class GlobePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4CAF50).withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw continents as simple shapes
    _drawContinents(canvas, center, radius, paint);
  }

  void _drawContinents(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    // Simplified continent shapes
    final path = Path();

    // North America
    path.addOval(
      Rect.fromCircle(
        center: Offset(center.dx - radius * 0.3, center.dy - radius * 0.4),
        radius: radius * 0.25,
      ),
    );

    // Europe/Africa
    path.addOval(
      Rect.fromCircle(
        center: Offset(center.dx + radius * 0.1, center.dy - radius * 0.2),
        radius: radius * 0.3,
      ),
    );

    // Asia
    path.addOval(
      Rect.fromCircle(
        center: Offset(center.dx + radius * 0.4, center.dy + radius * 0.1),
        radius: radius * 0.2,
      ),
    );

    // South America
    path.addOval(
      Rect.fromCircle(
        center: Offset(center.dx - radius * 0.2, center.dy + radius * 0.4),
        radius: radius * 0.15,
      ),
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
