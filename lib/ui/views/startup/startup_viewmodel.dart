import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/services/authentication_service.dart';
import 'package:template_project/ui/services/app_settings_service.dart';
import 'package:template_project/ui/services/connectivity_service.dart';
import 'package:template_project/ui/services/logger_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _authService = locator<AuthenticationService>();
  final _userService = locator<UserService>();
  final _sessionService = locator<SessionService>();
  final _sharedPrefs = locator<SharedPreferencesService>();
  final _connectivityService = locator<ConnectivityService>();
  final _appSettingsService = locator<AppSettingsService>();

  Future<void> runStartupLogic() async {
    LoggerService.info('Starting app initialization...', tag: 'Startup');

    try {
      // 1. Check connectivity
      final isOnline = await _connectivityService.checkConnectivity();
      LoggerService.info('Online: $isOnline', tag: 'Startup');

      // 2. Load app settings (graceful — fails silently if Firebase isn't configured)
      if (isOnline) {
        try {
          await _appSettingsService.loadSettings();
          LoggerService.info('App settings loaded', tag: 'Startup');
        } catch (e) {
          LoggerService.warning('Could not load app settings: $e', tag: 'Startup');
        }
      }

      // 3. Check if user has an existing session
      final hasSession = _sessionService.isSessionValid();
      final isLoggedIn = _authService.isLoggedIn;
      final savedUserId = _sharedPrefs.userId;

      LoggerService.info(
        'Session valid: $hasSession, Logged in: $isLoggedIn, User ID: $savedUserId',
        tag: 'Startup',
      );

      // 4. Route based on auth state
      if (isLoggedIn && savedUserId != null) {
        try {
          await _userService.loadUser();
        } catch (e) {
          LoggerService.warning('Could not load user: $e', tag: 'Startup');
        }
        _sessionService.restoreSession(
          _sharedPrefs.sessionLoginTime ?? DateTime.now(),
        );
        LoggerService.info('Restoring session, navigating to home', tag: 'Startup');
        await _navigationService.replaceWithHomeView();
      } else {
        LoggerService.info('No session found, navigating to login', tag: 'Startup');
        await _navigationService.replaceWithLoginView();
      }
    } catch (e) {
      LoggerService.error('Startup error, falling back to login', tag: 'Startup', error: e);
      await _navigationService.replaceWithLoginView();
    }
  }
}
