import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/terminal_engine.dart';
import '../../providers/settings_provider.dart';

class TerminalPage extends ConsumerStatefulWidget {
  const TerminalPage({super.key});

  @override
  ConsumerState<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends ConsumerState<TerminalPage> {
  static const _prompt = 'guest@null-cipher:~\$ ';

  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _history = <String>[];
  late final List<TermLine> _lines = [
    ...TerminalEngine.banner(ref.read(settingsEn)),
  ];
  int _cursor = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _submit(String raw) {
    final en = ref.read(settingsEn);
    final line = raw.trim();
    setState(() {
      _lines.add(TermLine('$_prompt$raw', LineKind.input));
      if (line.isNotEmpty) {
        final result = TerminalEngine.run(line, en: en, history: _history);
        _history.add(line);
        if (result.clear) _lines.clear();
        _lines.addAll(result.lines);
        if (result.navigateTo != null) {
          final route = result.navigateTo!;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.go(route);
          });
        }
      }
      _cursor = _history.length;
      _input.clear();
    });
    _focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _history.isEmpty)
      return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _cursor = (_cursor - 1).clamp(0, _history.length - 1).toInt();
      _setInput(_history[_cursor]);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (_cursor < _history.length - 1) {
        _cursor++;
        _setInput(_history[_cursor]);
      } else {
        _cursor = _history.length;
        _setInput('');
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _setInput(String text) {
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Color _color(LineKind k, Pal pal) => switch (k) {
    LineKind.out => pal.text,
    LineKind.ok => pal.accent,
    LineKind.err => pal.danger,
    LineKind.info => pal.cyan,
    LineKind.input => pal.muted,
  };

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$ ./terminal',
                  style: TextStyle(
                    color: pal.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Terminal',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  ref.t(
                    'Terminal simulado: só chama os labs deste site. Use as setas ↑ ↓ para o histórico.',
                    'Simulated terminal: it only calls this site labs. Use the ↑ ↓ arrows for history.',
                  ),
                  style: TextStyle(color: pal.muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _focus.requestFocus(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: pal.dark ? Colors.black : pal.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pal.border),
                      ),
                      child: ListView(
                        controller: _scroll,
                        children: [
                          for (final l in _lines)
                            SelectableText(
                              l.text,
                              style: TextStyle(
                                color: _color(l.kind, pal),
                                height: 1.45,
                                fontSize: 13,
                              ),
                            ),
                          Focus(
                            onKeyEvent: _onKey,
                            child: Row(
                              children: [
                                Text(
                                  _prompt,
                                  style: TextStyle(
                                    color: pal.accent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _input,
                                    focusNode: _focus,
                                    autofocus: true,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    cursorColor: pal.accent,
                                    style: TextStyle(
                                      color: pal.text,
                                      fontSize: 13,
                                    ),
                                    onSubmitted: _submit,
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      filled: false,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
