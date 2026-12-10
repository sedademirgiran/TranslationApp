import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/history_item.dart';
import '../models/notebook_entry.dart';
import '../models/word_detail.dart';
import 'word_api.dart';

/// Backend olmadan çalışmak için örnek veri. JSON dosyaları backend'in gerçek yanıtlarından
/// alınmıştır (assets/mock); defter ve geçmiş bellekte tutulur.
class MockService implements WordApi {
  final List<NotebookEntry> _notebook = [];
  final List<HistoryItem> _history = [];
  int _nextId = 1;

  @override
  Future<WordDetail> lookup(String text, String from, String to) async {
    final word = text.trim().toLowerCase();
    final detail = await _load('assets/mock/$from-$word.json');
    if (detail == null) throw const ApiException(ApiErrorKind.notFound);
    _history.removeWhere((h) => h.word == word && h.fromLang == from);
    _history.insert(0, HistoryItem(
      word: word, fromLang: from, toLang: to, translation: detail.mainTranslation,
      lastSearchedAt: DateTime.now(), savedEntryId: _savedId(word, from),
    ));
    return detail.copyWith(savedEntryId: () => _savedId(word, from));
  }

  @override
  Future<WordDetail> daily() async {
    final detail = (await _load('assets/mock/daily.json'))!;
    return detail.copyWith(savedEntryId: () => _savedId(detail.word, 'en'));
  }

  @override
  Future<List<NotebookEntry>> getNotebook() async => List.of(_notebook);

  @override
  Future<NotebookEntry> save(String word, String language, String? translation) async {
    if (_savedId(word, language) != null) throw const ApiException(ApiErrorKind.conflict);
    final entry = NotebookEntry(
        id: _nextId++, word: word, language: language, translation: translation, createdAt: DateTime.now());
    _notebook.insert(0, entry);
    return entry;
  }

  @override
  Future<void> unsave(int id) async => _notebook.removeWhere((e) => e.id == id);

  @override
  Future<List<HistoryItem>> getHistory() async => _history
      .map((h) => HistoryItem(
            word: h.word, fromLang: h.fromLang, toLang: h.toLang, translation: h.translation,
            lastSearchedAt: h.lastSearchedAt, savedEntryId: _savedId(h.word, h.fromLang),
          ))
      .toList();

  @override
  Future<void> deleteHistory(String word, String from) async =>
      _history.removeWhere((h) => h.word == word && h.fromLang == from);

  @override
  Future<void> clearHistory() async => _history.clear();

  int? _savedId(String word, String language) {
    for (final e in _notebook) {
      if (e.word == word && e.language == language) return e.id;
    }
    return null;
  }

  Future<WordDetail?> _load(String asset) async {
    try {
      return WordDetail.fromJson(jsonDecode(await rootBundle.loadString(asset)) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
