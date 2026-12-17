import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/tr.dart';
import '../../core/theme/app_colors.dart';
import '../../labs/wiki_data.dart';
import '../../widgets/lab_widgets.dart';

class WikiPage extends ConsumerStatefulWidget {
  const WikiPage({super.key});

  @override
  ConsumerState<WikiPage> createState() => _WikiPageState();
}

class _WikiPageState extends ConsumerState<WikiPage> {
  final _search = TextEditingController();
  WikiCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _categoryLabel(WikiCategory c) => switch (c) {
    WikiCategory.attack => ref.t('Ataque', 'Attack'),
    WikiCategory.defense => ref.t('Defesa', 'Defense'),
    WikiCategory.concept => ref.t('Conceito', 'Concept'),
  };

  Color _categoryColor(WikiCategory c, Pal pal) => switch (c) {
    WikiCategory.attack => pal.danger,
    WikiCategory.defense => pal.ok,
    WikiCategory.concept => pal.cyan,
  };

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final en = ref.isEn;
    final q = _search.text.trim().toLowerCase();
    final list = wikiEntries.where((e) {
      if (_category != null && e.category != _category) return false;
      if (q.isEmpty) return true;
      return e.name.of(en).toLowerCase().contains(q) ||
          e.summary.of(en).toLowerCase().contains(q);
    }).toList();

    return LabPage(
      cmd: 'wiki --search',
      title: 'Wiki',
      subtitle: ref.t(
        'Glossário de ataques, defesas e conceitos de segurança. O foco é entender e se proteger.',
        'Glossary of security attacks, defenses and concepts. The focus is understanding and protecting yourself.',
      ),
      children: [
        TermCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: ref.t(
                    'Buscar termo (ex.: phishing, MFA)',
                    'Search term (e.g. phishing, MFA)',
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
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final c in WikiCategory.values)
                    ChoiceChip(
                      label: Text(_categoryLabel(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          TermCard(
            child: Text(
              ref.t('Nenhum termo encontrado.', 'No terms found.'),
              style: TextStyle(color: pal.muted),
            ),
          )
        else
          for (final e in list)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: pal.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pal.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          e.name.of(en),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Tag(
                        _categoryLabel(e.category),
                        _categoryColor(e.category, pal),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      e.summary.of(en),
                      style: TextStyle(
                        color: pal.muted,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  children: [
                    _Section(
                      title: ref.t('COMO FUNCIONA', 'HOW IT WORKS'),
                      body: e.how.of(en),
                    ),
                    const SizedBox(height: 12),
                    _Section(
                      title: e.category == WikiCategory.attack
                          ? ref.t('COMO SE DEFENDER', 'HOW TO DEFEND')
                          : ref.t('NA PRÁTICA', 'IN PRACTICE'),
                      body: e.defense.of(en),
                    ),
                  ],
                ),
              ),
            ),
        TermCard(
          title: 'OWASP Top 10 (2021)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.t(
                  'Lista de referência dos riscos mais críticos em aplicações web, mantida pela comunidade OWASP.',
                  'Reference list of the most critical web application risks, maintained by the OWASP community.',
                ),
                style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
              ),
              const SizedBox(height: 10),
              for (final item in owaspTop10)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(item),
                ),
            ],
          ),
        ),
        TermCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.gavel_rounded, color: pal.warn, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ref.t(
                    'Aviso ético: o conteúdo aqui é educacional. Testar ou invadir sistemas sem autorização é crime. Pratique em laboratórios próprios ou plataformas feitas para isso.',
                    'Ethics notice: the content here is educational. Testing or breaking into systems without authorization is a crime. Practice in your own labs or platforms built for it.',
                  ),
                  style: TextStyle(color: pal.muted, height: 1.4, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: pal.accent,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(body, style: const TextStyle(height: 1.45)),
      ],
    );
  }
}
