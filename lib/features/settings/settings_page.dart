import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/lab_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = Pal.of(context);
    final s = ref.watch(settingsProvider);
    final en = s.english;
    final notifier = ref.read(settingsProvider.notifier);

    return LabPage(
      cmd: 'config',
      title: ref.t('Configurações', 'Settings'),
      subtitle: ref.t(
        'As preferências valem só enquanto a página estiver aberta: nada é salvo e tudo volta ao padrão ao recarregar.',
        'Preferences last only while the page is open: nothing is saved and everything resets on reload.',
      ),
      children: [
        TermCard(
          title: ref.t('tema', 'theme'),
          child: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode_rounded),
                label: Text(ref.t('Escuro', 'Dark')),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode_rounded),
                label: Text(ref.t('Claro', 'Light')),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto_rounded),
                label: Text(ref.t('Sistema', 'System')),
              ),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) =>
                notifier.update((c) => c.copyWith(themeMode: v.first)),
          ),
        ),
        TermCard(
          title: ref.t('cor de destaque', 'accent color'),
          child: Wrap(
            spacing: 14,
            runSpacing: 10,
            children: [
              for (var i = 0; i < accentColors.length; i++)
                Tooltip(
                  message: accentNames[i].of(en),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () =>
                        notifier.update((c) => c.copyWith(accentIndex: i)),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: accentColors[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: s.accentIndex == i
                              ? pal.text
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: s.accentIndex == i
                          ? const Icon(Icons.check_rounded, color: Colors.black)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
        TermCard(
          title: ref.t('idioma', 'language'),
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Português')),
              ButtonSegment(value: true, label: Text('English')),
            ],
            selected: {s.english},
            onSelectionChanged: (v) =>
                notifier.update((c) => c.copyWith(english: v.first)),
          ),
        ),
        TermCard(
          title: ref.t('tamanho do texto', 'text size'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${(s.textScale * 100).round()}%',
                style: TextStyle(color: pal.muted),
              ),
              Slider(
                value: s.textScale,
                min: 0.85,
                max: 1.4,
                divisions: 11,
                onChanged: (v) =>
                    notifier.update((c) => c.copyWith(textScale: v)),
              ),
            ],
          ),
        ),
        TermCard(
          title: ref.t('efeitos', 'effects'),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  ref.t('Scanlines (efeito CRT)', 'Scanlines (CRT effect)'),
                ),
                value: s.scanlines,
                onChanged: (v) =>
                    notifier.update((c) => c.copyWith(scanlines: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  ref.t('Chuva de código na home', 'Code rain on home'),
                ),
                value: s.rain,
                onChanged: (v) => notifier.update((c) => c.copyWith(rain: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
