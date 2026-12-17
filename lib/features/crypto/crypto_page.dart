import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/bi.dart';
import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/cipher_algos.dart';
import '../../widgets/lab_widgets.dart';

class CryptoPage extends ConsumerStatefulWidget {
  const CryptoPage({super.key});

  @override
  ConsumerState<CryptoPage> createState() => _CryptoPageState();
}

class _CryptoPageState extends ConsumerState<CryptoPage> {
  static const _labels = <CipherKind, Bi>{
    CipherKind.caesar: Bi('Caesar', 'Caesar'),
    CipherKind.rot13: Bi('ROT13', 'ROT13'),
    CipherKind.vigenere: Bi('Vigenère', 'Vigenère'),
    CipherKind.xor: Bi('XOR', 'XOR'),
    CipherKind.base64: Bi('Base64', 'Base64'),
    CipherKind.hex: Bi('Hex', 'Hex'),
    CipherKind.binary: Bi('Binário', 'Binary'),
  };

  static const _info = <CipherKind, Bi>{
    CipherKind.caesar: Bi(
      'Troca cada letra por outra N posições à frente no alfabeto. Só há 25 chaves possíveis: quebra por força bruta em segundos.',
      'Shifts each letter N positions ahead in the alphabet. Only 25 possible keys: brute-forced in seconds.',
    ),
    CipherKind.rot13: Bi(
      'Caesar com deslocamento fixo de 13: aplicar duas vezes devolve o texto original. Serve para ofuscar, não para proteger.',
      'Caesar with a fixed shift of 13: applying it twice returns the original. It obscures, it does not protect.',
    ),
    CipherKind.vigenere: Bi(
      'Usa uma palavra-chave que muda o deslocamento a cada letra. Mais forte que Caesar, mas ainda quebrável por análise de frequência.',
      'Uses a keyword that changes the shift on each letter. Stronger than Caesar, but still breakable with frequency analysis.',
    ),
    CipherKind.xor: Bi(
      'Combina cada byte com a chave repetida. É a base de muitas cifras modernas, mas chave curta e repetida é fraca. Saída em hexadecimal.',
      'Combines each byte with the repeating key. It underpins many modern ciphers, but a short repeated key is weak. Output in hex.',
    ),
    CipherKind.base64: Bi(
      'Codificação, não criptografia: qualquer pessoa reverte. Serve para transportar bytes como texto.',
      'Encoding, not encryption: anyone can reverse it. It carries bytes as text.',
    ),
    CipherKind.hex: Bi(
      'Cada byte vira dois dígitos hexadecimais. Codificação, não criptografia.',
      'Each byte becomes two hex digits. Encoding, not encryption.',
    ),
    CipherKind.binary: Bi(
      'Cada byte vira 8 bits. Codificação, não criptografia.',
      'Each byte becomes 8 bits. Encoding, not encryption.',
    ),
  };

  CipherKind _kind = CipherKind.caesar;
  bool _encode = true;
  int _shift = 3;
  final _input = TextEditingController(text: 'Hello, NULL//CIPHER!');
  final _key = TextEditingController(text: 'KEY');

  @override
  void dispose() {
    _input.dispose();
    _key.dispose();
    super.dispose();
  }

  bool get _needsKey => _kind == CipherKind.vigenere || _kind == CipherKind.xor;

  ({String text, String? error}) _compute(bool en) {
    try {
      final out = Ciphers.run(
        _kind,
        _input.text,
        encode: _encode,
        key: _key.text,
        shift: _shift,
      );
      return (text: out, error: null);
    } on CipherError catch (e) {
      return (text: '', error: Ciphers.message(e.code, en));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final en = ref.isEn;
    final result = _compute(en);
    final showBrute =
        _kind == CipherKind.caesar && !_encode && _input.text.isNotEmpty;

    return LabPage(
      cmd: 'crypto --lab',
      title: 'Crypto Lab',
      subtitle: ref.t(
        'Cifre e decifre texto com cifras clássicas e codificações. Tudo é calculado no seu navegador.',
        'Encrypt and decrypt text with classic ciphers and encodings. Everything is computed in your browser.',
      ),
      children: [
        TermCard(
          title: ref.t('algoritmo', 'algorithm'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in CipherKind.values)
                    ChoiceChip(
                      label: Text(_labels[k]!.of(en)),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _info[_kind]!.of(en),
                style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
              ),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: Text(
                      ref.t('Cifrar / codificar', 'Encrypt / encode'),
                    ),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.lock_open_rounded),
                    label: Text(
                      ref.t('Decifrar / decodificar', 'Decrypt / decode'),
                    ),
                  ),
                ],
                selected: {_encode},
                onSelectionChanged: (s) => setState(() => _encode = s.first),
              ),
            ],
          ),
        ),
        TermCard(
          title: ref.t('entrada', 'input'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _input,
                minLines: 3,
                maxLines: 6,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _encode
                      ? ref.t('Texto original', 'Plain text')
                      : ref.t(
                          'Texto cifrado ou codificado',
                          'Cipher or encoded text',
                        ),
                ),
              ),
              if (_kind == CipherKind.caesar) ...[
                const SizedBox(height: 12),
                Text(
                  '${ref.t('Deslocamento', 'Shift')}: $_shift',
                  style: TextStyle(color: pal.muted),
                ),
                Slider(
                  value: _shift.toDouble(),
                  min: 1,
                  max: 25,
                  divisions: 24,
                  label: '$_shift',
                  onChanged: (v) => setState(() => _shift = v.round()),
                ),
              ],
              if (_needsKey) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _key,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: ref.t('Chave', 'Key'),
                    prefixIcon: const Icon(Icons.key_rounded),
                  ),
                ),
              ],
            ],
          ),
        ),
        TermCard(
          title: ref.t('saída', 'output'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.error != null)
                Text(result.error!, style: TextStyle(color: pal.danger))
              else
                CopyBox(
                  label: ref.t('Resultado', 'Result'),
                  value: result.text,
                ),
              OutlinedButton.icon(
                onPressed: result.text.isEmpty
                    ? null
                    : () => setState(() {
                        _input.text = result.text;
                        _encode = !_encode;
                      }),
                icon: const Icon(Icons.swap_vert_rounded),
                label: Text(
                  ref.t(
                    'Usar saída como entrada (inverter)',
                    'Use output as input (swap)',
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showBrute)
          TermCard(
            title: ref.t('força bruta (25 chaves)', 'brute force (25 keys)'),
            child: SelectableText(
              [
                for (var i = 0; i < 25; i++)
                  '${(i + 1).toString().padLeft(2, '0')}: ${Ciphers.caesarBrute(_input.text)[i]}',
              ].join('\n'),
              style: const TextStyle(height: 1.6),
            ),
          ),
      ],
    );
  }
}
