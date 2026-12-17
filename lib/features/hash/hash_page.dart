import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/hash_tools.dart';
import '../../widgets/lab_widgets.dart';

class HashPage extends ConsumerStatefulWidget {
  const HashPage({super.key});

  @override
  ConsumerState<HashPage> createState() => _HashPageState();
}

class _HashPageState extends ConsumerState<HashPage> {
  final _input = TextEditingController(text: 'null-cipher');
  final _other = TextEditingController(text: 'null-cipher!');

  @override
  void dispose() {
    _input.dispose();
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final a = HashTools.sha256Hex(_input.text);
    final b = HashTools.sha256Hex(_other.text);
    final diffBits = HashTools.bitDiff(
      HashTools.sha256Bytes(_input.text),
      HashTools.sha256Bytes(_other.text),
    );
    final pct = diffBits / 256;
    final same = _input.text == _other.text;

    List<InlineSpan> spans(String hex, String other) => [
      for (var i = 0; i < hex.length; i++)
        TextSpan(
          text: hex[i],
          style: hex[i] == other[i]
              ? null
              : TextStyle(color: pal.danger, fontWeight: FontWeight.w800),
        ),
    ];

    return LabPage(
      cmd: 'hash --lab',
      title: 'Hash Lab',
      subtitle: ref.t(
        'Um hash é uma impressão digital: o mesmo texto sempre gera o mesmo resultado, e não dá para voltar ao original.',
        'A hash is a fingerprint: the same text always yields the same result, and you cannot go back to the original.',
      ),
      children: [
        TermCard(
          title: ref.t('texto', 'text'),
          child: TextField(
            controller: _input,
            minLines: 2,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: ref.t(
                'Digite algo para gerar o hash',
                'Type something to hash',
              ),
            ),
          ),
        ),
        TermCard(
          title: ref.t('resultados', 'results'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CopyBox(
                label: 'MD5 (128 bits)',
                value: HashTools.md5Hex(_input.text),
              ),
              CopyBox(
                label: 'SHA-1 (160 bits)',
                value: HashTools.sha1Hex(_input.text),
              ),
              CopyBox(label: 'SHA-256 (256 bits)', value: a),
              Text(
                ref.t(
                  'MD5 e SHA-1 têm colisões conhecidas: ainda servem para checagem de integridade simples, mas não para segurança. Para senhas, use argon2id, bcrypt ou scrypt (hashes lentos, com salt).',
                  'MD5 and SHA-1 have known collisions: fine for simple integrity checks, not for security. For passwords use argon2id, bcrypt or scrypt (slow, salted hashes).',
                ),
                style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
              ),
            ],
          ),
        ),
        TermCard(
          title: ref.t('efeito avalanche', 'avalanche effect'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.t(
                  'Altere uma única letra no segundo texto e compare os SHA-256. Um bom hash muda cerca de 50% dos bits.',
                  'Change a single letter in the second text and compare the SHA-256. A good hash flips about 50% of the bits.',
                ),
                style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _other,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: ref.t('Segundo texto (B)', 'Second text (B)'),
                ),
              ),
              const SizedBox(height: 14),
              Text('A', style: TextStyle(color: pal.muted, fontSize: 11)),
              SelectableText(a),
              const SizedBox(height: 8),
              Text('B', style: TextStyle(color: pal.muted, fontSize: 11)),
              SelectableText.rich(TextSpan(children: spans(b, a))),
              const SizedBox(height: 16),
              Text(
                same
                    ? ref.t(
                        'Textos idênticos: 0 bits diferentes.',
                        'Identical texts: 0 bits differ.',
                      )
                    : '$diffBits ${ref.t('de 256 bits diferentes', 'of 256 bits differ')} (${(pct * 100).toStringAsFixed(1)}%)',
                style: TextStyle(
                  color: pal.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 10,
                  color: pal.accent,
                  backgroundColor: pal.raised,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
