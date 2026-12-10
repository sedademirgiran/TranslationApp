import 'package:material_ui/material_ui.dart';

import 'results_screen.dart';
import 'word_detail_screen.dart';

/// Kelime açma kuralı: İngilizce kelime doğrudan detaya gider. Türkçe kelime için
/// Free Dictionary verisi olmadığından önce İngilizce karşılıklar listelenir.
Future<void> openWord(BuildContext context, String word, String language) {
  final page = language == 'en' ? WordDetailScreen(word: word) : ResultsScreen(query: word);
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}
