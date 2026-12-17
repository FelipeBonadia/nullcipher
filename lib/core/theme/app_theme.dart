import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/settings_provider.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData build(SettingsState settings, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = accentColors[settings.accentIndex];
    // No tema claro o verde neon não tem contraste: escurece o destaque.
    final accent = dark
        ? base
        : HSLColor.fromColor(base).withLightness(0.30).toColor();
    final bg = dark ? AppColors.bg : AppColors.lightBg;
    final surface = dark ? AppColors.surface : AppColors.lightSurface;
    final text = dark ? AppColors.text : AppColors.lightText;
    final muted = dark ? AppColors.muted : AppColors.lightMuted;
    final border = dark ? AppColors.border : AppColors.lightBorder;
    final baseText = dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
          surface: surface,
        ).copyWith(
          primary: accent,
          onPrimary: dark ? AppColors.bg : Colors.white,
          secondary: AppColors.cyan,
          onSurface: text,
          error: AppColors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: GoogleFonts.jetBrainsMonoTextTheme(baseText)
          .apply(bodyColor: text, displayColor: text),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
      ),
      dividerColor: border,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: dark ? AppColors.bg : Colors.white,
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          side: BorderSide(color: border),
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? AppColors.raised : AppColors.lightRaised,
        hintStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: border),
        ),
      ),
    );
  }
}
