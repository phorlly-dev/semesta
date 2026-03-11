import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeManager with ChangeNotifier {
  final _key = "app_theme_mode";
  final _box = Hive.box<String>('settings');

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  ThemeManager() {
    final stored = _box.get(_key, defaultValue: 'system');
    switch (stored) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;

      case 'dark':
        _themeMode = ThemeMode.dark;
        break;

      default:
        _themeMode = ThemeMode.system;
    }

    notifyListeners();
  }

  void toggleTheme(BuildContext context) async {
    if (_themeMode == ThemeMode.system) {
      // Switch to the opposite of what you see now
      _themeMode = context.isDarkMode ? ThemeMode.light : ThemeMode.dark;
    } else {
      // Flip between explicit light/dark
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    }

    // SAVE to prefs
    await _box.put(_key, _themeMode.name); // "light" / "dark"

    notifyListeners();
  }
}
