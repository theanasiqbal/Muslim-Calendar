import 'dart:ui';
import 'package:flutter_svg/svg.dart';

class TIconSvg {
  static SvgPicture buildSvgPicture({
    required String src,
    double? height,
    double? width,
    Color? iconColor,
  }) {
    return SvgPicture.asset(
      src,
      height: height,
      width: width,
      colorFilter: iconColor != null
          ? ColorFilter.mode(iconColor, BlendMode.srcIn)
          : null,
    );
  }
}
