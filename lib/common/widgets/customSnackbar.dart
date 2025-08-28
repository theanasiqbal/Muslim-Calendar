import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:muslim_calendar/utils/constants/text_strings.dart';
import '../../utils/constants/colors.dart';

class CustomSnackBar {
  static void _showSnackbar({
    required String title,
    required String message,
    required IconData icon,
    required Color backgroundColor,
  }) {
    Get.snackbar(
      title,
      message, // required dummy
      icon: Icon(icon, color: TColors.white, size: 32),
      titleText: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor.withOpacity(0.7),
      colorText: TColors.textSecondary,
      duration: const Duration(seconds: 5),
    );
  }

  static void showSuccess({required String message}) {
    _showSnackbar(
      title: TTexts.tSuccess,
      message: message,
      icon: Icons.verified_rounded,
      backgroundColor: TColors.success,
    );
  }

  static void showError({required String message}) {
    _showSnackbar(
      title: TTexts.tError,
      message: message,
      icon: Icons.error_outlined,
      backgroundColor: TColors.error,
    );
  }

  static void showWarning({required String message}) {
    _showSnackbar(
      title: TTexts.tWarning,
      message: message,
      icon: Icons.warning_amber_rounded,
      backgroundColor: TColors.warning,
    );
  }

  static void showPrimary({required String message}) {
    _showSnackbar(
      title: TTexts.tComingSoon,
      message: message,
      icon: Icons.info_outline_rounded,
      backgroundColor: TColors.primary,
    );
  }

  static void toLogin() {
    Get.offAllNamed('/Login');
  }
}
