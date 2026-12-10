import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/history_item.dart';
import '../models/notebook_entry.dart';
import '../models/word_detail.dart';
import 'word_api.dart';

/// Yerel ASP.NET Core backend'ine HTTP ile bağlanır.
class ApiService implements WordApi {
  ApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<WordDetail> lookup(String text, String from, String to) async =>
      WordDetail.fromJson(await _get('/api/words/lookup', {'text': text, 'from': from, 'to': to}));

  @override
  Future<WordDetail> daily() async => WordDetail.fromJson(await _get('/api/words/daily'));

  @override
  Future<List<NotebookEntry>> getNotebook() async =>
      (await _get('/api/notebook') as List<dynamic>).map((e) => NotebookEntry.fromJson(e)).toList();

  @override
  Future<NotebookEntry> save(String word, String language, String? translation) async => NotebookEntry.fromJson(
    await _send('POST', '/api/notebook', body: {'word': word, 'language': language, 'translation': translation}),
  );

  @override
  Future<void> unsave(int id) => _send('DELETE', '/api/notebook/$id');

  @override
  Future<List<HistoryItem>> getHistory() async =>
      (await _get('/api/history') as List<dynamic>).map((e) => HistoryItem.fromJson(e)).toList();

  @override
  Future<void> deleteHistory(String word, String from) =>
      _send('DELETE', '/api/history/${Uri.encodeComponent(word)}', query: {'from': from});

  @override
  Future<void> clearHistory() => _send('DELETE', '/api/history');

  /// GET istekleri yan etkisizdir; geçici bir bağlantı hatasında bir kez daha denenir.
  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    try {
      return await _send('GET', path, query: query);
    } on ApiException catch (e) {
      if (e.kind != ApiErrorKind.network) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return _send('GET', path, query: query);
    }
  }

  Future<dynamic> _send(String method, String path, {Map<String, String>? query, Object? body}) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers['Accept'] = 'application/json';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      response = await http.Response.fromStream(await _client.send(request).timeout(AppConfig.requestTimeout));
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.network);
    } on http.ClientException {
      // Bağlantı hatası (Android'de SocketException da bunun alt türüdür).
      throw const ApiException(ApiErrorKind.network);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
    }
    // Beklenmeyen sunucu hatalarının (500) açıklaması teknik ve İngilizcedir; kullanıcıya gösterilmez.
    throw ApiException(
      _kindFor(response.statusCode),
      response.statusCode >= 500 && response.statusCode != 503 ? null : _problemTitle(response),
    );
  }

  static ApiErrorKind _kindFor(int status) => switch (status) {
    400 => ApiErrorKind.invalid,
    404 => ApiErrorKind.notFound,
    409 => ApiErrorKind.conflict,
    _ => ApiErrorKind.server,
  };

  /// Backend hataları ProblemDetails biçimindedir; Türkçe açıklama varsa kullanılır.
  static String? _problemTitle(http.Response response) {
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return (json['detail'] ?? json['title']) as String?;
    } catch (_) {
      return null;
    }
  }
}
