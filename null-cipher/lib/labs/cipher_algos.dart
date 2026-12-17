import 'dart:convert';

import '../core/i18n/bi.dart';

enum CipherKind { caesar, rot13, vigenere, xor, base64, hex, binary }

enum CipherErrorCode { needKey, needLetterKey, badInput }

class CipherError implements Exception {
  const CipherError(this.code);

  final CipherErrorCode code;
}

abstract final class Ciphers {
  static const _messages = <CipherErrorCode, Bi>{
    CipherErrorCode.needKey: Bi('Informe uma chave.', 'Enter a key.'),
    CipherErrorCode.needLetterKey: Bi(
      'A chave precisa ter ao menos uma letra (A-Z).',
      'The key needs at least one letter (A-Z).',
    ),
    CipherErrorCode.badInput: Bi(
      'Entrada inválida para decodificar este formato.',
      'Invalid input for decoding this format.',
    ),
  };

  static String message(CipherErrorCode code, bool english) =>
      _messages[code]!.of(english);

  static String run(
    CipherKind kind,
    String input, {
    required bool encode,
    String key = '',
    int shift = 3,
  }) {
    if (input.isEmpty) return '';
    switch (kind) {
      case CipherKind.caesar:
        return caesar(input, encode ? shift : -shift);
      case CipherKind.rot13:
        return caesar(input, 13);
      case CipherKind.vigenere:
        return vigenere(input, key, encode);
      case CipherKind.xor:
        return xor(input, key, encode);
      case CipherKind.base64:
        return encode ? base64Encode(utf8.encode(input)) : _base64Decode(input);
      case CipherKind.hex:
        return encode
            ? hexEncode(utf8.encode(input))
            : utf8.decode(hexDecode(input), allowMalformed: true);
      case CipherKind.binary:
        return encode
            ? binaryEncode(utf8.encode(input))
            : utf8.decode(binaryDecode(input), allowMalformed: true);
    }
  }

  static String caesar(String s, int shift) {
    final k = ((shift % 26) + 26) % 26;
    final out = StringBuffer();
    for (final r in s.runes) {
      if (r >= 65 && r <= 90) {
        out.writeCharCode((r - 65 + k) % 26 + 65);
      } else if (r >= 97 && r <= 122) {
        out.writeCharCode((r - 97 + k) % 26 + 97);
      } else {
        out.writeCharCode(r);
      }
    }
    return out.toString();
  }

  /// Todas as 25 rotações possíveis (para "quebrar" um Caesar).
  static List<String> caesarBrute(String s) => [
    for (var i = 1; i <= 25; i++) caesar(s, -i),
  ];

  static String vigenere(String s, String key, bool encode) {
    final k = <int>[];
    for (final r in key.runes) {
      if (r >= 65 && r <= 90) {
        k.add(r - 65);
      } else if (r >= 97 && r <= 122) {
        k.add(r - 97);
      }
    }
    if (k.isEmpty) throw const CipherError(CipherErrorCode.needLetterKey);
    final out = StringBuffer();
    var i = 0;
    for (final r in s.runes) {
      final upper = r >= 65 && r <= 90;
      final lower = r >= 97 && r <= 122;
      if (upper || lower) {
        final base = upper ? 65 : 97;
        final shift = k[i % k.length];
        i++;
        final d = encode ? shift : -shift;
        out.writeCharCode((r - base + d + 26) % 26 + base);
      } else {
        out.writeCharCode(r);
      }
    }
    return out.toString();
  }

  static String xor(String s, String key, bool encode) {
    if (key.isEmpty) throw const CipherError(CipherErrorCode.needKey);
    final k = utf8.encode(key);
    final data = encode ? utf8.encode(s) : hexDecode(s);
    final out = <int>[
      for (var i = 0; i < data.length; i++) data[i] ^ k[i % k.length],
    ];
    return encode ? hexEncode(out) : utf8.decode(out, allowMalformed: true);
  }

  static String hexEncode(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');

  static List<int> hexDecode(String s) {
    final clean = s.replaceAll(RegExp(r'\s+'), '').replaceAll('0x', '');
    if (clean.isEmpty ||
        clean.length.isOdd ||
        !RegExp(r'^[0-9a-fA-F]+$').hasMatch(clean)) {
      throw const CipherError(CipherErrorCode.badInput);
    }
    return [
      for (var i = 0; i < clean.length; i += 2)
        int.parse(clean.substring(i, i + 2), radix: 16),
    ];
  }

  static String binaryEncode(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join(' ');

  static List<int> binaryDecode(String s) {
    final clean = s.replaceAll(RegExp(r'\s+'), '');
    if (clean.isEmpty ||
        clean.length % 8 != 0 ||
        !RegExp(r'^[01]+$').hasMatch(clean)) {
      throw const CipherError(CipherErrorCode.badInput);
    }
    return [
      for (var i = 0; i < clean.length; i += 8)
        int.parse(clean.substring(i, i + 8), radix: 2),
    ];
  }

  static String _base64Decode(String s) {
    try {
      final clean = s.replaceAll(RegExp(r'\s+'), '');
      return utf8.decode(
        base64.decode(base64.normalize(clean)),
        allowMalformed: true,
      );
    } on FormatException {
      throw const CipherError(CipherErrorCode.badInput);
    }
  }
}
