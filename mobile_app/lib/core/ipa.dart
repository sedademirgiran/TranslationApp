import '../data/phonemes.dart';

/// Okunuş yazısını (ör. "/ˌaɪsˈkɹiːm/") seslere ayırır.
///
/// - En uzun eşleşme önce denenir: "tʃ", "aɪ", "iː" tek ses sayılır.
/// - Amerikan ve alternatif yazımlar aynı sese bağlanır (ɹ → r, oʊ → əʊ, ɛ → e).
/// - Vurgu, hece ve parantez işaretleri ses arasında ayırıcıdır; iki sembolü birleştirmez
///   ("dɪ.ə" iki ayrı ses, "ɪə" ikili ünlü).
/// - Tanınmayan karakterler atlanır.
class Ipa {
  Ipa._();

  static final Map<String, Phoneme> _bySymbol = {
    for (final p in phonemes) ...{
      p.symbol: p,
      for (final a in p.aliases) a: p,
    },
  };

  static final int _longest = _bySymbol.keys.fold(0, (m, k) => k.length > m ? k.length : m);

  /// Birleştirici işaretler (ör. "t͡ʃ"deki bağ, "aɪ̯"deki alt işaret) ve ʰ ʲ ʷ gibi ek harfler.
  static final _decorations = RegExp('[̀-ͯʰʲʷⁿ]');

  /// Ses olmayan işaretler: vurgu, hece, parantez, eğik çizgi, boşluk.
  static const _separators = {'/', '[', ']', '(', ')', 'ˈ', 'ˌ', "'", '.', ' ', '-', '‿', ',', ';'};

  /// Yazıdaki sesler, yazım sırasıyla (tekrarlar dahil).
  static List<Phoneme> parse(String? phonetic) {
    if (phonetic == null) return const [];
    final text = phonetic.replaceAll(_decorations, '').replaceAll(':', 'ː');
    final result = <Phoneme>[];
    var i = 0;
    while (i < text.length) {
      final ch = text[i];
      if (_separators.contains(ch) || ch == 'ː') {
        i++;
        continue;
      }
      Phoneme? match;
      var length = 0;
      for (var n = _longest; n > 0 && match == null; n--) {
        if (i + n > text.length) continue;
        final candidate = text.substring(i, i + n);
        // Ayırıcı içeren aday iki ayrı sesi birleştirmesin.
        if (candidate.split('').any(_separators.contains)) continue;
        match = _bySymbol[candidate];
        length = n;
      }
      if (match == null) {
        i++; // tanınmayan karakter
        continue;
      }
      result.add(match);
      i += length;
    }
    return result;
  }

  /// Yazıdaki farklı sesler, ilk geçtikleri sırayla.
  static List<Phoneme> distinctSounds(String? phonetic) => parse(phonetic).toSet().toList();

  /// Verilen sembol ya da yazımı için ses (ör. "ɹ" → r).
  static Phoneme? lookup(String symbol) => _bySymbol[symbol];
}
