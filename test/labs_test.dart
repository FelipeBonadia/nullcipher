import 'package:flutter_test/flutter_test.dart';
import 'package:null_cipher/labs/cipher_algos.dart';
import 'package:null_cipher/labs/hash_tools.dart';
import 'package:null_cipher/labs/net_tools.dart';
import 'package:null_cipher/labs/password_tools.dart';
import 'package:null_cipher/labs/terminal_engine.dart';

void main() {
  group('Ciphers', () {
    test('caesar', () {
      expect(Ciphers.caesar('Hello, World!', 3), 'Khoor, Zruog!');
      expect(Ciphers.caesar('Khoor, Zruog!', -3), 'Hello, World!');
    });

    test('rot13 é involutivo', () {
      final once = Ciphers.run(CipherKind.rot13, 'NULL//CIPHER', encode: true);
      expect(Ciphers.run(CipherKind.rot13, once, encode: true), 'NULL//CIPHER');
    });

    test('vigenere', () {
      expect(Ciphers.vigenere('ATTACKATDAWN', 'LEMON', true), 'LXFOPVEFRNHR');
      expect(Ciphers.vigenere('LXFOPVEFRNHR', 'LEMON', false), 'ATTACKATDAWN');
    });

    test('xor ida e volta', () {
      final enc = Ciphers.xor('segredo', 'KEY', true);
      expect(Ciphers.xor(enc, 'KEY', false), 'segredo');
    });

    test('codificações', () {
      expect(Ciphers.run(CipherKind.base64, 'Hello', encode: true), 'SGVsbG8=');
      expect(
        Ciphers.run(CipherKind.base64, 'SGVsbG8=', encode: false),
        'Hello',
      );
      expect(Ciphers.run(CipherKind.hex, 'Hi', encode: true), '48 69');
      expect(Ciphers.run(CipherKind.binary, 'A', encode: true), '01000001');
      expect(Ciphers.run(CipherKind.binary, '01000001', encode: false), 'A');
    });

    test('erros', () {
      expect(
        () => Ciphers.run(CipherKind.xor, 'a', encode: true),
        throwsA(isA<CipherError>()),
      );
      expect(
        () => Ciphers.run(CipherKind.hex, 'zz', encode: false),
        throwsA(isA<CipherError>()),
      );
    });
  });

  group('Hash', () {
    test('valores conhecidos', () {
      expect(HashTools.md5Hex('abc'), '900150983cd24fb0d6963f7d28e17f72');
      expect(
        HashTools.sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('avalanche: ~metade dos bits muda', () {
      final diff = HashTools.bitDiff(
        HashTools.sha256Bytes('null-cipher'),
        HashTools.sha256Bytes('null-cipher!'),
      );
      expect(diff, inInclusiveRange(90, 166));
    });
  });

  group('Rede', () {
    test('/24', () {
      final r = NetTools.parse('192.168.10.37/24')!;
      expect(NetTools.fmt(r.network), '192.168.10.0');
      expect(NetTools.fmt(r.broadcast), '192.168.10.255');
      expect(NetTools.fmt(r.mask), '255.255.255.0');
      expect(r.usable, 254);
    });

    test('/30 e bordas', () {
      final r = NetTools.parse('10.0.0.5/30')!;
      expect(NetTools.fmt(r.network), '10.0.0.4');
      expect(NetTools.fmt(r.broadcast), '10.0.0.7');
      expect(r.usable, 2);
      expect(NetTools.parse('10.0.0.1/0')!.total, 4294967296);
      expect(NetTools.parse('300.1.1.1/24'), isNull);
      expect(NetTools.parse('10.0.0.1/33'), isNull);
    });
  });

  group('Senha', () {
    test('senha comum é muito fraca', () {
      final r = PasswordTools.analyze('123456');
      expect(r.issues, contains(PwIssue.common));
      expect(r.strength, Strength.veryWeak);
    });

    test('senha longa e aleatória é forte', () {
      final r = PasswordTools.analyze('vK7#pQ2!xR9\$mZ4wL8@t');
      expect(r.strength.index, greaterThanOrEqualTo(Strength.strong.index));
    });

    test('gerador respeita o tamanho', () {
      expect(PasswordTools.generate(24).length, 24);
    });
  });

  group('Terminal', () {
    test('hash e cidr', () {
      final h = TerminalEngine.run('hash abc', en: true, history: []);
      expect(h.lines.length, 3);
      final c = TerminalEngine.run(
        'cidr 192.168.0.10/24',
        en: true,
        history: [],
      );
      expect(c.lines.first.text, contains('192.168.0.0/24'));
    });

    test('encode caesar e comando inexistente', () {
      final e = TerminalEngine.run(
        'encode caesar 3 abc',
        en: true,
        history: [],
      );
      expect(e.lines.first.text, 'def');
      final x = TerminalEngine.run('foo', en: true, history: []);
      expect(x.lines.first.kind, LineKind.err);
    });
  });
}
