import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:your_arena/core/theme/app_colors.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String message) => _show(message, AppColors.primary, Icons.check_circle_rounded);
  static void error(String message)   => _show(message, AppColors.error,   Icons.error_rounded);
  static void warning(String message) => _show(message, AppColors.warning,  Icons.warning_rounded);
  static void info(String message)    => _show(message, AppColors.info,     Icons.info_rounded);

  static void _show(String message, Color color, IconData icon) {
    Get.closeAllSnackbars();
    Get.snackbar(
      '',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.darkCard,
      borderColor: color.withValues(alpha: 0.3),
      borderWidth: 1,
      borderRadius: 14,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 250),
      titleText: const SizedBox.shrink(),
      messageText: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 13,
                color: AppColors.darkTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
