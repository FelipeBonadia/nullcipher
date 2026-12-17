import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/net_tools.dart';
import '../../widgets/lab_widgets.dart';

class NetworkPage extends ConsumerStatefulWidget {
  const NetworkPage({super.key});

  @override
  ConsumerState<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends ConsumerState<NetworkPage> {
  static const _examples = [
    '10.0.0.0/8',
    '172.16.5.9/12',
    '192.168.1.10/24',
    '203.0.113.77/28',
  ];

  int _tab = 0;
  Risk? _risk;
  final _cidr = TextEditingController(text: '192.168.10.37/24');
  final _search = TextEditingController();

  @override
  void dispose() {
    _cidr.dispose();
    _search.dispose();
    super.dispose();
  }

  Color _riskColor(Risk r, Pal pal) => switch (r) {
    Risk.low => pal.ok,
    Risk.medium => pal.warn,
    Risk.high => pal.danger,
  };

  Widget _kv(Pal pal, String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(k, style: TextStyle(color: pal.muted)),
        ),
        Expanded(
          child: SelectableText(
            v,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _bits(Pal pal, String label, int value, int prefix) {
    final text = NetTools.binary(value);
    var seen = 0;
    final spans = <InlineSpan>[];
    for (final ch in text.split('')) {
      if (ch == '.') {
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(color: pal.muted),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(color: seen < prefix ? pal.accent : pal.muted),
          ),
        );
        seen++;
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: TextStyle(color: pal.muted)),
          ),
          SelectableText.rich(TextSpan(children: spans)),
        ],
      ),
    );
  }

  Widget _cidrView(Pal pal, bool en) {
    final r = NetTools.parse(_cidr.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TermCard(
          title: 'cidr',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _cidr,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: '192.168.0.1/24',
                  prefixIcon: Icon(Icons.lan_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final ex in _examples)
                    ActionChip(
                      label: Text(ex),
                      onPressed: () => setState(() => _cidr.text = ex),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (r == null)
          TermCard(
            child: Text(
              ref.t(
                'Formato inválido. Use IP/prefixo, por exemplo 192.168.0.10/24.',
                'Invalid format. Use IP/prefix, for example 192.168.0.10/24.',
              ),
              style: TextStyle(color: pal.danger),
            ),
          )
        else ...[
          TermCard(
            title: ref.t('resultado', 'result'),
            child: Column(
              children: [
                _kv(
                  pal,
                  ref.t('Endereço IP', 'IP address'),
                  NetTools.fmt(r.ip),
                ),
                _kv(
                  pal,
                  ref.t('Tipo', 'Type'),
                  '${NetTools.ipKind(r.ip).of(en)}  (${ref.t('classe', 'class')} ${NetTools.ipClass(r.ip)})',
                ),
                _kv(
                  pal,
                  ref.t('Máscara', 'Mask'),
                  '${NetTools.fmt(r.mask)}  (/${r.prefix})',
                ),
                _kv(pal, 'Wildcard', NetTools.fmt(r.wildcard)),
                _kv(
                  pal,
                  ref.t('Rede', 'Network'),
                  '${NetTools.fmt(r.network)}/${r.prefix}',
                ),
                _kv(pal, 'Broadcast', NetTools.fmt(r.broadcast)),
                _kv(
                  pal,
                  ref.t('Primeiro host', 'First host'),
                  NetTools.fmt(r.first),
                ),
                _kv(
                  pal,
                  ref.t('Último host', 'Last host'),
                  NetTools.fmt(r.last),
                ),
                _kv(
                  pal,
                  ref.t('Hosts utilizáveis', 'Usable hosts'),
                  '${r.usable}',
                ),
                _kv(
                  pal,
                  ref.t('Total de endereços', 'Total addresses'),
                  '${r.total}',
                ),
              ],
            ),
          ),
          TermCard(
            title: ref.t('visão binária', 'binary view'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bits(pal, 'IP', r.ip, r.prefix),
                _bits(pal, ref.t('Máscara', 'Mask'), r.mask, r.prefix),
                _bits(pal, ref.t('Rede', 'Network'), r.network, r.prefix),
                const SizedBox(height: 8),
                Text(
                  ref.t(
                    'Destaque = bits da parte de rede. Cinza = bits de host.',
                    'Highlighted = network bits. Gray = host bits.',
                  ),
                  style: TextStyle(color: pal.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _portsView(Pal pal, bool en) {
    final q = _search.text.trim().toLowerCase();
    final list = NetTools.ports.where((p) {
      if (_risk != null && p.risk != _risk) return false;
      if (q.isEmpty) return true;
      return '${p.port}'.contains(q) ||
          p.service.toLowerCase().contains(q) ||
          p.proto.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TermCard(
          title: ref.t('portas conhecidas', 'well-known ports'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: ref.t(
                    'Buscar por porta ou serviço (ex.: 22, ssh)',
                    'Search by port or service (e.g. 22, ssh)',
                  ),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(ref.t('Todos', 'All')),
                    selected: _risk == null,
                    onSelected: (_) => setState(() => _risk = null),
                  ),
                  for (final r in Risk.values)
                    ChoiceChip(
                      label: Text(
                        '${ref.t('Risco', 'Risk')} ${NetTools.riskLabel[r]!.of(en)}',
                      ),
                      selected: _risk == r,
                      onSelected: (_) => setState(() => _risk = r),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ref.t(
                  'O risco indica o perigo de deixar a porta aberta para a internet.',
                  'Risk reflects the danger of leaving the port open to the internet.',
                ),
                style: TextStyle(color: pal.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          TermCard(
            child: Text(
              ref.t('Nenhuma porta encontrada.', 'No ports found.'),
              style: TextStyle(color: pal.muted),
            ),
          )
        else
          for (final p in list)
            TermCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${p.port}',
                        style: TextStyle(
                          color: pal.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        p.service,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Tag(p.proto, pal.cyan),
                      Tag(
                        NetTools.riskLabel[p.risk]!.of(en),
                        _riskColor(p.risk, pal),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.note.of(en),
                    style: TextStyle(color: pal.muted, height: 1.4),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final en = ref.isEn;
    return LabPage(
      cmd: 'network --lab',
      title: 'Network Lab',
      subtitle: ref.t(
        'Ferramentas de apoio para entender redes: calculadora de sub-rede e consulta de portas. Nada aqui escaneia ou acessa a rede.',
        'Helper tools for understanding networks: subnet calculator and port lookup. Nothing here scans or touches the network.',
      ),
      children: [
        SegmentedButton<int>(
          segments: [
            ButtonSegment(
              value: 0,
              icon: const Icon(Icons.lan_rounded),
              label: Text(ref.t('Sub-rede / CIDR', 'Subnet / CIDR')),
            ),
            ButtonSegment(
              value: 1,
              icon: const Icon(Icons.dns_rounded),
              label: Text(ref.t('Portas', 'Ports')),
            ),
          ],
          selected: {_tab},
          onSelectionChanged: (s) => setState(() => _tab = s.first),
        ),
        const SizedBox(height: 16),
        if (_tab == 0) _cidrView(pal, en) else _portsView(pal, en),
      ],
    );
  }
}
