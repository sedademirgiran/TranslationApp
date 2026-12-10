// Okunuş rehberindeki örnek kelimelerin (think, bath, ...) okunuşlarını Wiktionary'den alıp
// test/fixtures/example_ipa.json dosyasına yazar. test/ipa_data_test.dart bu dosyayla her örnek
// kelimenin okunuşunda gerçekten ilgili sesin geçtiğini doğrular.
//
// Çalıştırma (mobile_app klasöründe; internet gerekir):
//   dart run tool/fetch_example_ipa.dart
//
// Wiktionary'ye toplu sorgu (50 kelime/istek) ve istekler arasında bekleme ile nazikçe erişilir.
import 'dart:convert';
import 'dart:io';

import 'package:entrsozluk/data/phonemes.dart';

const _api = 'https://en.wiktionary.org/w/api.php';
const _userAgent = 'EnTrSozluk/1.0 (educational dictionary app)';

Future<void> main() async {
  final words = {for (final p in phonemes) ...p.examples.map(Phoneme.plainExample)}.toList()..sort();
  final client = HttpClient()..userAgent = _userAgent;
  final result = <String, List<String>>{};

  for (var i = 0; i < words.length; i += 50) {
    final batch = words.sublist(i, (i + 50).clamp(0, words.length));
    final uri = Uri.parse(_api).replace(queryParameters: {
      'action': 'query',
      'prop': 'revisions',
      'rvprop': 'content',
      'rvslots': 'main',
      'format': 'json',
      'formatversion': '2',
      'titles': batch.join('|'),
    });
    final json = jsonDecode(await _get(client, uri)) as Map<String, dynamic>;
    for (final page in (json['query']['pages'] as List).cast<Map<String, dynamic>>()) {
      final title = page['title'] as String;
      final revisions = page['revisions'] as List?;
      if (revisions == null) {
        stderr.writeln('Sayfa yok: $title');
        continue;
      }
      final text = revisions.first['slots']['main']['content'] as String;
      result[title] = englishPronunciations(text);
    }
    await Future<void>.delayed(const Duration(seconds: 2));
  }
  client.close();

  final missing = words.where((w) => (result[w] ?? const []).isEmpty).toList();
  if (missing.isNotEmpty) stderr.writeln('Okunuşu bulunamayan: ${missing.join(', ')}');

  final file = File('test/fixtures/example_ipa.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
    'source': 'https://en.wiktionary.org (English section, {{IPA|en|...}})',
    'license': 'CC BY-SA 4.0',
    'retrieved': DateTime.now().toUtc().toIso8601String().substring(0, 10),
    'words': {for (final w in words) w: result[w] ?? const <String>[]},
  }));
  stdout.writeln('${words.length} kelime yazıldı: ${file.path}');
}

/// İngilizce bölümündeki {{IPA|en|/…/|[…]}} şablonlarından okunuşlar (fonemik /…/ ve fonetik […]).
List<String> englishPronunciations(String page) {
  final start = page.indexOf('==English==');
  if (start < 0) return const [];
  final rest = page.substring(start + 11);
  final next = RegExp(r'\n==[^=]').firstMatch(rest);
  final english = next == null ? rest : rest.substring(0, next.start);
  final found = <String>{};
  for (final t in RegExp(r'\{\{IPA\|en\|([^}]*)\}\}').allMatches(english)) {
    for (final m in RegExp(r'(/[^/|]+/|\[[^\]|]+\])').allMatches(t.group(1)!)) {
      found.add(m.group(1)!);
    }
  }
  return found.toList();
}

Future<String> _get(HttpClient client, Uri uri) async {
  for (var attempt = 1;; attempt++) {
    final response = await (await client.getUrl(uri)).close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode == 200) return body;
    if (attempt == 5) throw HttpException('HTTP ${response.statusCode}', uri: uri);
    stderr.writeln('HTTP ${response.statusCode}, ${30 * attempt} sn sonra tekrar denenecek');
    await Future<void>.delayed(Duration(seconds: 30 * attempt));
  }
}
