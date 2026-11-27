import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: HwGarageColors.background,
      colorScheme: const ColorScheme.dark(
        primary: HwGarageColors.primary,
        surface: HwGarageColors.surface,
        onPrimary: Colors.white,
        onSurface: HwGarageColors.textPrimary,
        secondary: HwGarageColors.accentRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HwGarageColors.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: HwGarageColors.textPrimary),
        titleTextStyle: TextStyle(
          color: HwGarageColors.textPrimary,
          fontSize: 18.0,
          fontWeight: FontWeight.w700,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardThemeData(
        color: HwGarageColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: HwGarageColors.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HwGarageColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: const BorderSide(color: HwGarageColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: const BorderSide(color: HwGarageColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: const BorderSide(color: HwGarageColors.primary, width: 1.5),
        ),
        hintStyle: const TextStyle(color: HwGarageColors.textSecondary, fontSize: 14),
      ),
    );
  }
}
