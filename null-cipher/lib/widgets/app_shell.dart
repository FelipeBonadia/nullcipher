import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/i18n/tr.dart';
import '../core/routing/destinations.dart';
import '../core/theme/app_colors.dart';
import '../features/help/help_dialog.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final found = destinations.indexWhere((d) => location.startsWith(d.route));
    final index = found < 0 ? 0 : found;
    final pal = Pal.of(context);

    Widget nav({required bool closeOnTap}) => _NavList(
      index: index,
      onSelect: (i) {
        if (closeOnTap) Navigator.of(context).pop();
        context.go(destinations[i].route);
      },
      onHelp: () {
        if (closeOnTap) Navigator.of(context).pop();
        showDialog<void>(context: context, builder: (_) => const HelpDialog());
      },
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 250,
              decoration: BoxDecoration(
                color: pal.surface,
                border: Border(right: BorderSide(color: pal.border)),
              ),
              child: SafeArea(child: nav(closeOnTap: false)),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'NULL//CIPHER',
          style: TextStyle(
            color: pal.accent,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: ref.t('Ajuda', 'Help'),
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const HelpDialog(),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: pal.surface,
        child: SafeArea(child: nav(closeOnTap: true)),
      ),
      body: child,
    );
  }
}

class _NavList extends ConsumerWidget {
  const _NavList({
    required this.index,
    required this.onSelect,
    required this.onHelp,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = Pal.of(context);
    final en = ref.isEn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NULL//CIPHER',
                style: TextStyle(
                  color: pal.accent,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ref.t('kit de segurança v1.0', 'security toolkit v1.0'),
                style: TextStyle(color: pal.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              for (var i = 0; i < destinations.length; i++)
                _NavTile(
                  icon: destinations[i].icon,
                  label: destinations[i].label.of(en),
                  selected: i == index,
                  onTap: () => onSelect(i),
                ),
              _NavTile(
                icon: Icons.help_outline_rounded,
                label: ref.t('Ajuda (man)', 'Help (man)'),
                selected: false,
                onTap: onHelp,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            ref.t(
              '100% local: sem login, sem dados salvos.',
              '100% local: no login, no saved data.',
            ),
            style: TextStyle(color: pal.muted, fontSize: 11, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected
            ? pal.accent.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: selected ? pal.accent : pal.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: selected ? pal.accent : pal.text,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected) Text('>', style: TextStyle(color: pal.accent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
