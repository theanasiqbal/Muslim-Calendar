import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/commonControllers/ActionButtonController.dart';
import '../../utils/loaders/circular_loader.dart';
import '../../utils/constants/colors.dart';

class ActionButtonWidget extends StatelessWidget {
  final String title;
  final Future<void> Function() onPressed;
  final ActionButtonController controller;

  /// Optional colors
  final Color? backgroundColor;
  final Color? textColor;

  const ActionButtonWidget({
    super.key,
    required this.title,
    required this.onPressed,
    required this.controller,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.resolveWith<Color>(
              (states) {
                return backgroundColor ?? TColors.primary;
              },
            ),
            foregroundColor: MaterialStateProperty.all<Color>(
              textColor ?? Colors.white,
            ),
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          onPressed: controller.isLoading.value
              ? null
              : () => controller.handleButtonPress(onPressed),
          child: controller.isLoading.value
              ? const TCircularLoader()
              : Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor ?? Colors.white,
                ),
              ),
        ),
      );
    });
  }
}
