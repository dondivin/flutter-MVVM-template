import 'package:shared_preferences/shared_preferences.dart';
import 'package:stacked/stacked.dart';

class SharedPreferencesService with ListenableServiceMixin {
  late SharedPreferences _prefs;

  static const String _themeKey = 'theme';
  static const String _appStyleKey = 'app_style';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _userRoleKey = 'user_role';
  static const String _sessionLoginTimeKey = 'session_login_time';

  final ReactiveValue<String> _theme = ReactiveValue<String>('light');
  final ReactiveValue<String> _appStyle = ReactiveValue<String>('neumorphic');
  final ReactiveValue<String?> _userId = ReactiveValue<String?>(null);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _theme.value = _prefs.getString(_themeKey) ?? 'light';
    _appStyle.value = _prefs.getString(_appStyleKey) ?? 'neumorphic';
    _userId.value = _prefs.getString(_userIdKey);
    listenToReactiveValues([_theme, _appStyle, _userId]);
  }

  // Theme
  String get theme => _theme.value;
  bool get isDarkMode => _theme.value == 'dark';

  Future<void> setTheme(String theme) async {
    await _prefs.setString(_themeKey, theme);
    _theme.value = theme;
  }

  Future<void> toggleTheme() async {
    final newTheme = _theme.value == 'dark' ? 'light' : 'dark';
    await setTheme(newTheme);
  }

  // App Style
  String get appStyle => _appStyle.value;

  Future<void> setAppStyle(String style) async {
    await _prefs.setString(_appStyleKey, style);
    _appStyle.value = style;
  }

  // User Session
  String? get userId => _userId.value;
  String? get userEmail => _prefs.getString(_userEmailKey);
  String? get userName => _prefs.getString(_userNameKey);
  String? get userRole => _prefs.getString(_userRoleKey);

  DateTime? get sessionLoginTime {
    final timeStr = _prefs.getString(_sessionLoginTimeKey);
    if (timeStr == null) return null;
    return DateTime.tryParse(timeStr);
  }

  Future<void> setUserId(String userId) async {
    await _prefs.setString(_userIdKey, userId);
    _userId.value = userId;
  }

  Future<void> saveSession({
    required String userId,
    required String email,
    String? name,
    String? role,
  }) async {
    await _prefs.setString(_userIdKey, userId);
    await _prefs.setString(_userEmailKey, email);
    if (name != null) await _prefs.setString(_userNameKey, name);
    if (role != null) await _prefs.setString(_userRoleKey, role);
    await _prefs.setString(
      _sessionLoginTimeKey,
      DateTime.now().toIso8601String(),
    );
    _userId.value = userId;
  }

  Future<void> clearSession() async {
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_userEmailKey);
    await _prefs.remove(_userNameKey);
    await _prefs.remove(_userRoleKey);
    await _prefs.remove(_sessionLoginTimeKey);
    _userId.value = null;
  }

  Future<void> clear() async {
    await _prefs.clear();
    _theme.value = 'light';
    _appStyle.value = 'neumorphic';
    _userId.value = null;
  }
}
