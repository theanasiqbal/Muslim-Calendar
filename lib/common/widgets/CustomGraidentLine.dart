import 'package:flutter/material.dart';

import '../../utils/constants/colors.dart';

class CustomGradientLine extends StatelessWidget {
  const CustomGradientLine({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            TColors.primary.withOpacity(0.9),
            TColors.primary.withOpacity(0.0),
          ],
        ),
      ),
    );
  }
}
