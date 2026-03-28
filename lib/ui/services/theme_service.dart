import 'package:flutter/material.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/utils/app_enums.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';

class ThemeService extends ChangeNotifier {
  final _sharedPrefs = locator<SharedPreferencesService>();

  ThemeMode _themeMode = ThemeMode.light;
  AppStyle _appStyle = AppStyle.neumorphic;

  ThemeMode get themeMode => _themeMode;
  AppStyle get appStyle => _appStyle;

  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isNeumorphic => _appStyle == AppStyle.neumorphic;

  void initialize() {
    final savedTheme = _sharedPrefs.theme;
    _themeMode = savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;

    final savedStyle = _sharedPrefs.appStyle;
    _appStyle = savedStyle == 'material' ? AppStyle.material : AppStyle.neumorphic;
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

  Future<void> setAppStyle(AppStyle style) async {
    _appStyle = style;
    await _sharedPrefs.setAppStyle(style == AppStyle.material ? 'material' : 'neumorphic');
    notifyListeners();
  }
}
