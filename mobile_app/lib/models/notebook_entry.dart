/// Defterim → Kaydedilenler'deki bir kelime.
class NotebookEntry {
  const NotebookEntry({required this.id, required this.word, required this.language, this.translation, required this.createdAt});

  final int id;
  final String word;
  final String language;
  final String? translation;
  final DateTime createdAt;

  factory NotebookEntry.fromJson(Map<String, dynamic> json) => NotebookEntry(
        id: json['id'] as int,
        word: json['word'] as String,
        language: json['language'] as String,
        translation: json['translation'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
