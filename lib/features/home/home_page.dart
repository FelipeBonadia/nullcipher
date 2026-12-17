import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/bi.dart';
import '../../core/i18n/tr.dart';
import '../../core/routing/destinations.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/lab_widgets.dart';
import '../../widgets/matrix_rain.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _boot = <Bi>[
    Bi(
      '[ OK ] carregando módulos criptográficos...',
      '[ OK ] loading cryptographic modules...',
    ),
    Bi(
      '[ OK ] sandbox local ativo: nada sai do navegador',
      '[ OK ] local sandbox active: nothing leaves the browser',
    ),
    Bi(
      '[ OK ] login e armazenamento desativados',
      '[ OK ] login and storage disabled',
    ),
    Bi('[ OK ] 6 labs + terminal prontos', '[ OK ] 6 labs + terminal ready'),
    Bi(
      '[ !! ] modo defensivo: use só em sistemas seus ou autorizados',
      '[ !! ] defensive mode: use only on your own or authorized systems',
    ),
  ];

  Timer? _typing;
  Timer? _blink;
  int _shown = 0;
  bool _cursor = true;

  @override
  void initState() {
    super.initState();
    _typing = Timer.periodic(const Duration(milliseconds: 380), (t) {
      if (!mounted) return;
      if (_shown >= _boot.length) {
        t.cancel();
        return;
      }
      setState(() => _shown++);
    });
    _blink = Timer.periodic(const Duration(milliseconds: 530), (_) {
      if (mounted) setState(() => _cursor = !_cursor);
    });
  }

  @override
  void dispose() {
    _typing?.cancel();
    _blink?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final rain = ref.watch(settingsProvider.select((s) => s.rain));
    final labs = destinations.where(
      (d) => d.route != '/home' && d.route != '/settings',
    );

    return Stack(
      children: [
        if (rain)
          Positioned.fill(
            child: IgnorePointer(
              child: MatrixRain(
                color: pal.accent,
                opacity: pal.dark ? 0.28 : 0.14,
              ),
            ),
          ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'NULL//CIPHER',
                      style: TextStyle(
                        color: pal.accent,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ref.t(
                        'Kit de ferramentas de segurança que roda 100% no seu navegador.',
                        'Security toolkit that runs 100% in your browser.',
                      ),
                      style: TextStyle(
                        color: pal.muted,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TermCard(
                      title: 'boot',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < _shown; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                ref.b(_boot[i]),
                                style: TextStyle(
                                  color: _boot[i].pt.startsWith('[ !!')
                                      ? pal.warn
                                      : pal.muted,
                                ),
                              ),
                            ),
                          Text(
                            'root@null-cipher:~\$ ./start --defensive'
                            '${_cursor ? ' █' : ''}',
                            style: TextStyle(
                              color: pal.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      ref.t('// ESCOLHA UM LAB', '// PICK A LAB'),
                      style: TextStyle(
                        color: pal.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols = c.maxWidth > 900
                            ? 3
                            : c.maxWidth > 560
                            ? 2
                            : 1;
                        final w = (c.maxWidth - 14 * (cols - 1)) / cols;
                        return Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            for (final d in labs)
                              SizedBox(
                                width: w,
                                child: _LabCard(dest: d),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LabCard extends ConsumerWidget {
  const _LabCard({required this.dest});

  final Dest dest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = Pal.of(context);
    return Material(
      color: pal.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: pal.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.go(dest.route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(dest.icon, color: pal.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '\$ ${dest.cmd}',
                      style: TextStyle(color: pal.muted, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                ref.b(dest.label),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ref.b(dest.desc),
                style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
