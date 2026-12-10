import 'dart:convert';
import 'dart:io';

import 'package:entrsozluk/core/ipa.dart';
import 'package:entrsozluk/data/phonemes.dart';
import 'package:flutter_test/flutter_test.dart';

/// Okunuş rehberinin veri doğruluğu: her sesin örnek kelimeleri, Wiktionary'deki gerçek okunuşlarında
/// o sesi içermelidir (ör. "think" → /θɪŋk/ içinde θ). Okunuşlar `tool/fetch_example_ipa.dart` ile
/// alınıp test/fixtures/example_ipa.json dosyasına kaydedilmiştir; test internetsiz çalışır.
void main() {
  final fixture = jsonDecode(File('test/fixtures/example_ipa.json').readAsStringSync()) as Map<String, dynamic>;
  final words = (fixture['words'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as List).cast<String>()));

  test('fikstür tüm örnek kelimeleri içerir', () {
    for (final p in phonemes) {
      for (final e in p.examples) {
        final w = Phoneme.plainExample(e);
        expect(words[w], isNotNull, reason: '$w fikstürde yok; tool/fetch_example_ipa.dart çalıştırılmalı');
        expect(words[w], isNotEmpty, reason: '$w için Wiktionary okunuşu bulunamadı');
      }
    }
  });

  for (final p in phonemes) {
    test('${p.symbol}: örnek kelimelerin okunuşunda bu ses geçer', () {
      for (final e in p.examples) {
        final w = Phoneme.plainExample(e);
        final ipas = words[w] ?? const <String>[];
        // İngiliz ya da Amerikan okunuşlarından en az birinde ses bulunmalı.
        expect(ipas.any((ipa) => Ipa.parse(ipa).contains(p)), isTrue,
            reason: '"$w" okunuşları ${ipas.join(' , ')} içinde ${p.symbol} yok');
      }
    });
  }

  test('işaretli harfler kelimenin içinde ve kelime başına tek işaret', () {
    for (final p in phonemes) {
      for (final e in p.examples) {
        expect(RegExp(r'\[[^\]]+\]').allMatches(e).length, lessThanOrEqualTo(1), reason: e);
        expect(e.replaceAll(RegExp(r'[\[\]]'), ''), Phoneme.plainExample(e));
      }
    }
  });
}
