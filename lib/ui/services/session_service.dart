import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/services/logger_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class SessionService with ListenableServiceMixin, WidgetsBindingObserver {
  static const int sessionDurationMinutes = 60;

  final _navigationService = locator<NavigationService>();
  final _sharedPrefs = locator<SharedPreferencesService>();
  final _snackbarService = locator<SnackbarService>();

  Timer? _sessionTimer;
  DateTime? _sessionStartTime;
  bool _isActive = false;

  bool get isActive => _isActive;

  Duration get remainingTime {
    if (_sessionStartTime == null) return Duration.zero;
    final elapsed = DateTime.now().difference(_sessionStartTime!);
    final remaining =
        const Duration(minutes: sessionDurationMinutes) - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool isSessionValid() {
    final loginTime = _sharedPrefs.sessionLoginTime;
    if (loginTime == null || _sharedPrefs.userId == null) return false;
    final elapsed = DateTime.now().difference(loginTime);
    return elapsed.inMinutes < sessionDurationMinutes;
  }

  void startSession() {
    _sessionStartTime = DateTime.now();
    _isActive = true;
    _startTimer();
    WidgetsBinding.instance.addObserver(this);
    notifyListeners();
  }

  void restoreSession(DateTime loginTime) {
    _sessionStartTime = loginTime;
    _isActive = true;

    final elapsed = DateTime.now().difference(loginTime);
    final remaining =
        const Duration(minutes: sessionDurationMinutes) - elapsed;

    if (remaining.isNegative || remaining == Duration.zero) {
      _expireSession();
      return;
    }

    _startTimerWithDuration(remaining);
    WidgetsBinding.instance.addObserver(this);
    notifyListeners();
  }

  void _startTimer() {
    _cancelTimer();
    _sessionTimer = Timer(
      const Duration(minutes: sessionDurationMinutes),
      _expireSession,
    );
  }

  void _startTimerWithDuration(Duration duration) {
    _cancelTimer();
    _sessionTimer = Timer(duration, _expireSession);
  }

  void _cancelTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  Future<void> _expireSession() async {
    LoggerService.info('Session expired', tag: 'Session');
    await endSession();

    _snackbarService.showCustomSnackBar(
      message: 'Session expired. Please log in again.',
      variant: 'info',
      duration: const Duration(seconds: 4),
    );
    _navigationService.clearStackAndShow(Routes.loginView);
  }

  Future<void> endSession() async {
    _cancelTimer();
    _isActive = false;
    _sessionStartTime = null;
    WidgetsBinding.instance.removeObserver(this);
    await _sharedPrefs.clearSession();
    locator<UserService>().clearUser();
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isActive) return;

    if (state == AppLifecycleState.resumed) {
      final loginTime = _sharedPrefs.sessionLoginTime;
      if (loginTime == null) {
        _expireSession();
        return;
      }

      final elapsed = DateTime.now().difference(loginTime);
      if (elapsed >= const Duration(minutes: sessionDurationMinutes)) {
        _expireSession();
      } else {
        final remaining =
            const Duration(minutes: sessionDurationMinutes) - elapsed;
        _startTimerWithDuration(remaining);
      }
    }
  }

  void dispose() {
    _cancelTimer();
    WidgetsBinding.instance.removeObserver(this);
  }
}
