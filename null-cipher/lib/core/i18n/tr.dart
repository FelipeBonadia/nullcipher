import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/settings_provider.dart';
import 'bi.dart';

/// Atalhos de tradução para widgets. `t`/`b` observam o idioma (use no
/// `build`); `tNow`/`bNow` apenas leem (use em callbacks).
extension TrRef on WidgetRef {
  bool get isEn => watch(settingsProvider.select((s) => s.english));

  bool get isEnNow => read(settingsProvider).english;

  String t(String pt, String en) => isEn ? en : pt;

  String b(Bi value) => value.of(isEn);

  String tNow(String pt, String en) => isEnNow ? en : pt;
}
