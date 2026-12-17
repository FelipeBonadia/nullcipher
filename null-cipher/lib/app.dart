import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'widgets/crt_overlay.dart';

final routerProvider = Provider<GoRouter>((ref) => createAppRouter());

class NullCipherApp extends ConsumerWidget {
  const NullCipherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'NULL//CIPHER',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(settings, Brightness.light),
      darkTheme: AppTheme.build(settings, Brightness.dark),
      themeMode: settings.themeMode,
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(settings.textScale),
          ),
          child: CrtOverlay(
            enabled: settings.scanlines,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
