import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatting.dart';
import '../models/word_detail.dart';
import '../services/word_api.dart';
import '../state/notebook_provider.dart';
import '../widgets/audio_button.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/phonetic_link.dart';
import '../widgets/section_label.dart';
import '../widgets/status_views.dart';

/// İngilizce kelimenin detayı: okunuş, ses, Türkçe karşılıklar, tanımlar, örnekler, eş/zıt anlamlılar.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({super.key, required this.word});

  final String word;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  WordDetail? _detail;
  ApiException? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final notebook = context.read<NotebookProvider>();
    try {
      final detail = await context.read<WordApi>().lookup(widget.word, 'en', 'tr');
      if (!mounted) return;
      setState(() => _detail = detail);
      notebook.loadHistory(); // arama geçmişe eklendi
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _detail;
    return Scaffold(
      appBar: AppBar(
        title: d == null ? Text(widget.word) : null,
        actions: [
          if (d != null)
            BookmarkButton(
              word: d.word,
              language: 'en',
              translation: d.mainTranslation,
              savedId: d.savedEntryId,
              onChanged: (id) => setState(() => _detail = d.copyWith(savedEntryId: () => id)),
            ),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const LoadingView();
    if (_error?.kind == ApiErrorKind.notFound) {
      return MessageView(
        icon: Icons.search_off,
        title: '“${widget.word}” bulunamadı',
        message: 'Yazımı kontrol edip tekrar dene ya da arama yönünü değiştir.',
      );
    }
    if (_error != null) return MessageView.error(_error!.message, _load);
    return _DetailView(detail: _detail!);
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.detail});

  final WordDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = detail;
    final kinds = d.meanings.map((m) => Formatting.partOfSpeech(m.partOfSpeech)).toSet().join(', ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        if (d.isStale)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: scheme.tertiaryContainer,
              child: const ListTile(
                leading: Icon(Icons.offline_bolt_outlined),
                title: Text('Sözlük servisine ulaşılamadı; daha önce kaydedilen bilgiler gösteriliyor.'),
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.word, style: theme.textTheme.displayMedium?.copyWith(color: scheme.onSurface)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (d.phonetic != null) PhoneticLink(word: d.word, phonetic: d.phonetic!),
                      if (kinds.isNotEmpty)
                        Text(
                          kinds,
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontFamily: AppTheme.serif, fontStyle: FontStyle.italic, color: scheme.secondary),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            AudioButton(word: d.word, audioUrl: d.audioUrl, filled: true),
          ],
        ),
        const SizedBox(height: 24),
        const SectionLabel('Türkçe karşılıklar'),
        const SizedBox(height: 10),
        if (d.translations.isEmpty)
          Text('Karşılık bulunamadı.', style: theme.textTheme.bodyMedium)
        else
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: d.translations.first,
                style: theme.textTheme.headlineSmall?.copyWith(color: scheme.secondary),
              ),
              if (d.translations.length > 1)
                TextSpan(
                  text: '   ${d.translations.skip(1).join(', ')}',
                  style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
                ),
            ]),
          ),
        const SizedBox(height: 28),
        const SectionLabel('Anlamlar'),
        const SizedBox(height: 4),
        if (d.meanings.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Bu kelime için İngilizce tanım bulunamadı.',
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          )
        else
          for (final (i, m) in d.meanings.indexed) ...[
            if (i > 0) const Divider(height: 24),
            _MeaningBlock(meaning: m),
          ],
        const SizedBox(height: 24),
        Text('Kaynak: Wiktionary (CC BY-SA) · Free Dictionary API · MyMemory',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Bir kelime türünün anlamları: basılı sözlükteki gibi numaralı tanımlar ve örnekler.
class _MeaningBlock extends StatelessWidget {
  const _MeaningBlock({required this.meaning});

  final Meaning meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: Formatting.partOfSpeech(meaning.partOfSpeech)),
              TextSpan(
                text: '  ${meaning.partOfSpeech}',
                style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w400),
              ),
            ]),
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: AppTheme.serif,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
              color: scheme.secondary,
            ),
          ),
          const SizedBox(height: 10),
          for (final (i, def) in meaning.definitions.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 26,
                    child: Text('${i + 1}',
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: AppTheme.serif, fontWeight: FontWeight.w700, color: scheme.primary)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(def.definition, style: theme.textTheme.bodyLarge?.copyWith(height: 1.45)),
                        if (def.example != null)
                          Container(
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.only(left: 10),
                            decoration: BoxDecoration(
                              border: Border(left: BorderSide(color: scheme.outlineVariant, width: 2)),
                            ),
                            child: Text(def.example!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontFamily: AppTheme.serif,
                                  fontStyle: FontStyle.italic,
                                  height: 1.5,
                                  color: scheme.onSurfaceVariant,
                                )),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (meaning.synonyms.isNotEmpty) _RelatedWords(title: 'Eş anlamlılar', words: meaning.synonyms),
          if (meaning.antonyms.isNotEmpty) _RelatedWords(title: 'Zıt anlamlılar', words: meaning.antonyms),
        ],
      ),
    );
  }
}

/// Eş/zıt anlamlı kelimeler; dokununca o kelimenin detayı açılır.
class _RelatedWords extends StatelessWidget {
  const _RelatedWords({required this.title, required this.words});

  final String title;
  final List<String> words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final w in words)
                ActionChip(
                  label: Text(w, style: const TextStyle(fontFamily: AppTheme.serif)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => WordDetailScreen(word: w))),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
