import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';

/// Central place for all theme definitions.
class AppTheme {
  AppTheme._();

  // ─── Brand color ──────────────────────────────────────────────────────────
  static const Color _primary = Color.fromRGBO(0, 71, 153, 1);

  // ─── Neumorphic themes ────────────────────────────────────────────────────

  /// Light neumorphic theme — classic soft-UI with warm gray base.
  static NeumorphicThemeData get neumorphicLight => NeumorphicThemeData(
        baseColor: const Color(0xFFEEEEEE),
        accentColor: _primary,
        depth: 4,
        intensity: 0.65,
        lightSource: LightSource.topLeft,
      );

  /// Dark neumorphic theme — fixed shadows by using a mid-tone base
  /// (not too dark) so both the light and dark shadow still have room
  /// to show contrast. Intensity is higher to compensate for lower
  /// ambient contrast in dark environments.
  static NeumorphicThemeData get neumorphicDark => NeumorphicThemeData(
        baseColor: const Color(0xFF3A3A3A),
        accentColor: _primary,
        depth: 6,
        intensity: 0.75,
        lightSource: LightSource.topLeft,
        shadowLightColorEmboss: const Color(0xFF525252),
        shadowDarkColorEmboss: const Color(0xFF1E1E1E),
        shadowLightColor: const Color(0xFF4A4A4A),
        shadowDarkColor: const Color(0xFF1A1A1A),
      );

  // ─── Material (popular/default) themes ───────────────────────────────────

  /// Material 3 light theme using a seed color.
  static ThemeData get materialLight => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primary,
          brightness: Brightness.light,
        ),
        textTheme: Typography.blackCupertino,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  /// Material 3 dark theme using a seed color.
  static ThemeData get materialDark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primary,
          brightness: Brightness.dark,
        ),
        textTheme: Typography.whiteCupertino,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  // ─── Neumorphic-compatible Material themes ────────────────────────────────
  // These are used when neumorphic style is active so Material widgets
  // (switches, text fields, snackbars) match the neumorphic palette.

  static ThemeData get neumorphicMaterialLight {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: Colors.white,
      onPrimaryContainer: Color(0xFFBBDEFB),
      secondary: Colors.black,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFB2DFDB),
      onSecondaryContainer: Colors.black,
      surface: Color(0xFFFFFFFF),
      onSurface: Colors.black,
      surfaceContainerHighest: Color(0xFFEEEEEE),
      onSurfaceVariant: Colors.black,
      error: Color(0xFFB00020),
      onError: Colors.white,
      outline: Color(0xFFBDBDBD),
      shadow: Color(0xFF000000),
    );
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: Typography.blackCupertino,
    );
  }

  static ThemeData get neumorphicMaterialDark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _primary,
      onPrimary: Colors.black,
      primaryContainer: Color(0xFF1565C0),
      onPrimaryContainer: Colors.white,
      secondary: Colors.white,
      onSecondary: Colors.black,
      secondaryContainer: Color(0xFF80DEEA),
      onSecondaryContainer: Colors.black,
      surface: Color(0xFF2A2A2A),
      onSurface: Colors.white,
      surfaceContainerHighest: Color(0xFF3A3A3A),
      onSurfaceVariant: Colors.white,
      error: Color(0xFFCF6679),
      onError: Colors.black,
      outline: Color(0xFF4A4A4A),
      shadow: Color(0xFF000000),
    );
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: Typography.whiteCupertino,
    );
  }
}
