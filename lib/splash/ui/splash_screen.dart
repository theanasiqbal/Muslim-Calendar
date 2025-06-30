import 'package:flutter/material.dart';
import 'package:muslim_calendar/commons.dart';

import '../../intro/ui/intro_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Color backgroundColor = HexColor.fromHex('green'); // Start with green
  String image = "splash_logo.png";
  @override
  void initState() {
    super.initState();

    // Change background to white after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          backgroundColor = Colors.white;
          image = "splash_green_logo.png";
        });
      }
    });

    // Navigate to next screen after 4 seconds total
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                LocationPermissionScreen(), // Replace with your target screen
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500), // Smooth transition
      color: backgroundColor,
      child: Center(
        child: getAssetImage(
          image, // Changed to the new image as mentioned in comment
          height: 120,
          width: 120,
        ),
      ),
    );
  }
}
