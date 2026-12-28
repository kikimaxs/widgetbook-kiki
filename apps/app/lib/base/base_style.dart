import 'package:flutter/material.dart';

/// From this width on, the components take their desktop form.
const wideFrom = 840.0;

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideFrom;

/// A duration that drops to zero when the reader asked for less motion.
Duration motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: milliseconds);

/// The colours and shapes of the examples. The components only read them from the theme, so they follow any other one.
ThemeData baseTheme() {
  const ink = Color(0xFF14201B);
  const spruce = Color(0xFF1D5C49);
  const scheme = ColorScheme.light(
    primary: spruce,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD3E5DB),
    onPrimaryContainer: Color(0xFF0E3B2D),
    secondary: Color(0xFF8A5A12),
    onSecondary: Colors.white,
    error: Color(0xFFB23620),
    onError: Colors.white,
    surface: Color(0xFFEDF1EE),
    onSurface: ink,
    onSurfaceVariant: Color(0xFF53635B),
    surfaceContainerLowest: Colors.white,
    surfaceContainerHigh: Color(0xFFDDE4DF),
    surfaceContainerHighest: Color(0xFFD0D9D3),
    outline: Color(0xFF7C8B83),
    outlineVariant: Color(0xFFD3DBD6),
    inverseSurface: ink,
    onInverseSurface: Color(0xFFF1F5F2),
    inversePrimary: Color(0xFF9FD6BE),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -0.6),
      titleLarge: TextStyle(fontSize: 20, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleMedium: TextStyle(fontSize: 16, height: 1.3, fontWeight: FontWeight.w600, letterSpacing: -0.1),
      bodyLarge: TextStyle(fontSize: 16, height: 1.45, letterSpacing: 0),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4, letterSpacing: 0),
      labelLarge: label,
      labelMedium: TextStyle(fontSize: 12, height: 1.3, fontWeight: FontWeight.w600, letterSpacing: 0.1),
    ).apply(bodyColor: ink, displayColor: ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48), shape: shape, textStyle: label),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: shape,
        textStyle: label,
        side: BorderSide(color: scheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), shape: shape, textStyle: label),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: shape,
      actionTextColor: scheme.inversePrimary,
      contentTextStyle: TextStyle(fontSize: 14, height: 1.35, color: scheme.onInverseSurface),
    ),
  );
}
