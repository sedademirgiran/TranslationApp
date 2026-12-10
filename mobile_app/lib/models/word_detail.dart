/// Backend'in `WordDetailDto` yanıtı.
class WordDetail {
  const WordDetail({
    required this.word,
    required this.fromLang,
    required this.toLang,
    this.phonetic,
    this.audioUrl,
    this.translations = const [],
    this.meanings = const [],
    this.fromCache = false,
    this.isStale = false,
    this.savedEntryId,
  });

  final String word;
  final String fromLang;
  final String toLang;
  final String? phonetic;
  final String? audioUrl;
  final List<String> translations;
  final List<Meaning> meanings;
  final bool fromCache;
  final bool isStale;
  final int? savedEntryId;

  bool get isSaved => savedEntryId != null;

  /// Listelerde gösterilen kısa karşılık.
  String? get mainTranslation => translations.isEmpty ? null : translations.first;

  WordDetail copyWith({int? Function()? savedEntryId}) => WordDetail(
        word: word,
        fromLang: fromLang,
        toLang: toLang,
        phonetic: phonetic,
        audioUrl: audioUrl,
        translations: translations,
        meanings: meanings,
        fromCache: fromCache,
        isStale: isStale,
        savedEntryId: savedEntryId == null ? this.savedEntryId : savedEntryId(),
      );

  factory WordDetail.fromJson(Map<String, dynamic> json) => WordDetail(
        word: json['word'] as String,
        fromLang: json['fromLang'] as String,
        toLang: json['toLang'] as String,
        phonetic: json['phonetic'] as String?,
        audioUrl: json['audioUrl'] as String?,
        translations: _strings(json['translations']),
        meanings: (json['meanings'] as List<dynamic>? ?? [])
            .map((m) => Meaning.fromJson(m as Map<String, dynamic>))
            .toList(),
        fromCache: json['fromCache'] as bool? ?? false,
        isStale: json['isStale'] as bool? ?? false,
        savedEntryId: json['savedEntryId'] as int?,
      );
}

class Meaning {
  const Meaning({required this.partOfSpeech, this.definitions = const [], this.synonyms = const [], this.antonyms = const []});

  final String partOfSpeech;
  final List<Definition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  factory Meaning.fromJson(Map<String, dynamic> json) => Meaning(
        partOfSpeech: json['partOfSpeech'] as String,
        definitions: (json['definitions'] as List<dynamic>? ?? [])
            .map((d) => Definition.fromJson(d as Map<String, dynamic>))
            .toList(),
        synonyms: _strings(json['synonyms']),
        antonyms: _strings(json['antonyms']),
      );
}

class Definition {
  const Definition({required this.definition, this.example});

  final String definition;
  final String? example;

  factory Definition.fromJson(Map<String, dynamic> json) =>
      Definition(definition: json['definition'] as String, example: json['example'] as String?);
}

List<String> _strings(Object? value) => (value as List<dynamic>? ?? []).cast<String>();
