import 'package:flutter/material.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';

class ThemeService extends ChangeNotifier {
  final _sharedPrefs = locator<SharedPreferencesService>();

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void initialize() {
    final saved = _sharedPrefs.theme;
    _themeMode = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await _sharedPrefs.setTheme(isDarkMode ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _sharedPrefs.setTheme(mode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }
}
