import 'package:flutter/material.dart';

abstract final class AppColors {
  static const bg = Color(0xFF040806);
  static const surface = Color(0xFF0A120D);
  static const raised = Color(0xFF101C15);
  static const border = Color(0xFF1C3A28);
  static const text = Color(0xFFD6FFE6);
  static const muted = Color(0xFF7FA891);

  static const lightBg = Color(0xFFF2F7F3);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightRaised = Color(0xFFE4EEE7);
  static const lightBorder = Color(0xFFC5D8CB);
  static const lightText = Color(0xFF0B1A12);
  static const lightMuted = Color(0xFF4C6657);

  static const danger = Color(0xFFFF4D6D);
  static const warn = Color(0xFFFFB020);
  static const ok = Color(0xFF39FF88);
  static const cyan = Color(0xFF22D3EE);
}

/// Paleta resolvida para o brilho atual do tema.
class Pal {
  const Pal({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.raised,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.danger,
    required this.warn,
    required this.ok,
    required this.cyan,
  });

  factory Pal.of(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Pal(
      dark: dark,
      bg: dark ? AppColors.bg : AppColors.lightBg,
      surface: dark ? AppColors.surface : AppColors.lightSurface,
      raised: dark ? AppColors.raised : AppColors.lightRaised,
      border: dark ? AppColors.border : AppColors.lightBorder,
      text: dark ? AppColors.text : AppColors.lightText,
      muted: dark ? AppColors.muted : AppColors.lightMuted,
      accent: theme.colorScheme.primary,
      danger: dark ? AppColors.danger : const Color(0xFFC21B3F),
      warn: dark ? AppColors.warn : const Color(0xFF9A5B00),
      ok: dark ? AppColors.ok : const Color(0xFF0B7A3E),
      cyan: dark ? AppColors.cyan : const Color(0xFF0E7490),
    );
  }

  final bool dark;
  final Color bg;
  final Color surface;
  final Color raised;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color danger;
  final Color warn;
  final Color ok;
  final Color cyan;
}
