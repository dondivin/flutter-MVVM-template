import 'package:stacked/stacked.dart';
import 'package:template_project/app/app.dialogs.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/app/app.router.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/user_model.dart';
import 'package:template_project/ui/common/utils/snackbar_helper.dart';
import 'package:template_project/ui/services/authentication_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';
import 'package:template_project/ui/services/theme_service.dart';
import 'package:template_project/ui/services/user_service.dart';

class ProfileViewModel extends AppBaseViewModel {
  final _userService = locator<UserService>();
  final _authService = locator<AuthenticationService>();
  final _themeService = locator<ThemeService>();
  final _sessionService = locator<SessionService>();
  final _sharedPrefs = locator<SharedPreferencesService>();

  AppUser? get currentUser => _userService.currentUser;
  String get userName => currentUser?.name ?? _sharedPrefs.userName ?? 'Unknown';
  String get userEmail => currentUser?.email ?? _sharedPrefs.userEmail ?? '';
  String get userRole => currentUser?.role.name ?? _sharedPrefs.userRole ?? 'member';
  String? get userPhotoUrl => currentUser?.photoUrl;
  bool get isDarkMode => _themeService.isDarkMode;

  Duration get sessionRemaining => _sessionService.remainingTime;
  bool get isSessionActive => _sessionService.isActive;

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _sessionService,
      ];

  Future<void> logout() async {
    final response = await dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Sign Out?',
      description: 'Are you sure you want to sign out of your account?',
      data: {'type': 'warning'},
    );

    if (response?.confirmed != true) return;

    await runSafe(() async {
      await _sessionService.endSession();
      await _authService.signOut();
      await _sharedPrefs.clearSession();
      await navigationService.replaceWithLoginView();
    }, errorMessage: 'Failed to sign out.');
  }

  Future<void> editProfile() async {
    await dialogService.showCustomDialog(
      variant: DialogType.infoAlert,
      title: 'Edit Profile',
      description: 'Profile editing will be available in the next version. Stay tuned!',
      data: {'type': 'info'},
    );
  }

  Future<void> toggleTheme() async {
    await _themeService.toggleTheme();
    SnackbarHelper.info(isDarkMode ? 'Dark mode enabled' : 'Light mode enabled');
    rebuildUi();
  }
}
