import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/word_detail.dart';
import '../services/word_api.dart';
import '../state/notebook_provider.dart';
import '../widgets/section_label.dart';
import '../widgets/status_views.dart';
import 'word_detail_screen.dart';

/// Türkçe → İngilizce: önce İngilizce karşılıklar listelenir, seçilen karşılığın detayı açılır.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.query});

  final String query;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Future<WordDetail> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = context.read<WordApi>().lookup(widget.query, 'tr', 'en');
    // Arama geçmişe eklendi; listeyi tazele.
    _future.then((_) => mounted ? context.read<NotebookProvider>().loadHistory() : null, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder<WordDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const LoadingView();
          final error = snapshot.error;
          if (error is ApiException && error.kind == ApiErrorKind.notFound) {
            return MessageView(
              icon: Icons.search_off,
              title: '“${widget.query}” bulunamadı',
              message: 'Yazımı kontrol edip tekrar dene.',
            );
          }
          if (error != null) {
            return MessageView.error(
                error is ApiException ? error.message : 'Beklenmeyen bir hata oluştu.', () => setState(_load));
          }
          final detail = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(widget.query, style: theme.textTheme.displaySmall),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text('Türkçe',
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTheme.serif, fontStyle: FontStyle.italic, color: theme.colorScheme.secondary)),
              ),
              const SectionLabel('İngilizce karşılıklar', padding: EdgeInsets.symmetric(horizontal: 20)),
              const SizedBox(height: 4),
              for (final (i, t) in detail.translations.indexed)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: Text('${i + 1}',
                      style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary)),
                  title: Text(t,
                      style: AppTheme.headword.copyWith(
                          fontSize: i == 0 ? 20 : 17, color: i == 0 ? theme.colorScheme.secondary : null)),
                  subtitle: i == 0 ? const Text('en olası karşılık') : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => WordDetailScreen(word: t))),
                ),
            ],
          );
        },
      ),
    );
  }
}
