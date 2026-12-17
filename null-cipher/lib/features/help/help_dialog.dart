import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';

class HelpDialog extends ConsumerWidget {
  const HelpDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pal = Pal.of(context);

    Widget section(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: pal.accent,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(height: 1.5)),
        ],
      ),
    );

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: pal.surface,
      title: Text(
        'man null-cipher',
        style: TextStyle(color: pal.accent, fontWeight: FontWeight.w800),
      ),
      scrollable: true,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            section(
              ref.t('NOME', 'NAME'),
              ref.t(
                'NULL//CIPHER: kit de ferramentas de segurança, educacional e defensivo.',
                'NULL//CIPHER: educational and defensive security toolkit.',
              ),
            ),
            section(
              ref.t('LABS', 'LABS'),
              ref.t(
                'Crypto: cifras e codificações. Hash: MD5, SHA-1, SHA-256 e efeito avalanche. Password: entropia e gerador. Network: CIDR e portas. Wiki: glossário e OWASP Top 10. Terminal: tudo isso por comandos (digite help).',
                'Crypto: ciphers and encodings. Hash: MD5, SHA-1, SHA-256 and avalanche effect. Password: entropy and generator. Network: CIDR and ports. Wiki: glossary and OWASP Top 10. Terminal: all of it through commands (type help).',
              ),
            ),
            section(
              ref.t('PRIVACIDADE', 'PRIVACY'),
              ref.t(
                'Tudo roda no seu navegador. Não há login, nada é enviado a servidores e nada é salvo: ao recarregar, o site volta ao estado inicial.',
                'Everything runs in your browser. There is no login, nothing is sent to servers and nothing is saved: on reload the site returns to its initial state.',
              ),
            ),
            section(
              ref.t('USO RESPONSÁVEL', 'RESPONSIBLE USE'),
              ref.t(
                'Estude e pratique apenas em sistemas seus ou com autorização por escrito. Este kit não faz varredura, exploração nem ataques.',
                'Study and practice only on your own systems or with written authorization. This kit performs no scanning, exploitation or attacks.',
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(ref.t('Fechar', 'Close')),
        ),
      ],
    );
  }
}
