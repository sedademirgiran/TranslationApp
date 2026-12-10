import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/direction.dart';

/// Cihazda saklanan tercihler. Kullanıcının adı backend'e gönderilmez.
class PreferencesService {
  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async => PreferencesService(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  static const _userName = 'userName';
  static const _themeMode = 'themeMode';
  static const _direction = 'defaultDirection';

  String? getUserName() => _prefs.getString(_userName);
  Future<void> setUserName(String name) => _prefs.setString(_userName, name);

  ThemeMode getThemeMode() =>
      ThemeMode.values.firstWhere((m) => m.name == _prefs.getString(_themeMode), orElse: () => ThemeMode.system);
  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(_themeMode, mode.name);

  Direction getDirection() => Direction.fromName(_prefs.getString(_direction));
  Future<void> setDirection(Direction direction) => _prefs.setString(_direction, direction.name);
}
