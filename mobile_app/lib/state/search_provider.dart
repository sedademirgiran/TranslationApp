import 'package:material_ui/material_ui.dart';

import '../models/direction.dart';
import '../models/word_detail.dart';
import '../services/word_api.dart';
import 'load_status.dart';

/// Ana sayfa: arama yönü ve günün kelimesi.
/// Kelime detayları her detay ekranında ayrı yüklenir (eş anlamlıya dokununca ekranlar üst üste açılabilir).
class SearchProvider extends ChangeNotifier {
  SearchProvider(this._api, Direction initialDirection) : _direction = initialDirection;

  final WordApi _api;

  Direction _direction;
  Direction get direction => _direction;

  LoadStatus _dailyStatus = LoadStatus.loading;
  WordDetail? _daily;
  ApiException? _dailyError;

  LoadStatus get dailyStatus => _dailyStatus;
  WordDetail? get daily => _daily;
  ApiException? get dailyError => _dailyError;

  void setDirection(Direction direction) {
    if (direction == _direction) return;
    _direction = direction;
    notifyListeners();
  }

  void swapDirection() => setDirection(_direction.reversed);

  Future<void> loadDaily() async {
    _dailyStatus = LoadStatus.loading;
    notifyListeners();
    try {
      _daily = await _api.daily();
      _dailyStatus = LoadStatus.data;
    } on ApiException catch (e) {
      _dailyError = e;
      _dailyStatus = e.kind == ApiErrorKind.notFound ? LoadStatus.empty : LoadStatus.error;
    }
    notifyListeners();
  }

  /// Kart, defter değişikliğinden sonra kayıt durumunu günceller.
  void updateDailySaved(String word, int? savedId) {
    if (_daily?.word != word) return;
    _daily = _daily!.copyWith(savedEntryId: () => savedId);
    notifyListeners();
  }
}
