import 'package:flutter/material.dart';

import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';

/// A circular loader widget with customizable foreground and background colors.
class TCircularLoader extends StatelessWidget {
  /// The color of the spinning indicator.
  final Color foregroundColor;

  /// The background of the spinning indicator (inside the stroke).
  final Color backgroundColor;

  /// The size of the loader. Default is 24x24.
  final double size;

  const TCircularLoader({
    super.key,
    this.foregroundColor = TColors.grey,
    this.backgroundColor = Colors.transparent,
    this.size = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        color: foregroundColor,
        backgroundColor: backgroundColor,
        strokeWidth: 3,
      ),
    );
  }
}
