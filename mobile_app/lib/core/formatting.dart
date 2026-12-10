/// Arayüzde kullanılan küçük biçimlendirme yardımcıları.
class Formatting {
  Formatting._();

  /// Saate göre selamlama: "Günaydın", "İyi günler", "İyi akşamlar", "İyi geceler".
  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h >= 5 && h < 12) return 'Günaydın';
    if (h >= 12 && h < 18) return 'İyi günler';
    if (h >= 18 && h < 23) return 'İyi akşamlar';
    return 'İyi geceler';
  }

  /// "bugün", "dün", "3 gün önce" ya da "12.05.2026".
  static String relativeDate(DateTime date, [DateTime? now]) {
    final local = date.toLocal();
    final today = _dateOnly(now ?? DateTime.now());
    final days = today.difference(_dateOnly(local)).inDays;
    if (days <= 0) return 'bugün';
    if (days == 1) return 'dün';
    if (days < 7) return '$days gün önce';
    return '${_two(local.day)}.${_two(local.month)}.${local.year}';
  }

  static const _partsOfSpeech = {
    'noun': 'isim',
    'verb': 'fiil',
    'adjective': 'sıfat',
    'adverb': 'zarf',
    'pronoun': 'zamir',
    'preposition': 'edat',
    'conjunction': 'bağlaç',
    'interjection': 'ünlem',
    'determiner': 'belirteç',
    'article': 'tanımlık',
    'numeral': 'sayı',
  };

  /// "noun" → "isim". Bilinmeyen türler olduğu gibi döner.
  static String partOfSpeech(String value) => _partsOfSpeech[value.toLowerCase()] ?? value;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static String _two(int v) => v.toString().padLeft(2, '0');
}
