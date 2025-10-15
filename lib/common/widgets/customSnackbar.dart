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
        style:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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

  static void showMessage({
    required String message,
    IconData icon = Icons.lock_outline_rounded,
    Color iconColor = TColors.primary,
  }) {
    Get.closeAllSnackbars();
    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.white,
      borderRadius: 12,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      messageText: Row(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  static void toLogin() {
    Get.offAllNamed('/Login');
  }
}
