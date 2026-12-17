import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/crypto/crypto_page.dart';
import '../../features/hash/hash_page.dart';
import '../../features/home/home_page.dart';
import '../../features/network/network_page.dart';
import '../../features/password/password_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/terminal/terminal_page.dart';
import '../../features/wiki/wiki_page.dart';
import '../../widgets/app_shell.dart';

GoRoute _route(String path, Widget page) => GoRoute(
  path: path,
  pageBuilder: (context, state) => NoTransitionPage<void>(child: page),
);

GoRouter createAppRouter() => GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/home'),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        _route('/home', const HomePage()),
        _route('/crypto', const CryptoPage()),
        _route('/hash', const HashPage()),
        _route('/password', const PasswordPage()),
        _route('/network', const NetworkPage()),
        _route('/wiki', const WikiPage()),
        _route('/terminal', const TerminalPage()),
        _route('/settings', const SettingsPage()),
      ],
    ),
  ],
);
