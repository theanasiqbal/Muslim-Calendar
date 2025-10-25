import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../../../utils/device/device_utility.dart';

class CustomFormField extends StatefulWidget {
  final String labelText;
  final String? iconPath;
  final bool isPassword;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool? isEnabled;
  final int? maxLines;
  final int? minLines;
  final Color? color;
  final void Function(String)? onChanged; // 👈 Added this parameter

  const CustomFormField({
    super.key,
    required this.labelText,
    this.iconPath,
    this.isPassword = false,
    this.controller,
    this.validator,
    this.keyboardType,
    this.isEnabled,
    this.maxLines,
    this.minLines,
    this.color,
    this.onChanged, // 👈 Added this parameter
  });

  @override
  State<CustomFormField> createState() => _CustomFormFieldState();
}

class _CustomFormFieldState extends State<CustomFormField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: widget.isEnabled,
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscureText : false,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      onChanged: widget.onChanged, // 👈 Added this line
      decoration: InputDecoration(
        // prefixIcon: Padding(
        //   padding: const EdgeInsets.all(12),
        //   child: SvgPicture.asset(
        //     widget.iconPath ?? "",
        //     height: TDeviceUtils.getScreenHeight() * .034,
        //     colorFilter: const ColorFilter.mode(
        //       TColors.primary,
        //       BlendMode.srcIn,
        //     ),
        //   ),
        // ),
        fillColor: widget.color,
        hintText: widget.labelText,
        hintStyle: const TextStyle(
            color: TColors.textHintColor,
            fontWeight: FontWeight.w400,
            fontFamily: 'PublicSans'),
        suffixIcon: widget.isPassword
            ? Padding(
                padding: const EdgeInsets.all(3),
                child: IconButton(
                  icon: Icon(
                    size: TDeviceUtils.getScreenHeight() * .03,
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                ),
              )
            : null,
      ),
    );
  }
}
