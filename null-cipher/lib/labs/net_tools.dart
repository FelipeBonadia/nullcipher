import '../core/i18n/bi.dart';

enum Risk { low, medium, high }

class CidrResult {
  const CidrResult({
    required this.ip,
    required this.prefix,
    required this.network,
    required this.broadcast,
    required this.mask,
    required this.wildcard,
    required this.total,
    required this.usable,
    required this.first,
    required this.last,
  });

  final int ip;
  final int prefix;
  final int network;
  final int broadcast;
  final int mask;
  final int wildcard;
  final int total;
  final int usable;
  final int first;
  final int last;
}

class PortInfo {
  const PortInfo(this.port, this.proto, this.service, this.risk, this.note);

  final int port;
  final String proto;
  final String service;
  final Risk risk;
  final Bi note;
}

abstract final class NetTools {
  static const riskLabel = <Risk, Bi>{
    Risk.low: Bi('BAIXO', 'LOW'),
    Risk.medium: Bi('MÉDIO', 'MEDIUM'),
    Risk.high: Bi('ALTO', 'HIGH'),
  };

  /// Usa só aritmética (sem operadores bit a bit) para funcionar igual na web.
  static int? parseIp(String s) {
    final parts = s.trim().split('.');
    if (parts.length != 4) return null;
    var value = 0;
    for (final p in parts) {
      if (!RegExp(r'^\d{1,3}$').hasMatch(p)) return null;
      final n = int.parse(p);
      if (n > 255) return null;
      value = value * 256 + n;
    }
    return value;
  }

  static String fmt(int v) =>
      '${v ~/ 16777216 % 256}.${v ~/ 65536 % 256}.${v ~/ 256 % 256}.${v % 256}';

  static int _pow2(int n) {
    var r = 1;
    for (var i = 0; i < n; i++) {
      r *= 2;
    }
    return r;
  }

  static CidrResult? parse(String input) {
    final parts = input.trim().split('/');
    if (parts.length != 2) return null;
    final ip = parseIp(parts[0]);
    final prefix = int.tryParse(parts[1].trim());
    if (ip == null || prefix == null || prefix < 0 || prefix > 32) return null;
    final block = _pow2(32 - prefix);
    final network = (ip ~/ block) * block;
    final broadcast = network + block - 1;
    final usable = prefix == 32
        ? 1
        : prefix == 31
        ? 2
        : block - 2;
    return CidrResult(
      ip: ip,
      prefix: prefix,
      network: network,
      broadcast: broadcast,
      mask: 4294967296 - block,
      wildcard: block - 1,
      total: block,
      usable: usable,
      first: prefix >= 31 ? network : network + 1,
      last: prefix >= 31 ? broadcast : broadcast - 1,
    );
  }

  static String binary(int v) => [
    for (final d in [16777216, 65536, 256, 1])
      (v ~/ d % 256).toRadixString(2).padLeft(8, '0'),
  ].join('.');

  static Bi ipKind(int ip) {
    final a = ip ~/ 16777216 % 256;
    final b = ip ~/ 65536 % 256;
    if (a == 10)
      return const Bi('Privado (10.0.0.0/8)', 'Private (10.0.0.0/8)');
    if (a == 172 && b >= 16 && b <= 31) {
      return const Bi('Privado (172.16.0.0/12)', 'Private (172.16.0.0/12)');
    }
    if (a == 192 && b == 168) {
      return const Bi('Privado (192.168.0.0/16)', 'Private (192.168.0.0/16)');
    }
    if (a == 127) return const Bi('Loopback', 'Loopback');
    if (a == 169 && b == 254) {
      return const Bi('Link-local (APIPA)', 'Link-local (APIPA)');
    }
    if (a == 100 && b >= 64 && b <= 127) {
      return const Bi('CGNAT (100.64.0.0/10)', 'CGNAT (100.64.0.0/10)');
    }
    if (a >= 224 && a <= 239) return const Bi('Multicast', 'Multicast');
    if (a >= 240) return const Bi('Reservado', 'Reserved');
    return const Bi('Público', 'Public');
  }

  static String ipClass(int ip) {
    final a = ip ~/ 16777216 % 256;
    if (a < 128) return 'A';
    if (a < 192) return 'B';
    if (a < 224) return 'C';
    if (a < 240) return 'D';
    return 'E';
  }

  static PortInfo? portInfo(int port) {
    for (final p in ports) {
      if (p.port == port) return p;
    }
    return null;
  }

  static const ports = <PortInfo>[
    PortInfo(
      21,
      'TCP',
      'FTP',
      Risk.high,
      Bi(
        'Texto puro: senhas trafegam sem cifra. Prefira SFTP/FTPS.',
        'Cleartext: passwords travel unencrypted. Prefer SFTP/FTPS.',
      ),
    ),
    PortInfo(
      22,
      'TCP',
      'SSH',
      Risk.medium,
      Bi(
        'Alvo constante de força bruta. Use chaves, desative login root e senha.',
        'Constant brute-force target. Use keys, disable root and password login.',
      ),
    ),
    PortInfo(
      23,
      'TCP',
      'Telnet',
      Risk.high,
      Bi(
        'Sem criptografia e obsoleto. Substitua por SSH.',
        'No encryption and obsolete. Replace with SSH.',
      ),
    ),
    PortInfo(
      25,
      'TCP',
      'SMTP',
      Risk.medium,
      Bi(
        'Relay aberto vira fonte de spam. Exija autenticação.',
        'An open relay becomes a spam source. Require authentication.',
      ),
    ),
    PortInfo(
      53,
      'TCP/UDP',
      'DNS',
      Risk.medium,
      Bi(
        'Resolvers abertos podem ser usados em amplificação DDoS.',
        'Open resolvers can be abused for DDoS amplification.',
      ),
    ),
    PortInfo(
      80,
      'TCP',
      'HTTP',
      Risk.medium,
      Bi(
        'Sem cifra. Redirecione para HTTPS e use HSTS.',
        'Unencrypted. Redirect to HTTPS and use HSTS.',
      ),
    ),
    PortInfo(
      110,
      'TCP',
      'POP3',
      Risk.medium,
      Bi(
        'Credenciais em texto puro. Use POP3S (995).',
        'Cleartext credentials. Use POP3S (995).',
      ),
    ),
    PortInfo(
      123,
      'UDP',
      'NTP',
      Risk.low,
      Bi(
        'Servidores mal configurados permitem amplificação. Mantenha atualizado.',
        'Misconfigured servers allow amplification. Keep it updated.',
      ),
    ),
    PortInfo(
      135,
      'TCP',
      'MS RPC',
      Risk.high,
      Bi(
        'Superfície clássica de ataque no Windows. Nunca expor à internet.',
        'Classic Windows attack surface. Never expose to the internet.',
      ),
    ),
    PortInfo(
      143,
      'TCP',
      'IMAP',
      Risk.medium,
      Bi(
        'Sem cifra por padrão. Use IMAPS (993).',
        'Unencrypted by default. Use IMAPS (993).',
      ),
    ),
    PortInfo(
      161,
      'UDP',
      'SNMP',
      Risk.high,
      Bi(
        'Comunidades padrão (public/private) vazam informação da rede.',
        'Default communities (public/private) leak network information.',
      ),
    ),
    PortInfo(
      389,
      'TCP',
      'LDAP',
      Risk.medium,
      Bi(
        'Diretório com dados sensíveis. Prefira LDAPS (636) e restrinja acesso.',
        'Directory with sensitive data. Prefer LDAPS (636) and restrict access.',
      ),
    ),
    PortInfo(
      443,
      'TCP',
      'HTTPS',
      Risk.low,
      Bi(
        'Padrão seguro, desde que TLS e certificados estejam atualizados.',
        'Safe default, as long as TLS and certificates are up to date.',
      ),
    ),
    PortInfo(
      445,
      'TCP',
      'SMB',
      Risk.high,
      Bi(
        'Compartilhamento de arquivos do Windows; vetor recorrente de ransomware. Bloqueie na borda.',
        'Windows file sharing; recurring ransomware vector. Block at the edge.',
      ),
    ),
    PortInfo(
      465,
      'TCP',
      'SMTPS',
      Risk.low,
      Bi('SMTP com TLS implícito.', 'SMTP with implicit TLS.'),
    ),
    PortInfo(
      587,
      'TCP',
      'SMTP Submission',
      Risk.low,
      Bi(
        'Envio autenticado com STARTTLS.',
        'Authenticated submission with STARTTLS.',
      ),
    ),
    PortInfo(
      993,
      'TCP',
      'IMAPS',
      Risk.low,
      Bi('IMAP sobre TLS.', 'IMAP over TLS.'),
    ),
    PortInfo(
      995,
      'TCP',
      'POP3S',
      Risk.low,
      Bi('POP3 sobre TLS.', 'POP3 over TLS.'),
    ),
    PortInfo(
      1433,
      'TCP',
      'MS SQL Server',
      Risk.high,
      Bi(
        'Banco de dados não deve ficar exposto à internet.',
        'Databases should not be exposed to the internet.',
      ),
    ),
    PortInfo(
      1521,
      'TCP',
      'Oracle DB',
      Risk.high,
      Bi(
        'Banco de dados: restrinja por firewall/VPN.',
        'Database: restrict by firewall/VPN.',
      ),
    ),
    PortInfo(
      3306,
      'TCP',
      'MySQL/MariaDB',
      Risk.high,
      Bi(
        'Exposto à internet atrai força bruta. Restrinja a hosts internos.',
        'Exposed to the internet it attracts brute force. Restrict to internal hosts.',
      ),
    ),
    PortInfo(
      3389,
      'TCP',
      'RDP',
      Risk.high,
      Bi(
        'Área de trabalho remota é alvo frequente de ransomware. Use VPN + MFA.',
        'Remote desktop is a frequent ransomware target. Use VPN + MFA.',
      ),
    ),
    PortInfo(
      5432,
      'TCP',
      'PostgreSQL',
      Risk.high,
      Bi(
        'Banco de dados: restrinja por firewall/VPN.',
        'Database: restrict by firewall/VPN.',
      ),
    ),
    PortInfo(
      5900,
      'TCP',
      'VNC',
      Risk.high,
      Bi(
        'Controle remoto frequentemente sem cifra ou com senha fraca.',
        'Remote control often unencrypted or with weak passwords.',
      ),
    ),
    PortInfo(
      6379,
      'TCP',
      'Redis',
      Risk.high,
      Bi(
        'Sem autenticação por padrão em instalações antigas. Nunca expor.',
        'No authentication by default in older installs. Never expose.',
      ),
    ),
    PortInfo(
      8080,
      'TCP',
      'HTTP alternativo',
      Risk.medium,
      Bi(
        'Costuma abrigar painéis e apps de teste esquecidos.',
        'Often hosts forgotten admin panels and test apps.',
      ),
    ),
    PortInfo(
      9200,
      'TCP',
      'Elasticsearch',
      Risk.high,
      Bi(
        'Já vazou muitos dados quando exposto sem autenticação.',
        'Has leaked lots of data when exposed without authentication.',
      ),
    ),
    PortInfo(
      27017,
      'TCP',
      'MongoDB',
      Risk.high,
      Bi(
        'Instâncias sem autenticação expostas são um clássico de vazamento.',
        'Exposed instances without authentication are a classic data leak.',
      ),
    ),
  ];
}
