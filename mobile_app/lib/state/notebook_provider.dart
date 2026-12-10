import 'package:material_ui/material_ui.dart';

import '../models/history_item.dart';
import '../models/notebook_entry.dart';
import '../services/word_api.dart';
import 'load_status.dart';

/// Defterim: kaydedilenler ve geçmiş.
class NotebookProvider extends ChangeNotifier {
  NotebookProvider(this._api);

  final WordApi _api;

  LoadStatus _savedStatus = LoadStatus.loading;
  LoadStatus _historyStatus = LoadStatus.loading;
  List<NotebookEntry> _saved = [];
  List<HistoryItem> _history = [];
  ApiException? _error;

  LoadStatus get savedStatus => _savedStatus;
  LoadStatus get historyStatus => _historyStatus;
  List<NotebookEntry> get saved => _saved;
  List<HistoryItem> get history => _history;
  ApiException? get error => _error;

  /// Ana sayfadaki "Son aramalar".
  List<HistoryItem> get recent => _history.take(5).toList();

  Future<void> load() => Future.wait([loadSaved(), loadHistory()]);

  Future<void> loadSaved() async {
    try {
      _saved = await _api.getNotebook();
      _savedStatus = _saved.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on ApiException catch (e) {
      _error = e;
      _savedStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadHistory() async {
    try {
      _history = await _api.getHistory();
      _historyStatus = _history.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on ApiException catch (e) {
      _error = e;
      _historyStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  int? savedIdFor(String word, String language) {
    for (final e in _saved) {
      if (e.word == word && e.language == language) return e.id;
    }
    return null;
  }

  /// Kelimeyi deftere kaydeder; yeni kaydın Id'sini döndürür.
  Future<int> save(String word, String language, String? translation) async {
    int id;
    try {
      id = (await _api.save(word, language, translation)).id;
    } on ApiException catch (e) {
      // Başka bir ekrandan zaten kaydedildiyse listeyi tazelemek yeterli.
      if (e.kind != ApiErrorKind.conflict) rethrow;
      await loadSaved();
      return savedIdFor(word, language)!;
    }
    await load();
    return id;
  }

  Future<void> unsave(int id) async {
    _saved = _saved.where((e) => e.id != id).toList();
    _savedStatus = _saved.isEmpty ? LoadStatus.empty : LoadStatus.data;
    notifyListeners();
    try {
      await _api.unsave(id);
    } finally {
      await load();
    }
  }

  Future<void> removeHistory(HistoryItem item) async {
    _history = _history.where((h) => !(h.word == item.word && h.fromLang == item.fromLang)).toList();
    _historyStatus = _history.isEmpty ? LoadStatus.empty : LoadStatus.data;
    notifyListeners();
    try {
      await _api.deleteHistory(item.word, item.fromLang);
    } finally {
      await loadHistory();
    }
  }

  Future<void> clearHistory() async {
    await _api.clearHistory();
    await loadHistory();
  }
}
