import 'package:flutter/material.dart';

import '../i18n/bi.dart';

class Dest {
  const Dest(this.route, this.icon, this.cmd, this.label, this.desc);

  final String route;
  final IconData icon;
  final String cmd;
  final Bi label;
  final Bi desc;
}

const destinations = <Dest>[
  Dest(
    '/home',
    Icons.home_rounded,
    'home',
    Bi('Início', 'Home'),
    Bi('Visão geral dos labs', 'Overview of the labs'),
  ),
  Dest(
    '/crypto',
    Icons.lock_outline_rounded,
    'crypto --lab',
    Bi('Crypto Lab', 'Crypto Lab'),
    Bi(
      'Caesar, Vigenère, XOR, Base64, Hex e binário, com cifra e decifra em tempo real.',
      'Caesar, Vigenère, XOR, Base64, Hex and binary, with live encrypt and decrypt.',
    ),
  ),
  Dest(
    '/hash',
    Icons.fingerprint_rounded,
    'hash --lab',
    Bi('Hash Lab', 'Hash Lab'),
    Bi(
      'MD5, SHA-1 e SHA-256, mais o efeito avalanche: troque 1 letra e veja o hash mudar.',
      'MD5, SHA-1 and SHA-256, plus the avalanche effect: change 1 letter and watch the hash change.',
    ),
  ),
  Dest(
    '/password',
    Icons.key_rounded,
    'password --lab',
    Bi('Password Lab', 'Password Lab'),
    Bi(
      'Entropia, tempo estimado de quebra, padrões fracos e gerador de senhas fortes.',
      'Entropy, estimated crack time, weak patterns and a strong password generator.',
    ),
  ),
  Dest(
    '/network',
    Icons.lan_rounded,
    'network --lab',
    Bi('Network Lab', 'Network Lab'),
    Bi(
      'Calculadora de sub-rede/CIDR e tabela de portas conhecidas com o risco de cada uma.',
      'Subnet/CIDR calculator and a table of well-known ports with each risk.',
    ),
  ),
  Dest(
    '/wiki',
    Icons.menu_book_rounded,
    'wiki --search',
    Bi('Wiki', 'Wiki'),
    Bi(
      'Glossário de ataques, defesas e conceitos, mais o OWASP Top 10.',
      'Glossary of attacks, defenses and concepts, plus the OWASP Top 10.',
    ),
  ),
  Dest(
    '/terminal',
    Icons.terminal_rounded,
    'terminal',
    Bi('Terminal', 'Terminal'),
    Bi(
      'Um terminal interativo que chama os mesmos labs por comandos.',
      'An interactive terminal that calls the same labs through commands.',
    ),
  ),
  Dest(
    '/settings',
    Icons.tune_rounded,
    'config',
    Bi('Configurações', 'Settings'),
    Bi(
      'Tema, destaque, idioma e efeitos.',
      'Theme, accent, language and effects.',
    ),
  ),
];
