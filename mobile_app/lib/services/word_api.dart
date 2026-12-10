import '../models/history_item.dart';
import '../models/notebook_entry.dart';
import '../models/word_detail.dart';

/// Backend ile konuşan servisin sözleşmesi. [ApiService] gerçek backend'i,
/// [MockService] örnek veriyi kullanır; ekranlar hangisinin çalıştığını bilmez.
abstract class WordApi {
  Future<WordDetail> lookup(String text, String from, String to);
  Future<WordDetail> daily();

  Future<List<NotebookEntry>> getNotebook();
  Future<NotebookEntry> save(String word, String language, String? translation);
  Future<void> unsave(int id);

  Future<List<HistoryItem>> getHistory();
  Future<void> deleteHistory(String word, String from);
  Future<void> clearHistory();
}

enum ApiErrorKind {
  /// Kelime bulunamadı (404).
  notFound,

  /// Kelime zaten defterde (409).
  conflict,

  /// Geçersiz istek (400).
  invalid,

  /// Backend'e ulaşılamadı (bağlantı hatası, zaman aşımı).
  network,

  /// Backend sözlük/çeviri servisine ulaşamadı (503) ya da beklenmeyen bir hata oluştu.
  server,
}

class ApiException implements Exception {
  const ApiException(this.kind, [this.detail]);

  final ApiErrorKind kind;
  final String? detail;

  /// Kullanıcıya gösterilecek Türkçe mesaj.
  String get message => switch (kind) {
    ApiErrorKind.notFound => 'Bu kelime sözlükte bulunamadı.',
    ApiErrorKind.conflict => 'Bu kelime zaten defterinde.',
    ApiErrorKind.invalid => detail ?? 'Arama geçersiz.',
    ApiErrorKind.network => 'Sunucuya ulaşılamadı. Backend\'in çalıştığından emin ol.',
    // Backend'in Türkçe açıklaması (ör. "Servis şu an yoğun…") varsa o gösterilir.
    ApiErrorKind.server =>
      detail ?? 'Sözlük servisine şu an ulaşılamıyor. İnternet bağlantını kontrol edip tekrar dene.',
  };

  @override
  String toString() => 'ApiException($kind, $detail)';
}
