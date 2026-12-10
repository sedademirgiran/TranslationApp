import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

/// Telaffuz: Free Dictionary'nin ses dosyası varsa onu çalar, yoksa cihazın metin okuma motorunu kullanır.
/// Okunuş rehberindeki sesler (IPA) uygulamaya gömülü kayıtlardan çalınır.
///
/// Her çalmadan önce oynatıcı durdurulur. just_audio'da bir kayıt bitince oynatıcı "çalıyor" durumunda
/// kalır; durdurulmazsa yeni kayıt başlamaz ve önceki ses (ör. rehberdeki θ) takılı kalır.
class AudioService {
  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  Future<void> speak(String word, {String? audioUrl, String language = 'en'}) async {
    await _stopAll();
    if (audioUrl != null) {
      try {
        await _player.setUrl(audioUrl);
        _start();
        return;
      } catch (_) {
        // Ses dosyası açılamazsa metin okumaya geçilir.
      }
    }
    await _tts.setLanguage(language == 'tr' ? 'tr-TR' : 'en-US');
    await _tts.speak(word);
  }

  /// Uygulamaya gömülü ses kayıtlarını sırayla çalar (ör. ikili ünlü için iki ünlü art arda).
  /// Kelime okunmaz; yalnızca sesin kendisi duyulur.
  Future<void> playAssets(List<String> assetPaths) async {
    if (assetPaths.isEmpty) return;
    await _stopAll();
    await _player.setAudioSources([for (final p in assetPaths) AudioSource.asset(p)]);
    _start();
  }

  Future<void> _stopAll() async {
    await _tts.stop();
    await _player.stop();
  }

  /// play() çalma bitene ya da durdurulana kadar tamamlanmaz; beklenirse düğme kilitlenir.
  void _start() => unawaited(_player.play().catchError((Object _) {}));

  Future<void> dispose() async {
    await _player.dispose();
    await _tts.stop();
  }
}
