import 'package:material_ui/material_ui.dart';

import '../data/ipa_credits.dart';
import '../widgets/section_label.dart';

/// Ayarlar › Kaynaklar ve lisanslar: uygulamanın kullandığı veri, ses ve yazı tipi kaynakları,
/// lisansları ve (CC BY-SA'nın gerektirdiği) yazar atıfları.
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Kaynaklar ve lisanslar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SectionLabel('Sözlük ve çeviri'),
          const _Source(
            name: 'Free Dictionary API',
            use: 'İngilizce tanımlar, okunuş (IPA), örnek cümleler, eş ve zıt anlamlılar',
            license: 'Veriler Wiktionary kaynaklıdır · CC BY-SA',
            link: 'dictionaryapi.dev',
          ),
          const _Source(
            name: 'Wiktionary',
            use: 'Türkçe–İngilizce çeviriler, kelimelerin telaffuz kaydı ve okunuş rehberinin doğruluk testindeki örnek okunuşlar',
            license: 'CC BY-SA 4.0',
            link: 'en.wiktionary.org',
          ),
          const _Source(
            name: 'MyMemory Translation API',
            use: 'Çevirilerin çapraz kontrolü ve Wiktionary\'de karşılık yoksa yedek çeviri',
            license: 'MyMemory kullanım koşulları',
            link: 'mymemory.translated.net',
          ),
          const SizedBox(height: 20),
          const SectionLabel('Ses kayıtları'),
          const _Source(
            name: 'Wikimedia Commons',
            use: 'Kelimelerin telaffuzu: Wiktionary sayfasındaki insan sesi kaydı (yazarı Commons\'taki dosya sayfasında). '
                'Okunuş rehberi: Uluslararası Fonetik Alfabe ses kayıtları, uygulamaya gömülü ve değiştirilmeden çalınır; '
                'ikili ünlüler iki ünlünün kaydı art arda çalınarak dinletilir.',
            license: 'Çoğu CC BY-SA; rehber kayıtları CC BY-SA 3.0, CC0, kamu malı (aşağıda)',
            link: 'commons.wikimedia.org',
          ),
          const _RecordingCredits(),
          const SizedBox(height: 20),
          const SectionLabel('Yazı tipi'),
          const _Source(
            name: 'Libre Baskerville',
            use: 'Kelimeler ve başlıklar',
            license: 'SIL Open Font License 1.1',
            link: 'github.com/impallari/Libre-Baskerville',
          ),
          const SizedBox(height: 20),
          const SectionLabel('Uygulama'),
          const _Source(
            name: 'EN-TR Sözlük kaynak kodu',
            use: 'Flutter uygulaması ve ASP.NET Core backend',
            license: 'MIT lisansı',
          ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            icon: const Icon(Icons.description_outlined),
            label: const Text('Kullanılan paketlerin lisansları'),
            onPressed: () => showLicensePage(context: context, applicationName: 'EN-TR Sözlük'),
          ),
          const SizedBox(height: 8),
          Text('Flutter, Provider, just_audio ve diğer açık kaynak paketlerin lisans metinleri.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source({required this.name, required this.use, required this.license, this.link});

  final String name;
  final String use;
  final String license;
  final String? link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(use, style: muted),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: license, style: TextStyle(color: theme.colorScheme.secondary)),
              if (link != null) TextSpan(text: '  ·  $link'),
            ]),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Ses kayıtlarının yazar ve lisans listesi (CC BY-SA atıf yükümlülüğü).
class _RecordingCredits extends StatelessWidget {
  const _RecordingCredits();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45);
    final byLicense = <String, List<IpaRecordingCredit>>{};
    final byAuthor = <String, int>{};
    for (final c in ipaRecordingCredits) {
      byLicense.putIfAbsent(c.license, () => []).add(c);
      byAuthor[c.author] = (byAuthor[c.author] ?? 0) + 1;
    }
    final authors = byAuthor.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Seslendirenler: ${authors.map((e) => '${e.key} (${e.value})').join(', ')}.', style: style),
        Theme(
          // ExpansionTile'ın üst/alt çizgilerini kaldırır.
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text('${ipaRecordingCredits.length} dosyanın listesi', style: theme.textTheme.bodyMedium),
            children: [
              for (final entry in byLicense.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(entry.key, style: theme.textTheme.labelLarge),
                ),
                for (final c in entry.value) Text('${c.title} · ${c.author}', style: style),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
