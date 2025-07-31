import 'package:flutter/material.dart';

import '../../../utils/constants/image_strings.dart';
import '../TIconSvg.dart';

class LocationIconWidget extends StatelessWidget {
  final String src;
  final double? mainIconHeight;
  final double? shadowHeight;

  const LocationIconWidget({
    super.key,
    required this.src,
    this.mainIconHeight = 170,
    this.shadowHeight = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TIconSvg.buildSvgPicture(
          src: src,
          height: mainIconHeight,
        ),
        const SizedBox(height: 8),
        TIconSvg.buildSvgPicture(
          src: TImages.shadow,
          height: shadowHeight,
        ),
      ],
    );
  }
}
