import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatting.dart';
import '../models/history_item.dart';
import '../models/notebook_entry.dart';
import '../services/word_api.dart';
import '../state/load_status.dart';
import '../state/notebook_provider.dart';
import '../state/settings_provider.dart';
import '../widgets/bookmark_button.dart';
import '../widgets/language_badge.dart';
import '../widgets/status_views.dart';
import 'navigation.dart';

/// Defterim: Kaydedilenler ve Geçmiş sekmeleri.
class NotebookScreen extends StatefulWidget {
  const NotebookScreen({super.key, required this.tabRequest});

  /// Başka ekrandan belirli bir sekmeyi açma isteği (0: Kaydedilenler, 1: Geçmiş).
  final ValueNotifier<int> tabRequest;

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this, initialIndex: widget.tabRequest.value);

  @override
  void initState() {
    super.initState();
    widget.tabRequest.addListener(_onTabRequest);
  }

  void _onTabRequest() => _tabs.animateTo(widget.tabRequest.value);

  @override
  void dispose() {
    widget.tabRequest.removeListener(_onTabRequest);
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Defterim'),
      bottom: TabBar(
        controller: _tabs,
        tabs: const [
          Tab(text: 'Kaydedilenler'),
          Tab(text: 'Geçmiş'),
        ],
      ),
    ),
    body: TabBarView(controller: _tabs, children: const [_SavedTab(), _HistoryTab()]),
  );
}

void _showError(BuildContext context, Object e) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e is ApiException ? e.message : 'İşlem tamamlanamadı.')));

Widget _deleteBackground(BuildContext context) => Container(
  color: Theme.of(context).colorScheme.errorContainer,
  alignment: Alignment.centerRight,
  padding: const EdgeInsets.symmetric(horizontal: 24),
  child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onErrorContainer),
);

class _SavedTab extends StatelessWidget {
  const _SavedTab();

  @override
  Widget build(BuildContext context) {
    final notebook = context.watch<NotebookProvider>();
    final name = context.select<SettingsProvider, String?>((s) => s.userName);

    switch (notebook.savedStatus) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return MessageView.error(notebook.error?.message ?? '', () => context.read<NotebookProvider>().loadSaved());
      case LoadStatus.empty:
        return MessageView(
          icon: Icons.bookmark_border,
          title: 'Defterin henüz boş $name, bir kelime ara!',
          message: 'Kelime detayındaki yer imi simgesiyle kelimeleri buraya kaydedebilirsin.',
        );
      case LoadStatus.data:
        return RefreshIndicator(
          onRefresh: () => context.read<NotebookProvider>().loadSaved(),
          child: ListView.separated(
            itemCount: notebook.saved.length,
            separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
            itemBuilder: (context, i) => _SavedTile(entry: notebook.saved[i]),
          ),
        );
    }
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({required this.entry});

  final NotebookEntry entry;

  Future<void> _remove(BuildContext context) async {
    final notebook = context.read<NotebookProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await notebook.unsave(entry.id);
      messenger.showSnackBar(
        SnackBar(
          content: Text('“${entry.word}” defterden çıkarıldı'),
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () => notebook.save(entry.word, entry.language, entry.translation),
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) _showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey('saved-${entry.id}'),
    direction: DismissDirection.endToStart,
    background: _deleteBackground(context),
    onDismissed: (_) => _remove(context),
    // Kaydırma hareketi yapamayan ekran okuyucu kullanıcıları için aynı işlem.
    child: Semantics(
      customSemanticsActions: {const CustomSemanticsAction(label: 'Defterden çıkar'): () => _remove(context)},
      child: ListTile(
        title: Row(
          children: [
            Flexible(child: Text(entry.word, style: AppTheme.headword)),
            const SizedBox(width: 8),
            LanguageBadge(entry.language),
          ],
        ),
        subtitle: entry.translation == null ? null : Text(entry.translation!),
        trailing: Text(Formatting.relativeDate(entry.createdAt), style: Theme.of(context).textTheme.bodySmall),
        onTap: () => openWord(context, entry.word, entry.language),
      ),
    ),
  );
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    final notebook = context.watch<NotebookProvider>();

    switch (notebook.historyStatus) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return MessageView.error(notebook.error?.message ?? '', () => context.read<NotebookProvider>().loadHistory());
      case LoadStatus.empty:
        return const MessageView(
          icon: Icons.history,
          title: 'Geçmişin boş',
          message: 'Baktığın her kelime burada görünür; kaydetmeyi unutsan bile kaybolmaz.',
        );
      case LoadStatus.data:
        return RefreshIndicator(
          onRefresh: () => context.read<NotebookProvider>().loadHistory(),
          child: ListView.separated(
            itemCount: notebook.history.length,
            separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
            itemBuilder: (context, i) => _HistoryTile(item: notebook.history[i]),
          ),
        );
    }
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (item.translation != null) item.translation!,
      Formatting.relativeDate(item.lastSearchedAt),
    ].join(' · ');
    return Dismissible(
      key: ValueKey('history-${item.fromLang}-${item.word}'),
      direction: DismissDirection.endToStart,
      background: _deleteBackground(context),
      onDismissed: (_) => _remove(context),
      child: Semantics(
        customSemanticsActions: {const CustomSemanticsAction(label: 'Geçmişten sil'): () => _remove(context)},
        child: ListTile(
          title: Row(
            children: [
              Flexible(child: Text(item.word, style: AppTheme.headword)),
              const SizedBox(width: 8),
              LanguageBadge(item.fromLang),
            ],
          ),
          subtitle: Text(subtitle),
          trailing: BookmarkButton(
            word: item.word,
            language: item.fromLang,
            translation: item.translation,
            savedId: item.savedEntryId,
          ),
          onTap: () => openWord(context, item.word, item.fromLang),
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context) async {
    try {
      await context.read<NotebookProvider>().removeHistory(item);
    } catch (e) {
      if (context.mounted) _showError(context, e);
    }
  }
}
