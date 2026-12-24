import 'package:flutter/material.dart';

// ============================================================
// TU NOTES DESIGN SYSTEM — Color Palette & Constants
// ============================================================
const Color kBackground = Color(0xFFF8FAFC); // Cool Off-White
const Color kSurface = Color(0xFFFFFFFF); // White
const Color kPrimary = Color(0xFF2563EB); // Royal Blue
const Color kPrimaryContainer = Color(0xFFEFF6FF); // Light Blue
const Color kOnPrimary = Color(0xFFFFFFFF);
const Color kOnPrimaryContainer = Color(0xFF1E40AF);
const Color kTextPrimary = Color(0xFF0F172A); // Dark Slate
const Color kTextSecondary = Color(0xFF64748B); // Muted Slate
const Color kBorder = Color(0xFFE2E8F0);
const Color kSuccess = Color(0xFF10B981);
const Color kSuccessContainer = Color(0xFFECFDF5);
const Color kWarning = Color(0xFFF59E0B);
const Color kWarningContainer = Color(0xFFFFF3CD);
const Color kError = Color(0xFFEF4444);
const Color kErrorContainer = Color(0xFFFEF2F2);
const Color kPurple = Color(0xFF8B5CF6);
const Color kPurpleContainer = Color(0xFFF5F3FF);

const double kRadius = 16.0;
const double kRadiusSm = 8.0;
const double kBorderWidth = 1.0;

class TuNotesTheme {
  static ThemeData buildLightTheme() {
    final ColorScheme lightColorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: kPrimary,
      onPrimary: kOnPrimary,
      primaryContainer: kPrimaryContainer,
      onPrimaryContainer: kOnPrimaryContainer,
      secondary: kPurple,
      onSecondary: kOnPrimary,
      secondaryContainer: kPurpleContainer,
      onSecondaryContainer: kPurple,
      tertiary: kSuccess,
      onTertiary: kOnPrimary,
      tertiaryContainer: kSuccessContainer,
      onTertiaryContainer: kSuccess,
      error: kError,
      onError: kOnPrimary,
      surface: kSurface,
      onSurface: kTextPrimary,
      surfaceContainerHighest: kBackground,
      onSurfaceVariant: kTextSecondary,
      outline: kBorder,
      outlineVariant: kBorder,
      shadow: Colors.black.withValues(alpha: 0.05),
      scrim: Colors.black.withValues(alpha: 0.3),
      inverseSurface: kTextPrimary,
      onInverseSurface: kSurface,
      inversePrimary: kPrimary,
    );

    return ThemeData(
      colorScheme: lightColorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: kBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: kSurface,
        foregroundColor: kTextPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: kTextPrimary,
        ),
        iconTheme: IconThemeData(color: kTextPrimary, size: 24),
      ),
      cardTheme: CardThemeData(
        color: kSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius),
          side: const BorderSide(color: kBorder, width: kBorderWidth),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kOnPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kOnPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: kPrimary,
          side: const BorderSide(color: kPrimary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: kTextPrimary,
        contentTextStyle: const TextStyle(
          color: kSurface,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        actionTextColor: kWarning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadius),
        ),
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: kTextPrimary,
        ),
        contentTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: kTextSecondary,
        ),
      ),
    );
  }
}
