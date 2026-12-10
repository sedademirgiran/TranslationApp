import 'package:flutter_test/flutter_test.dart';
import 'package:entrsozluk/core/formatting.dart';
import 'package:entrsozluk/models/direction.dart';
import 'package:entrsozluk/models/word_detail.dart';

void main() {
  group('Formatting', () {
    test('greeting depends on the hour', () {
      expect(Formatting.greeting(DateTime(2026, 1, 1, 8)), 'Günaydın');
      expect(Formatting.greeting(DateTime(2026, 1, 1, 14)), 'İyi günler');
      expect(Formatting.greeting(DateTime(2026, 1, 1, 20)), 'İyi akşamlar');
      expect(Formatting.greeting(DateTime(2026, 1, 1, 2)), 'İyi geceler');
    });

    test('relativeDate', () {
      final now = DateTime(2026, 6, 10, 12);
      expect(Formatting.relativeDate(DateTime(2026, 6, 10, 1), now), 'bugün');
      expect(Formatting.relativeDate(DateTime(2026, 6, 9, 23), now), 'dün');
      expect(Formatting.relativeDate(DateTime(2026, 6, 7), now), '3 gün önce');
      expect(Formatting.relativeDate(DateTime(2026, 5, 1), now), '01.05.2026');
    });

    test('partOfSpeech is translated', () {
      expect(Formatting.partOfSpeech('noun'), 'isim');
      expect(Formatting.partOfSpeech('unknown'), 'unknown');
    });
  });

  test('Direction.reversed', () {
    expect(Direction.enTr.reversed, Direction.trEn);
    expect(Direction.fromName('bogus'), Direction.enTr);
  });

  test('WordDetail parses backend JSON', () {
    final d = WordDetail.fromJson({
      'word': 'bank',
      'fromLang': 'en',
      'toLang': 'tr',
      'phonetic': '/bæŋk/',
      'audioUrl': null,
      'translations': ['banka', 'sedde'],
      'meanings': [
        {
          'partOfSpeech': 'noun',
          'definitions': [
            {'definition': 'An institution.', 'example': null}
          ],
          'synonyms': ['shore'],
          'antonyms': [],
        }
      ],
      'fromCache': true,
      'isStale': false,
      'savedEntryId': 3,
    });
    expect(d.mainTranslation, 'banka');
    expect(d.meanings.single.definitions.single.definition, 'An institution.');
    expect(d.isSaved, isTrue);
    expect(d.copyWith(savedEntryId: () => null).isSaved, isFalse);
  });
}
