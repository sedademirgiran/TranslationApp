import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_config.dart';
import '../models/direction.dart';
import '../services/word_api.dart';
import '../state/notebook_provider.dart';
import '../state/search_provider.dart';
import '../state/settings_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/section_label.dart';
import 'sources_screen.dart';

/// Ayarlar: ad, tema, varsayılan dil yönü, geçmişi temizleme, kaynaklar, hakkında.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Adın'),
            subtitle: Text(settings.userName ?? ''),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _editName(context, settings.userName ?? ''),
          ),
          const Divider(),
          const SectionLabel('Tema', padding: EdgeInsets.fromLTRB(16, 20, 16, 8)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Sistem'), icon: Icon(Icons.brightness_auto_outlined)),
                ButtonSegment(value: ThemeMode.light, label: Text('Açık'), icon: Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Koyu'), icon: Icon(Icons.dark_mode_outlined)),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => context.read<SettingsProvider>().setTheme(s.first),
            ),
          ),
          const SectionLabel('Varsayılan dil yönü', padding: EdgeInsets.fromLTRB(16, 16, 16, 8)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<Direction>(
              segments: [for (final d in Direction.values) ButtonSegment(value: d, label: Text(d.label))],
              selected: {settings.defaultDirection},
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                context.read<SettingsProvider>().setDefaultDirection(s.first);
                context.read<SearchProvider>().setDirection(s.first);
              },
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.history_toggle_off),
            title: const Text('Geçmişi temizle'),
            subtitle: const Text('Defterdeki kayıtlı kelimeler silinmez'),
            onTap: () => _confirm(
              context,
              title: 'Geçmiş temizlensin mi?',
              message: 'Baktığın tüm kelimeler geçmişten silinir. Defterdeki kelimeler kalır.',
              done: 'Geçmiş temizlendi',
              action: () => context.read<NotebookProvider>().clearHistory(),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.library_books_outlined),
            title: const Text('Kaynaklar ve lisanslar'),
            subtitle: const Text('Sözlük verisi, ses kayıtları, yazı tipi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SourcesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Hakkında'),
            subtitle: const Text('Sürüm ve sunucu'),
            // Flutter'ın hazır showAboutDialog'u düğmeleri İngilizce gösterir; bu yüzden kendi penceremiz.
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                icon: const AppLogo(size: 64),
                title: const Text('EN-TR Sözlük'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Sürüm 1.0.0', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 12),
                    const Text('İngilizce–Türkçe sözlük ve kelime öğrenme uygulaması. '
                        'Logodaki /ə/ (şva), İngilizcenin en sık sesidir ve Türkçede yoktur.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(AppConfig.useMock ? 'Örnek veri modu' : 'Sunucu: ${AppConfig.baseUrl}',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kapat')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sana nasıl hitap edelim?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Adın', counterText: ''),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Kaydet')),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty && context.mounted) {
      await context.read<SettingsProvider>().setName(name);
    }
  }

  Future<void> _confirm(BuildContext context,
      {required String title, required String message, required String done, required Future<void> Function() action}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Temizle')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

