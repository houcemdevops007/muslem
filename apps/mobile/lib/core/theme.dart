import 'package:flutter/material.dart';

/// Palette validée (cahier des charges v2, section 8.1).
abstract final class MuslemColors {
  static const emeraldDark = Color(0xFF0F4C45);
  static const emerald = Color(0xFF1B6B5F);
  static const gold = Color(0xFFC9A24B);
  static const night = Color(0xFF0B1A2A);
  static const ivory = Color(0xFFF7F3E8);
}

abstract final class MuslemFonts {
  static const latinUi = 'Inter';
  static const arabicUi = 'NotoSansArabic';
  static const arabicReading = 'NotoNaskhArabic';
  static const arabicContent = 'Amiri';
  static const quran = 'AmiriQuran';
}

ThemeData buildTheme({required Brightness brightness, required bool arabicUi}) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: MuslemColors.emerald,
    brightness: brightness,
  ).copyWith(
    primary: dark ? MuslemColors.gold : MuslemColors.emeraldDark,
    onPrimary: dark ? MuslemColors.night : MuslemColors.ivory,
    secondary: MuslemColors.gold,
    onSecondary: MuslemColors.night,
    surface: dark ? MuslemColors.night : MuslemColors.ivory,
    onSurface: dark ? MuslemColors.ivory : MuslemColors.night,
    primaryContainer: dark ? MuslemColors.emeraldDark : const Color(0xFFDDEBE6),
    onPrimaryContainer: dark ? MuslemColors.ivory : MuslemColors.emeraldDark,
  );

  final family = arabicUi ? MuslemFonts.arabicUi : MuslemFonts.latinUi;
  final fallback = arabicUi ? const [MuslemFonts.latinUi] : const [MuslemFonts.arabicUi];

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: family,
    fontFamilyFallback: fallback,
    scaffoldBackgroundColor: scheme.surface,
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? const Color(0xFF12263A) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: MuslemColors.gold.withValues(alpha: dark ? 0.25 : 0.35)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? MuslemColors.night : Colors.white,
      indicatorColor: MuslemColors.gold.withValues(alpha: 0.25),
    ),
  );
}
