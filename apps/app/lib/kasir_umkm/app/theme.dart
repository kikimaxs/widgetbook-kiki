import 'package:flutter/material.dart';

class Tok {
  static const primary = Color(0xFF18181B);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFE0E7FF);
  static const onPrimaryContainer = Color(0xFF312E81);
  static const background = Color(0xFFFAFAFA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF4F4F5);
  static const onSurface = Color(0xFF18181B);
  static const onSurfaceMuted = Color(0xFF62626B);
  static const borderSubtle = Color(0xFFE4E4E7);
  static const borderStrong = Color(0xFF71717A);
  static const accent = Color(0xFF4F46E5);
  static const success = Color(0xFF17663A);
  static const successContainer = Color(0xFFE0F3E6);
  static const onSuccessContainer = Color(0xFF0E4A29);
  static const warning = Color(0xFF8A5100);
  static const warningContainer = Color(0xFFFFF0CC);
  static const onWarningContainer = Color(0xFF5C3600);
  static const danger = Color(0xFFB3261E);
  static const dangerContainer = Color(0xFFFCE7E5);
  static const onDangerContainer = Color(0xFF7D150F);
  static const info = Color(0xFF0B5A87);
  static const infoContainer = Color(0xFFE0F0FA);
  static const onInfoContainer = Color(0xFF083F5F);
  static const scannerBackground = Color(0xFF101114);
  static const scannerFrame = Color(0xFFFFD45C);
  static const disabledContainer = Color(0xFFE1E2E8);
  static const onDisabled = Color(0xFF6B6F7B);

  static const radiusSm = 6.0;
  static const radiusMd = 10.0;
  static const radiusLg = 14.0;
  static const touchMin = 48.0;
  static const controlLg = 56.0;
  static const gutter = 16.0;

  static const money = TextStyle(fontFeatures: [FontFeature.tabularFigures()], fontWeight: FontWeight.w700);
  static const moneyXl = TextStyle(fontSize: 40, height: 48 / 40, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]);
  static const moneyLg = TextStyle(fontSize: 28, height: 36 / 28, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Tok.accent).copyWith(
    primary: Tok.primary,
    onPrimary: Tok.onPrimary,
    primaryContainer: Tok.primaryContainer,
    onPrimaryContainer: Tok.onPrimaryContainer,
    secondary: Tok.accent,
    surface: Tok.surface,
    onSurface: Tok.onSurface,
    surfaceContainerHighest: Tok.surfaceMuted,
    outline: Tok.borderStrong,
    outlineVariant: Tok.borderSubtle,
    error: Tok.danger,
    onError: Colors.white,
    errorContainer: Tok.dangerContainer,
    onErrorContainer: Tok.onDangerContainer,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tok.radiusMd));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tok.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Tok.surface,
      foregroundColor: Tok.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      toolbarHeight: 56,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Tok.onSurface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, Tok.controlLg), shape: shape, textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, Tok.touchMin), shape: shape, side: const BorderSide(color: Tok.borderStrong)),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48, Tok.touchMin), shape: shape)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Tok.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(Tok.radiusMd), borderSide: const BorderSide(color: Tok.borderStrong)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Tok.radiusMd), borderSide: const BorderSide(color: Tok.borderStrong)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Tok.radiusMd), borderSide: const BorderSide(color: Color(0xFF0A62D9), width: 3)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Tok.radiusMd), borderSide: const BorderSide(color: Tok.danger, width: 2)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Tok.radiusMd), borderSide: const BorderSide(color: Tok.danger, width: 3)),
    ),
    cardTheme: CardThemeData(
      color: Tok.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tok.radiusLg), side: const BorderSide(color: Tok.borderSubtle)),
    ),
    dividerTheme: const DividerThemeData(color: Tok.borderSubtle, space: 1, thickness: 1),
    navigationBarTheme: const NavigationBarThemeData(height: 64, backgroundColor: Tok.surface, indicatorColor: Tok.primaryContainer),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 8),
  );
}
