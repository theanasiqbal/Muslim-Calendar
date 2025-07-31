import 'package:flutter/material.dart';
import '../../constants/colors.dart'; // Ensure your color constants are defined properly
import '../../constants/sizes.dart';

/// Custom Class for Light & Dark Text Themes
class TRadioButtonTheme {
  TRadioButtonTheme._(); // To avoid creating instances

  /// Light Theme - White selected radio color
  static RadioThemeData lightRadioButtonTheme = RadioThemeData(

    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.selected)) {
        return Colors.white; // selected color
      }
      return TColors.darkGrey; // unselected color
    }),
  );

  /// Dark Theme - White selected radio color
  static RadioThemeData darkRadioButtonTheme = RadioThemeData(
    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.selected)) {
        return Colors.white;
      }
      return TColors.lightGrey; // fallback unselected color
    }),
  );
}
