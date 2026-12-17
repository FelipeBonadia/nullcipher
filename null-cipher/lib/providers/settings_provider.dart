import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n/bi.dart';

/// Cores de destaque disponíveis (verde fósforo é o padrão).
const accentColors = <Color>[
  Color(0xFF39FF88),
  Color(0xFF22D3EE),
  Color(0xFFFF4FD8),
  Color(0xFFFFB020),
];

const accentNames = <Bi>[
  Bi('Verde fósforo', 'Phosphor green'),
  Bi('Ciano', 'Cyan'),
  Bi('Magenta', 'Magenta'),
  Bi('Âmbar', 'Amber'),
];

/// Preferências só em memória: nada é salvo, tudo volta ao padrão ao
/// recarregar a página.
class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.textScale = 1,
    this.accentIndex = 0,
    this.english = false,
    this.scanlines = true,
    this.rain = true,
  });

  final ThemeMode themeMode;
  final double textScale;
  final int accentIndex;
  final bool english;
  final bool scanlines;
  final bool rain;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? textScale,
    int? accentIndex,
    bool? english,
    bool? scanlines,
    bool? rain,
  }) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    textScale: textScale ?? this.textScale,
    accentIndex: accentIndex ?? this.accentIndex,
    english: english ?? this.english,
    scanlines: scanlines ?? this.scanlines,
    rain: rain ?? this.rain,
  );
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void update(SettingsState Function(SettingsState current) change) {
    state = change(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

/// Atalho: `true` quando o idioma é inglês.
final settingsEn = Provider<bool>(
  (ref) => ref.watch(settingsProvider.select((s) => s.english)),
);
