import 'cipher_algos.dart';
import 'hash_tools.dart';
import 'net_tools.dart';
import 'password_tools.dart';
import 'wiki_data.dart';

enum LineKind { out, ok, err, info, input }

class TermLine {
  const TermLine(this.text, [this.kind = LineKind.out]);

  final String text;
  final LineKind kind;
}

class TermResult {
  const TermResult(this.lines, {this.clear = false, this.navigateTo});

  final List<TermLine> lines;
  final bool clear;
  final String? navigateTo;
}

/// Interpretador do terminal falso. Só chama as mesmas funções dos labs:
/// nada de rede, nada de execução real.
abstract final class TerminalEngine {
  static const labs = <String, String>{
    'crypto': '/crypto',
    'hash': '/hash',
    'password': '/password',
    'network': '/network',
    'wiki': '/wiki',
    'settings': '/settings',
    'home': '/home',
  };

  static (String, String) _split(String s) {
    final m = RegExp(r'^(\S+)\s*(.*)$', dotAll: true).firstMatch(s.trim());
    if (m == null) return ('', '');
    return (m.group(1)!, m.group(2)!);
  }

  static TermResult _err(String text) =>
      TermResult([TermLine(text, LineKind.err)]);

  static TermResult _lines(
    List<String> lines, [
    LineKind kind = LineKind.out,
  ]) => TermResult([for (final l in lines) TermLine(l, kind)]);

  static List<TermLine> banner(bool en) => [
    const TermLine('╔════════════════════════════════════╗', LineKind.ok),
    const TermLine('║   NULL//CIPHER  ::  terminal v1.0  ║', LineKind.ok),
    const TermLine('╚════════════════════════════════════╝', LineKind.ok),
    TermLine(
      en
          ? 'Sandbox terminal. Type "help" to list commands. Nothing leaves your browser.'
          : 'Terminal sandbox. Digite "help" para listar os comandos. Nada sai do seu navegador.',
      LineKind.info,
    ),
  ];

  static TermResult run(
    String raw, {
    required bool en,
    required List<String> history,
  }) {
    final line = raw.trim();
    if (line.isEmpty) return const TermResult([]);
    final (cmd, rest) = _split(line);

    switch (cmd.toLowerCase()) {
      case 'help':
      case '?':
        return _help(en);
      case 'clear':
      case 'cls':
        return const TermResult([], clear: true);
      case 'ls':
        return _lines([
          'crypto/  hash/  password/  network/  wiki/  settings/',
        ]);
      case 'open':
      case 'cd':
        final target = rest.trim().toLowerCase().replaceAll('/', '');
        final route = labs[target];
        if (route == null) {
          return _err(
            en
                ? 'unknown lab: "$target". Try: ${labs.keys.join(', ')}'
                : 'lab desconhecido: "$target". Tente: ${labs.keys.join(', ')}',
          );
        }
        return TermResult([
          TermLine(
            en ? 'opening $target...' : 'abrindo $target...',
            LineKind.info,
          ),
        ], navigateTo: route);
      case 'whoami':
        return _lines([
          en
              ? 'guest@null-cipher (local sandbox, no privileges)'
              : 'guest@null-cipher (sandbox local, sem privilégios)',
        ]);
      case 'about':
        return _lines([
          'NULL//CIPHER v1.0',
          en
              ? 'Defensive and educational security toolkit.'
              : 'Kit de segurança defensivo e educacional.',
          en
              ? 'Runs entirely in the browser. No login, no storage, no network calls.'
              : 'Roda inteiro no navegador. Sem login, sem armazenamento, sem chamadas de rede.',
        ], LineKind.info);
      case 'date':
        return _lines([DateTime.now().toIso8601String()]);
      case 'echo':
        return _lines([rest]);
      case 'history':
        return _lines([
          for (var i = 0; i < history.length; i++) ' ${i + 1}  ${history[i]}',
        ]);
      case 'hash':
        if (rest.isEmpty) return _err('usage: hash <text>');
        return _lines([
          'MD5     ${HashTools.md5Hex(rest)}',
          'SHA-1   ${HashTools.sha1Hex(rest)}',
          'SHA-256 ${HashTools.sha256Hex(rest)}',
        ], LineKind.ok);
      case 'encode':
        return _cipher(rest, true, en);
      case 'decode':
        return _cipher(rest, false, en);
      case 'entropy':
        return _entropy(rest, en);
      case 'cidr':
        return _cidr(rest, en);
      case 'port':
        return _port(rest, en);
      case 'wiki':
        return _wiki(rest, en);
      case 'sudo':
        return _lines([
          en
              ? 'guest is not in the sudoers file. This incident will be reported.'
              : 'guest não está no arquivo sudoers. Este incidente será reportado.',
          en
              ? '(just kidding: nothing is sent anywhere)'
              : '(brincadeira: nada é enviado a lugar nenhum)',
        ], LineKind.err);
      case 'nmap':
      case 'sqlmap':
      case 'hydra':
      case 'metasploit':
      case 'msfconsole':
        return _lines([
          en ? 'This kit is defensive: no real scanner or exploit here.' : 'Este kit é defensivo: sem scanner nem exploit de verdade aqui.',
          en
              ? 'Try: port 22, cidr 192.168.0.10/24, entropy <password>'
              : 'Tente: port 22, cidr 192.168.0.10/24, entropy <senha>',
        ], LineKind.info);
      default:
        return _err(
          en
              ? 'command not found: $cmd (type "help")'
              : 'comando não encontrado: $cmd (digite "help")',
        );
    }
  }

  static TermResult _help(bool en) => _lines([
    en ? 'available commands:' : 'comandos disponíveis:',
    '  help                          ${en ? 'this help' : 'esta ajuda'}',
    '  ls                            ${en ? 'list labs' : 'lista os labs'}',
    '  open <lab>                    ${en ? 'open a lab' : 'abre um lab'} (${labs.keys.join(', ')})',
    '  hash <text>                   MD5, SHA-1, SHA-256',
    '  encode <algo> [key] <text>    ${en ? 'encode / encrypt' : 'codifica / cifra'}',
    '  decode <algo> [key] <text>    ${en ? 'decode / decrypt' : 'decodifica / decifra'}',
    '                                algos: base64 hex bin rot13 caesar vigenere xor',
    '                                caesar: encode caesar 3 hello',
    '                                vigenere/xor: encode xor KEY hello',
    '  entropy <password>            ${en ? 'entropy and crack time' : 'entropia e tempo de quebra'}',
    '  cidr <ip/prefix>              ${en ? 'subnet calculator' : 'calculadora de sub-rede'}',
    '  port <number>                 ${en ? 'known port lookup' : 'consulta de porta conhecida'}',
    '  wiki [term]                   ${en ? 'security glossary' : 'glossário de segurança'}',
    '  history | clear | whoami | about | date | echo',
  ], LineKind.info);

  static TermResult _cipher(String rest, bool encode, bool en) {
    final verb = encode ? 'encode' : 'decode';
    final (algo, r1) = _split(rest);
    final usage = 'usage: $verb <base64|hex|bin|rot13|caesar|vigenere|xor> ...';
    if (algo.isEmpty) return _err(usage);
    final kind = switch (algo.toLowerCase()) {
      'caesar' => CipherKind.caesar,
      'rot13' => CipherKind.rot13,
      'vigenere' || 'vigenère' => CipherKind.vigenere,
      'xor' => CipherKind.xor,
      'base64' || 'b64' => CipherKind.base64,
      'hex' => CipherKind.hex,
      'bin' || 'binary' => CipherKind.binary,
      _ => null,
    };
    if (kind == null) return _err(usage);
    try {
      var result = '';
      switch (kind) {
        case CipherKind.caesar:
          {
            final (n, text) = _split(r1);
            final shift = int.tryParse(n);
            if (shift == null)
              return _err('usage: $verb caesar <shift> <text>');
            result = Ciphers.run(kind, text, encode: encode, shift: shift);
          }
        case CipherKind.vigenere:
        case CipherKind.xor:
          {
            final (key, text) = _split(r1);
            result = Ciphers.run(kind, text, encode: encode, key: key);
          }
        case CipherKind.rot13:
        case CipherKind.base64:
        case CipherKind.hex:
        case CipherKind.binary:
          result = Ciphers.run(kind, r1, encode: encode);
      }
      if (result.isEmpty) return _err(usage);
      return TermResult([TermLine(result, LineKind.ok)]);
    } on CipherError catch (e) {
      return _err(Ciphers.message(e.code, en));
    }
  }

  static TermResult _entropy(String rest, bool en) {
    if (rest.isEmpty) return _err('usage: entropy <password>');
    final r = PasswordTools.analyze(rest);
    final lines = <TermLine>[
      TermLine(
        '${en ? 'length' : 'tamanho'}: ${r.length}  pool: ${r.pool}  '
        '${en ? 'entropy' : 'entropia'}: ${r.bits.toStringAsFixed(1)} bits '
        '(${en ? 'raw' : 'bruta'} ${r.rawBits.toStringAsFixed(1)})',
      ),
      TermLine(
        '${en ? 'strength' : 'força'}: ${PasswordTools.strengthLabel(r.strength, en)}',
        r.strength.index >= Strength.strong.index ? LineKind.ok : LineKind.err,
      ),
      for (final s in PasswordTools.scenarios)
        TermLine(
          '  ${s.name.of(en)}: ${PasswordTools.formatDuration(PasswordTools.crackSeconds(r.bits, s.rate), en)}',
          LineKind.info,
        ),
      for (final i in r.issues)
        TermLine('[!] ${PasswordTools.issueText[i]!.of(en)}', LineKind.err),
    ];
    return TermResult(lines);
  }

  static TermResult _cidr(String rest, bool en) {
    final r = NetTools.parse(rest);
    if (r == null) return _err('usage: cidr 192.168.0.10/24');
    return _lines([
      '${en ? 'network' : 'rede'}:     ${NetTools.fmt(r.network)}/${r.prefix}',
      '${en ? 'mask' : 'máscara'}:    ${NetTools.fmt(r.mask)}',
      'wildcard:   ${NetTools.fmt(r.wildcard)}',
      'broadcast:  ${NetTools.fmt(r.broadcast)}',
      '${en ? 'hosts' : 'hosts'}:      ${NetTools.fmt(r.first)} - ${NetTools.fmt(r.last)} (${r.usable})',
      '${en ? 'type' : 'tipo'}:       ${NetTools.ipKind(r.ip).of(en)}',
    ], LineKind.ok);
  }

  static TermResult _port(String rest, bool en) {
    final n = int.tryParse(rest.trim());
    if (n == null || n < 0 || n > 65535) return _err('usage: port <0-65535>');
    final p = NetTools.portInfo(n);
    if (p == null) {
      return _lines([
        en
            ? 'port $n: no entry in the local table.'
            : 'porta $n: sem registro na tabela local.',
      ], LineKind.info);
    }
    return TermResult([
      TermLine('${p.port}/${p.proto}  ${p.service}', LineKind.ok),
      TermLine(
        '${en ? 'risk' : 'risco'}: ${NetTools.riskLabel[p.risk]!.of(en)}',
      ),
      TermLine(p.note.of(en), LineKind.info),
    ]);
  }

  static TermResult _wiki(String rest, bool en) {
    final q = rest.trim().toLowerCase();
    if (q.isEmpty) {
      return _lines([
        en ? 'terms:' : 'termos:',
        '  ${wikiEntries.map((e) => e.id).join(', ')}',
      ], LineKind.info);
    }
    final matches = wikiEntries.where(
      (e) =>
          e.id.contains(q) ||
          e.name.pt.toLowerCase().contains(q) ||
          e.name.en.toLowerCase().contains(q),
    );
    if (matches.isEmpty) {
      return _err(
        en ? 'no term matches "$q"' : 'nenhum termo encontrado para "$q"',
      );
    }
    final e = matches.first;
    return TermResult([
      TermLine(e.name.of(en), LineKind.ok),
      TermLine(e.summary.of(en)),
      TermLine(
        '${en ? 'defense' : 'defesa'}: ${e.defense.of(en)}',
        LineKind.info,
      ),
    ]);
  }
}
