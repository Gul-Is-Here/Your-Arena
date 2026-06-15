import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.darkSurface,
      error: AppColors.error,
    ),

    // AppBar
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextPrimary,
      ),
      iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
    ),

    // Input decoration
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: AppColors.darkTextHint,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.darkBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Poppins', fontSize: 11, color: AppColors.error,
      ),
    ),

    // Text
    textTheme: const TextTheme(
      displayLarge:  TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary),
      displayMedium: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary),
      headlineLarge: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.darkTextPrimary),
      headlineMedium:TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary),
      headlineSmall: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary),
      titleLarge:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary),
      titleMedium:   TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: AppColors.darkTextPrimary),
      titleSmall:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500, color: AppColors.darkTextSecondary),
      bodyLarge:     TextStyle(fontFamily: 'Poppins', color: AppColors.darkTextPrimary),
      bodyMedium:    TextStyle(fontFamily: 'Poppins', color: AppColors.darkTextSecondary),
      bodySmall:     TextStyle(fontFamily: 'Poppins', color: AppColors.darkTextHint),
      labelLarge:    TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600, color: AppColors.darkTextPrimary),
    ),

    // Bottom nav
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.darkNavBar,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.darkTextHint,
    ),

    // Divider
    dividerTheme: const DividerThemeData(
      color: AppColors.darkBorder, thickness: 0.5,
    ),

    // Slider
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.darkBorder,
      thumbColor: AppColors.primary,
      overlayColor: Color(0x2000C896),
    ),
  );
}
