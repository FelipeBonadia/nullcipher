import 'dart:math';

import '../core/i18n/bi.dart';

enum Strength { veryWeak, weak, fair, strong, excellent }

enum PwIssue {
  common,
  sequence,
  repeated,
  keyboard,
  year,
  short,
  onlyDigits,
  onlyLetters,
}

class PasswordReport {
  const PasswordReport({
    required this.length,
    required this.pool,
    required this.rawBits,
    required this.bits,
    required this.issues,
    required this.strength,
  });

  final int length;
  final int pool;
  final double rawBits;
  final double bits;
  final List<PwIssue> issues;
  final Strength strength;

  bool get isEmpty => length == 0;
}

class CrackScenario {
  const CrackScenario(this.name, this.rate);

  final Bi name;

  /// Tentativas por segundo.
  final double rate;
}

abstract final class PasswordTools {
  static const scenarios = <CrackScenario>[
    CrackScenario(
      Bi(
        'Login online com limite de tentativas',
        'Online login with rate limit',
      ),
      100,
    ),
    CrackScenario(
      Bi('Notebook (hash rápido, CPU)', 'Laptop (fast hash, CPU)'),
      1e7,
    ),
    CrackScenario(
      Bi('GPU gamer (hash rápido)', 'Gaming GPU (fast hash)'),
      1e10,
    ),
    CrackScenario(Bi('Cluster de GPUs', 'GPU cluster'), 1e12),
  ];

  static const _common = <String>{
    '123456',
    '123456789',
    '12345678',
    '1234567',
    '12345',
    '1234',
    '111111',
    '000000',
    '123123',
    '654321',
    'password',
    'passw0rd',
    'senha',
    'senha123',
    'qwerty',
    'qwertyuiop',
    'abc123',
    'admin',
    'administrator',
    'root',
    'letmein',
    'welcome',
    'iloveyou',
    'monkey',
    'dragon',
    'football',
    'master',
    'login',
    'princess',
    'sunshine',
    'shadow',
    'brasil',
    'mudar',
    'flamengo',
    'corinthians',
    'palmeiras',
    'minhasenha',
    '1q2w3e',
    'trustno1',
    'batman',
    'superman',
    'freedom',
    'whatever',
    'qazwsx',
    'abcd1234',
  };

  static const _walks = <String>[
    'qwert',
    'asdf',
    'zxcv',
    '1qaz',
    'qaz',
    '123456',
    '654321',
    'azerty',
  ];

  static PasswordReport analyze(String p) {
    if (p.isEmpty) {
      return const PasswordReport(
        length: 0,
        pool: 0,
        rawBits: 0,
        bits: 0,
        issues: [],
        strength: Strength.veryWeak,
      );
    }
    var hasLower = false;
    var hasUpper = false;
    var hasDigit = false;
    var hasSymbol = false;
    var hasOther = false;
    for (final r in p.runes) {
      if (r >= 97 && r <= 122) {
        hasLower = true;
      } else if (r >= 65 && r <= 90) {
        hasUpper = true;
      } else if (r >= 48 && r <= 57) {
        hasDigit = true;
      } else if (r >= 33 && r <= 126) {
        hasSymbol = true;
      } else {
        hasOther = true;
      }
    }
    final pool =
        (hasLower ? 26 : 0) +
        (hasUpper ? 26 : 0) +
        (hasDigit ? 10 : 0) +
        (hasSymbol ? 33 : 0) +
        (hasOther ? 64 : 0);
    final length = p.runes.length;
    final raw = length * (log(pool) / ln2);

    final lower = p.toLowerCase();
    final issues = <PwIssue>[];
    var penalty = 0.0;
    if (_isCommon(lower)) issues.add(PwIssue.common);
    if (_hasSequence(lower)) {
      issues.add(PwIssue.sequence);
      penalty += raw * 0.15;
    }
    if (RegExp(r'(.)\1{2,}').hasMatch(p)) {
      issues.add(PwIssue.repeated);
      penalty += raw * 0.12;
    }
    if (_walks.any(lower.contains)) {
      issues.add(PwIssue.keyboard);
      penalty += raw * 0.2;
    }
    if (RegExp(r'(19|20)\d{2}').hasMatch(p)) {
      issues.add(PwIssue.year);
      penalty += 6;
    }
    if (length < 12) issues.add(PwIssue.short);
    if (RegExp(r'^\d+$').hasMatch(p)) {
      issues.add(PwIssue.onlyDigits);
    } else if (RegExp(r'^[A-Za-z]+$').hasMatch(p)) {
      issues.add(PwIssue.onlyLetters);
    }

    var bits = max(0.0, raw - penalty);
    if (issues.contains(PwIssue.common)) bits = min(bits, 12.0);
    bits = min(bits, 1000.0);

    final strength = bits < 28
        ? Strength.veryWeak
        : bits < 36
        ? Strength.weak
        : bits < 60
        ? Strength.fair
        : bits < 80
        ? Strength.strong
        : Strength.excellent;

    return PasswordReport(
      length: length,
      pool: pool,
      rawBits: raw,
      bits: bits,
      issues: issues,
      strength: strength,
    );
  }

  static bool _isCommon(String lower) {
    const leet = {
      '0': 'o',
      '1': 'i',
      '3': 'e',
      '4': 'a',
      '5': 's',
      '7': 't',
      '@': 'a',
      r'$': 's',
    };
    final unleet = lower.split('').map((c) => leet[c] ?? c).join();
    final variants = <String>{lower, unleet};
    for (final v in {...variants}) {
      variants.add(v.replaceAll(RegExp(r'[\d\W_]+$'), ''));
    }
    return variants.any(_common.contains);
  }

  static bool _hasSequence(String s) {
    final c = s.codeUnits;
    for (var i = 0; i + 2 < c.length; i++) {
      final d1 = c[i + 1] - c[i];
      final d2 = c[i + 2] - c[i + 1];
      if (d1 == d2 && (d1 == 1 || d1 == -1)) return true;
    }
    return false;
  }

  /// Tempo médio (metade do espaço de busca) em segundos.
  static double crackSeconds(double bits, double rate) =>
      pow(2, bits).toDouble() / 2 / rate;

  static String formatDuration(double s, bool en) {
    if (s < 1) return en ? 'instant' : 'instantâneo';
    if (s < 60) return '${s.round()} ${en ? 'seconds' : 'segundos'}';
    if (s < 3600) return '${(s / 60).round()} ${en ? 'minutes' : 'minutos'}';
    if (s < 86400) return '${(s / 3600).round()} ${en ? 'hours' : 'horas'}';
    final days = s / 86400;
    if (days < 365) return '${days.round()} ${en ? 'days' : 'dias'}';
    final years = days / 365.25;
    if (years < 1000) return '${years.round()} ${en ? 'years' : 'anos'}';
    if (years < 1e6) {
      return '${(years / 1000).round()} ${en ? 'thousand years' : 'mil anos'}';
    }
    if (years < 1e9) {
      return '${(years / 1e6).round()} ${en ? 'million years' : 'milhões de anos'}';
    }
    if (years < 1.4e10) {
      return '${(years / 1e9).toStringAsFixed(1)} ${en ? 'billion years' : 'bilhões de anos'}';
    }
    return en
        ? 'longer than the age of the universe'
        : 'mais que a idade do universo';
  }

  static String strengthLabel(Strength s, bool en) => switch (s) {
    Strength.veryWeak => en ? 'VERY WEAK' : 'MUITO FRACA',
    Strength.weak => en ? 'WEAK' : 'FRACA',
    Strength.fair => en ? 'FAIR' : 'MÉDIA',
    Strength.strong => en ? 'STRONG' : 'FORTE',
    Strength.excellent => en ? 'EXCELLENT' : 'EXCELENTE',
  };

  static const issueText = <PwIssue, Bi>{
    PwIssue.common: Bi(
      'Está entre as senhas mais comuns (ou é uma variação óbvia). Dicionários testam isso primeiro.',
      'It is among the most common passwords (or an obvious variation). Dictionaries try it first.',
    ),
    PwIssue.sequence: Bi(
      'Contém sequência previsível (abc, 123, cba...).',
      'Contains a predictable sequence (abc, 123, cba...).',
    ),
    PwIssue.repeated: Bi(
      'Repete o mesmo caractere 3 vezes ou mais seguidas.',
      'Repeats the same character 3+ times in a row.',
    ),
    PwIssue.keyboard: Bi(
      'Segue o padrão do teclado (qwerty, asdf, 1qaz...).',
      'Follows a keyboard pattern (qwerty, asdf, 1qaz...).',
    ),
    PwIssue.year: Bi(
      'Contém um ano (19xx/20xx), um padrão muito comum.',
      'Contains a year (19xx/20xx), a very common pattern.',
    ),
    PwIssue.short: Bi(
      'Curta: prefira 12 caracteres ou mais (frases longas funcionam bem).',
      'Short: prefer 12+ characters (long passphrases work well).',
    ),
    PwIssue.onlyDigits: Bi('Só números.', 'Digits only.'),
    PwIssue.onlyLetters: Bi(
      'Só letras: misture números e símbolos ou aumente o tamanho.',
      'Letters only: mix digits and symbols or make it longer.',
    ),
  };

  static String generate(int length, {bool symbols = true}) {
    final rnd = Random.secure();
    const lower = 'abcdefghijkmnopqrstuvwxyz';
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    const syms = r'!@#$%^&*()-_=+?';
    final pools = <String>[lower, upper, digits, if (symbols) syms];
    final all = pools.join();
    final chars = <String>[for (final p in pools) p[rnd.nextInt(p.length)]];
    while (chars.length < length) {
      chars.add(all[rnd.nextInt(all.length)]);
    }
    chars.shuffle(rnd);
    return chars.join();
  }
}
