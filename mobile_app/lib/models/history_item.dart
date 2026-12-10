/// Defterim → Geçmiş'teki bir kelime (her kelime bir kez, en son bakılma tarihiyle).
class HistoryItem {
  const HistoryItem({
    required this.word,
    required this.fromLang,
    required this.toLang,
    this.translation,
    required this.lastSearchedAt,
    this.savedEntryId,
  });

  final String word;
  final String fromLang;
  final String toLang;
  final String? translation;
  final DateTime lastSearchedAt;
  final int? savedEntryId;

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        word: json['word'] as String,
        fromLang: json['fromLang'] as String,
        toLang: json['toLang'] as String,
        translation: json['translation'] as String?,
        lastSearchedAt: DateTime.parse(json['lastSearchedAt'] as String),
        savedEntryId: json['savedEntryId'] as int?,
      );
}
