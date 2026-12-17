import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/password_tools.dart';
import '../../widgets/lab_widgets.dart';

class PasswordPage extends ConsumerStatefulWidget {
  const PasswordPage({super.key});

  @override
  ConsumerState<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends ConsumerState<PasswordPage> {
  final _input = TextEditingController();
  bool _hidden = true;
  int _length = 20;
  bool _symbols = true;
  String _generated = '';

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Color _strengthColor(Strength s, Pal pal) => switch (s) {
    Strength.veryWeak => pal.danger,
    Strength.weak => pal.danger,
    Strength.fair => pal.warn,
    Strength.strong => pal.ok,
    Strength.excellent => pal.ok,
  };

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final en = ref.isEn;
    final report = PasswordTools.analyze(_input.text);
    final color = _strengthColor(report.strength, pal);

    return LabPage(
      cmd: 'password --lab',
      title: 'Password Lab',
      subtitle: ref.t(
        'Veja quanto uma senha resiste a ataques de força bruta. A análise acontece só no seu navegador: nada é enviado nem salvo.',
        'See how well a password resists brute-force attacks. The analysis happens only in your browser: nothing is sent or saved.',
      ),
      children: [
        TermCard(
          title: ref.t('senha', 'password'),
          child: TextField(
            controller: _input,
            obscureText: _hidden,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: ref.t(
                'Digite uma senha para analisar',
                'Type a password to analyze',
              ),
              prefixIcon: const Icon(Icons.key_rounded),
              suffixIcon: IconButton(
                tooltip: ref.t('Mostrar/ocultar', 'Show/hide'),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              ),
            ),
          ),
        ),
        if (!report.isEmpty) ...[
          TermCard(
            title: ref.t('análise', 'analysis'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Tag(
                      PasswordTools.strengthLabel(report.strength, en),
                      color,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${report.bits.toStringAsFixed(1)} bits',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (report.bits / 100).clamp(0.02, 1.0).toDouble(),
                    minHeight: 10,
                    color: color,
                    backgroundColor: pal.raised,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 20,
                  runSpacing: 6,
                  children: [
                    Text(
                      '${ref.t('Tamanho', 'Length')}: ${report.length}',
                      style: TextStyle(color: pal.muted),
                    ),
                    Text(
                      '${ref.t('Alfabeto', 'Charset')}: ${report.pool}',
                      style: TextStyle(color: pal.muted),
                    ),
                    Text(
                      '${ref.t('Entropia bruta', 'Raw entropy')}: ${report.rawBits.toStringAsFixed(1)} bits',
                      style: TextStyle(color: pal.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TermCard(
            title: ref.t(
              'tempo estimado para quebrar',
              'estimated time to crack',
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in PasswordTools.scenarios)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            s.name.of(en),
                            style: TextStyle(color: pal.muted),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            PasswordTools.formatDuration(
                              PasswordTools.crackSeconds(report.bits, s.rate),
                              en,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  ref.t(
                    'Estimativa teórica (metade do espaço de busca). Contra hashes lentos como argon2 ou bcrypt, a quebra é milhares de vezes mais lenta.',
                    'Theoretical estimate (half the search space). Against slow hashes like argon2 or bcrypt, cracking is thousands of times slower.',
                  ),
                  style: TextStyle(color: pal.muted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          if (report.issues.isNotEmpty)
            TermCard(
              title: ref.t('alertas', 'warnings'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final i in report.issues)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: pal.warn,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              PasswordTools.issueText[i]!.of(en),
                              style: const TextStyle(height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
        TermCard(
          title: ref.t('gerador', 'generator'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ref.t('Tamanho', 'Length')}: $_length',
                style: TextStyle(color: pal.muted),
              ),
              Slider(
                value: _length.toDouble(),
                min: 8,
                max: 40,
                divisions: 32,
                label: '$_length',
                onChanged: (v) => setState(() => _length = v.round()),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(ref.t('Incluir símbolos', 'Include symbols')),
                value: _symbols,
                onChanged: (v) => setState(() => _symbols = v),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => setState(() {
                  _generated = PasswordTools.generate(
                    _length,
                    symbols: _symbols,
                  );
                }),
                icon: const Icon(Icons.casino_rounded),
                label: Text(
                  ref.t('Gerar senha forte', 'Generate strong password'),
                ),
              ),
              const SizedBox(height: 12),
              if (_generated.isNotEmpty) ...[
                CopyBox(
                  label: ref.t(
                    'Senha gerada (aleatória segura)',
                    'Generated password (secure random)',
                  ),
                  value: _generated,
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _input.text = _generated),
                  icon: const Icon(Icons.analytics_outlined),
                  label: Text(
                    ref.t('Analisar esta senha', 'Analyze this password'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
