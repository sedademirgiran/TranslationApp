import 'dart:io';

import 'package:entrsozluk/core/ipa.dart';
import 'package:entrsozluk/data/ipa_credits.dart';
import 'package:entrsozluk/data/phonemes.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> symbols(String ipa) => Ipa.parse(ipa).map((p) => p.symbol).toList();

void main() {
  group('Ipa.parse', () {
    test('ünsüzler ve ünlüler sırayla', () {
      expect(symbols('/θɪŋk/'), ['θ', 'ɪ', 'ŋ', 'k']);
      expect(symbols('/bʊk/'), ['b', 'ʊ', 'k']);
    });

    test('uzun ünlü, ikili ünlü ve tʃ/dʒ tek ses sayılır', () {
      expect(symbols('/əˈtʃiːv/'), ['ə', 'tʃ', 'iː', 'v']);
      expect(symbols('/ɛdʒ/'), ['e', 'dʒ']);
      expect(symbols('/həˈləʊ/'), ['h', 'ə', 'l', 'əʊ']);
    });

    test('Amerikan ve Wiktionary yazımları aynı sese bağlanır', () {
      expect(symbols('/ˌaɪsˈkɹiːm/'), ['aɪ', 's', 'k', 'r', 'iː', 'm']);
      expect(symbols('/ɡoʊ/'), ['ɡ', 'əʊ']);
      expect(symbols('/ˈwɔɾɚ/'), ['w', 'ɔː', 'ɾ', 'ə']);
      expect(symbols('/bɝd/'), ['b', 'ɜː', 'd']);
      expect(symbols('/gɛt/'), ['ɡ', 'e', 't']);
    });

    test('vurgu, hece ve parantez işaretleri ses değildir', () {
      expect(symbols('/ˈvɒl.əˌtaɪ.(ə)l/'), ['v', 'ɒ', 'l', 'ə', 't', 'aɪ', 'ə', 'l']);
    });

    test('hece sınırı iki sesi birleştirmez', () {
      expect(symbols('/ˈaɪ.di.ə/'), ['aɪ', 'd', 'iː', 'ə']);
      expect(symbols('/ˌsɛ.ɹən.ˈdɪ.pɪ.ti/'), ['s', 'e', 'r', 'ə', 'n', 'd', 'ɪ', 'p', 'ɪ', 't', 'iː']);
    });

    test('birleştirici işaretler ve iki nokta', () {
      expect(symbols('/t͡ʃeɪ̯n/'), ['tʃ', 'eɪ', 'n']);
      expect(symbols('/si:/'), ['s', 'iː']);
    });

    test('tanınmayan karakterler atlanır, boş girişte boş liste', () {
      expect(symbols('/b%ʊk/'), ['b', 'ʊ', 'k']);
      expect(Ipa.parse(null), isEmpty);
      expect(Ipa.parse('—'), isEmpty);
    });

    test('distinctSounds tekrarları atar', () {
      expect(Ipa.distinctSounds('/ˈbʌbəl/').map((p) => p.symbol), ['b', 'ʌ', 'ə', 'l']);
    });
  });

  group('phonemes verisi', () {
    test('semboller ve yazımlar tekil', () {
      final all = [for (final p in phonemes) ...[p.symbol, ...p.aliases]];
      expect(all.toSet().length, all.length);
    });

    test('her sesin örneği vurgulu harf içerir ve ipucu var', () {
      for (final p in phonemes) {
        expect(p.examples, isNotEmpty, reason: p.symbol);
        expect(p.hint, isNotEmpty, reason: p.symbol);
      }
      final marked = phonemes.where((p) => p.symbol != 'ʔ');
      for (final p in marked) {
        expect(p.examples.first, contains('['), reason: p.symbol);
      }
      expect(Ipa.lookup('θ')!.firstExampleWord, 'think');
    });

    test('her sesin kaydı var, dosyası uygulamada ve lisans bilgisi kayıtlı', () {
      final credited = {for (final c in ipaRecordingCredits) c.id: c};
      for (final p in phonemes) {
        expect(p.audioAssets, isNotEmpty, reason: '${p.symbol} için kayıt yok');
        for (final asset in p.audioAssets) {
          expect(File(asset).existsSync(), isTrue, reason: '$asset eksik');
        }
        for (final id in phonemeRecordings[p.symbol]!) {
          final c = credited[id];
          expect(c, isNotNull, reason: '$id için lisans bilgisi yok');
          expect(c!.author, isNotEmpty, reason: '$id için yazar yok');
          expect(c.license, anyOf('CC BY-SA 3.0', 'CC0', 'Public domain'), reason: id);
        }
      }
      // Yalnızca ikili ünlüler iki kayıtla (art arda) çalınır.
      final combined = phonemes.where((p) => p.isCombinedRecording).map((p) => p.group).toSet();
      expect(combined, {PhonemeGroup.diphthong});
      // Kullanılmayan kayıt dosyası uygulamaya eklenmemiş olmalı.
      final used = phonemeRecordings.values.expand((v) => v).toSet();
      expect(credited.keys.toSet(), used);
    });

    test('Türkçede olmayan sesler işaretli', () {
      final hard = phonemes.where((p) => p.notInTurkish).map((p) => p.symbol).toSet();
      expect(hard, containsAll(['θ', 'ð', 'æ', 'ə', 'ŋ', 'w', 'r']));
      expect(hard, isNot(contains('ʃ')));
    });
  });
}
