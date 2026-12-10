import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatting.dart';
import '../core/ipa.dart';
import '../data/phonemes.dart';
import '../models/direction.dart';
import '../models/word_detail.dart';
import '../state/load_status.dart';
import '../state/notebook_provider.dart';
import '../state/search_provider.dart';
import '../state/settings_provider.dart';
import '../widgets/audio_button.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/language_badge.dart';
import '../widgets/phoneme_widgets.dart';
import '../widgets/phonetic_link.dart';
import '../widgets/section_label.dart';
import 'navigation.dart';

/// Ana sayfa: selamlama, dil yönü, arama, günün kelimesi ve son aramalar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onShowHistory, required this.onShowGuide});

  /// "Tümü" → Defterim'in Geçmiş sekmesi.
  final VoidCallback onShowHistory;

  /// Okunuş rehberi kartı → alt çubuktaki Okunuş sekmesi.
  final VoidCallback onShowGuide;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    await openWord(context, text, context.read<SearchProvider>().direction.from);
    if (mounted) _controller.clear();
  }

  Future<void> _refresh() => Future.wait([
        context.read<SearchProvider>().loadDaily(),
        context.read<NotebookProvider>().load(),
      ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = context.select<SettingsProvider, String?>((s) => s.userName);
    final search = context.watch<SearchProvider>();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Text('${Formatting.greeting()}, $name',
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text('Bugün hangi kelimeye bakalım?',
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 20),
              SegmentedButton<Direction>(
                segments: [for (final d in Direction.values) ButtonSegment(value: d, label: Text(d.label))],
                selected: {search.direction},
                showSelectedIcon: false,
                onSelectionChanged: (s) => context.read<SearchProvider>().setDirection(s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                maxLength: 50,
                decoration: InputDecoration(
                  hintText: search.direction == Direction.enTr ? 'İngilizce kelime ara…' : 'Türkçe kelime ara…',
                  prefixIcon: const Icon(Icons.search),
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: 'Yönü değiştir',
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () => context.read<SearchProvider>().swapDirection(),
                  ),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 28),
              const SectionLabel('Günün kelimesi'),
              const SizedBox(height: 12),
              const _DailyWordCard(),
              const SizedBox(height: 12),
              _IpaGuideCard(onTap: widget.onShowGuide),
              const SizedBox(height: 28),
              SectionLabel('Son aramalar', action: TextButton(onPressed: widget.onShowHistory, child: const Text('Tümü'))),
              const _RecentSearches(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Okunuş rehberine giriş (alt çubuktaki Okunuş sekmesini açar).
class _IpaGuideCard extends StatelessWidget {
  const _IpaGuideCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias, // dokunma efekti yuvarlak köşelerin dışına taşmasın
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
        leading: PhonemeSymbol(Ipa.lookup('θ')!, size: 44),
        title: Text('Okunuş rehberi', style: AppTheme.headword),
        subtitle: Text('${phonemes.length} sesin Türkçe açıklaması: θ, ð, æ, ə nasıl okunur?'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _DailyWordCard extends StatelessWidget {
  const _DailyWordCard();

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final theme = Theme.of(context);

    switch (search.dailyStatus) {
      case LoadStatus.loading:
        return const Card(child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator())));
      case LoadStatus.empty:
      case LoadStatus.error:
        return Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: const Text('Günün kelimesi yüklenemedi'),
            subtitle: Text(search.dailyError?.message ?? ''),
            trailing: IconButton(
              tooltip: 'Tekrar dene',
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<SearchProvider>().loadDaily(),
            ),
          ),
        );
      case LoadStatus.data:
        final WordDetail d = search.daily!;
        final firstDefinition = d.meanings.expand((m) => m.definitions).firstOrNull?.definition;
        final pos = d.meanings.firstOrNull?.partOfSpeech;
        final partOfSpeech = pos == null ? null : Formatting.partOfSpeech(pos);
        // Açık temada lacivert kart üzerinde krem yazı; koyu temada açık lacivert zemin.
        final dark = theme.brightness == Brightness.dark;
        final background = dark ? theme.colorScheme.primaryContainer : AppTheme.navy;
        final foreground = dark ? theme.colorScheme.onPrimaryContainer : AppTheme.paper;
        final muted = foreground.withValues(alpha: 0.75);
        final accent = dark ? theme.colorScheme.secondary : const Color(0xFFE9C9A0);

        return Card(
          color: background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openWord(context, d.word, 'en'),
            child: IconButtonTheme(
              data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: foreground)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 10, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(d.word, style: theme.textTheme.displaySmall?.copyWith(color: foreground)),
                          ),
                        ),
                        AudioButton(word: d.word, audioUrl: d.audioUrl),
                        BookmarkButton(
                          word: d.word,
                          language: 'en',
                          translation: d.mainTranslation,
                          savedId: d.savedEntryId,
                          color: foreground,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Okunuşa dokununca kelimenin sesleri açıklanır (okunuş rehberi).
                        if (d.phonetic != null)
                          PhoneticLink(
                            word: d.word,
                            phonetic: d.phonetic!,
                            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                            accent: accent,
                          ),
                        if (partOfSpeech != null)
                          Text(partOfSpeech,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: muted, fontFamily: AppTheme.serif, fontStyle: FontStyle.italic)),
                      ],
                    ),
                    if (d.translations.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(d.translations.join(', '),
                          style: theme.textTheme.titleLarge?.copyWith(color: accent, fontWeight: FontWeight.w400)),
                    ],
                    if (firstDefinition != null) ...[
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(firstDefinition,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(color: muted, height: 1.45)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
    }
  }
}

class _RecentSearches extends StatelessWidget {
  const _RecentSearches();

  @override
  Widget build(BuildContext context) {
    final notebook = context.watch<NotebookProvider>();
    final theme = Theme.of(context);

    if (notebook.historyStatus == LoadStatus.loading) {
      return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    }
    if (notebook.historyStatus == LoadStatus.error) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.cloud_off_outlined),
        title: Text(notebook.error?.message ?? 'Geçmiş yüklenemedi'),
        trailing: IconButton(tooltip: 'Tekrar dene', icon: const Icon(Icons.refresh), onPressed: () => context.read<NotebookProvider>().loadHistory()),
      );
    }
    if (notebook.recent.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text('Henüz arama yapmadın. Aradığın kelimeler burada görünür.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      );
    }
    return Column(
      children: [
        for (final h in notebook.recent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history),
            title: Row(children: [Flexible(child: Text(h.word, style: AppTheme.headword)), const SizedBox(width: 8), LanguageBadge(h.fromLang)]),
            subtitle: h.translation == null ? null : Text(h.translation!),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openWord(context, h.word, h.fromLang),
          ),
      ],
    );
  }
}
