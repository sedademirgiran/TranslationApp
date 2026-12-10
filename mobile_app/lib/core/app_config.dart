import 'package:flutter/foundation.dart';

/// Uygulama ayarları. Değerler derleme sırasında `--dart-define` ile değiştirilebilir:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:5000
///   flutter run --dart-define=USE_MOCK=true   (backend olmadan örnek veriyle)
class AppConfig {
  AppConfig._();

  static const _overrideUrl = String.fromEnvironment('API_BASE_URL');

  static const bool useMock = bool.fromEnvironment('USE_MOCK');

  /// Android emülatörü bilgisayara 10.0.2.2 adresiyle ulaşır;
  /// iOS simülatörü ve tarayıcı (web) localhost kullanır.
  static String get baseUrl {
    if (_overrideUrl.isNotEmpty) return _overrideUrl;
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return isAndroid ? 'http://10.0.2.2:5000' : 'http://localhost:5000';
  }

  static const Duration requestTimeout = Duration(seconds: 30);
}
