import 'package:material_ui/material_ui.dart';

import '../models/direction.dart';
import '../services/preferences_service.dart';

/// Kullanıcının adı, tema ve varsayılan dil yönü. Hepsi cihazda saklanır.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : _userName = _prefs.getUserName(),
        _themeMode = _prefs.getThemeMode(),
        _defaultDirection = _prefs.getDirection();

  final PreferencesService _prefs;

  String? _userName;
  ThemeMode _themeMode;
  Direction _defaultDirection;

  String? get userName => _userName;
  bool get hasName => _userName != null && _userName!.isNotEmpty;
  ThemeMode get themeMode => _themeMode;
  Direction get defaultDirection => _defaultDirection;

  Future<void> setName(String name) async {
    _userName = name.trim();
    notifyListeners();
    await _prefs.setUserName(_userName!);
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setThemeMode(mode);
  }

  Future<void> setDefaultDirection(Direction direction) async {
    _defaultDirection = direction;
    notifyListeners();
    await _prefs.setDirection(direction);
  }
}
