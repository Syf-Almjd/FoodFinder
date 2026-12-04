import 'package:flutter/material.dart';

import '../utils/managers/app_constants.dart';
import '../utils/styles/app_colors.dart';

/// Neutral surfaces with one green accent (#2E9E4F), Material 3.
ThemeData getApplicationTheme() => _build(
      ColorScheme.fromSeed(
        seedColor: AppColors.brand,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.brand,
        onPrimary: Colors.white,
        surface: const Color(0xFFF7F8F7),
        onSurface: const Color(0xFF1A1C1A),
        onSurfaceVariant: const Color(0xFF626862),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFFFFFFF),
        surfaceContainer: const Color(0xFFF0F2F0),
        surfaceContainerHigh: const Color(0xFFEBEEEB),
        surfaceContainerHighest: const Color(0xFFE5E8E5),
        outlineVariant: const Color(0xFFE1E4E1),
      ),
    );

ThemeData getDarkApplicationTheme() => _build(
      ColorScheme.fromSeed(
        seedColor: AppColors.brand,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.brand,
        onPrimary: Colors.white,
        surface: const Color(0xFF111312),
        onSurface: const Color(0xFFE8EAE8),
        onSurfaceVariant: const Color(0xFFA0A6A0),
        surfaceContainerLowest: const Color(0xFF0C0E0D),
        surfaceContainerLow: const Color(0xFF181B19),
        surfaceContainer: const Color(0xFF1C1F1D),
        surfaceContainerHigh: const Color(0xFF232624),
        surfaceContainerHighest: const Color(0xFF2B2E2C),
        outlineVariant: const Color(0xFF2E322F),
      ),
    );

ThemeData _build(ColorScheme scheme) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: scheme.brightness,
    fontFamily: AppConstants.appFontFamily,
  );
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    hoverColor: scheme.surfaceContainer,
    primaryColor: scheme.primary,
    primaryColorLight: scheme.primary,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: scheme.primary.withValues(alpha: 0.16),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          )),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
  );
}
