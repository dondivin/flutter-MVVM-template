import 'package:stacked/stacked.dart';
import 'package:template_project/app/app.bottomsheets.dart';
import 'package:template_project/app/app.dialogs.dart';
import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/utils/app_enums.dart';
import 'package:template_project/ui/common/utils/snackbar_helper.dart';
import 'package:template_project/ui/services/connectivity_service.dart';
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/notification_service.dart';
import 'package:template_project/ui/services/permission_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';
import 'package:template_project/ui/services/theme_service.dart';

class SettingsViewModel extends AppBaseViewModel {
  final _themeService = locator<ThemeService>();
  final _connectivityService = locator<ConnectivityService>();
  final _permissionService = locator<PermissionService>();
  final _notificationService = locator<NotificationService>();
  final _sharedPrefs = locator<SharedPreferencesService>();

  // --- Tab State ---
  int _settingsTabIndex = 0;
  int get settingsTabIndex => _settingsTabIndex;

  void setSettingsTab(int index) {
    _settingsTabIndex = index;
    rebuildUi();
  }

  // --- General Settings ---
  bool get isDarkMode => _themeService.isDarkMode;
  AppStyle get appStyle => _themeService.appStyle;
  bool get isOnline => _connectivityService.isOnline;
  String get appVersion => '1.0.0';
  String get environmentName => EnvironmentService.current.name.toUpperCase();

  // --- Select State ---
  String? _selectedLanguage;
  String? get selectedLanguage => _selectedLanguage;
  final List<String> languages = ['English', 'French', 'Kinyarwanda', 'Swahili', 'Spanish'];

  String? _selectedCategories;
  String? get selectedCategories => _selectedCategories;
  final List<String> categories = [
    'Technology',
    'Design',
    'Business',
    'Health',
    'Education',
    'Sports'
  ];

  void onLanguageChanged(String? value) {
    _selectedLanguage = value;
    SnackbarHelper.info('Language set to $value');
    rebuildUi();
  }

  void onCategoriesChanged(String? value) {
    _selectedCategories = value;
    rebuildUi();
  }

  // --- Actions ---
  Future<void> toggleTheme() async {
    await _themeService.toggleTheme();
    rebuildUi();
  }

  Future<void> setAppStyle(AppStyle style) async {
    await _themeService.setAppStyle(style);
    rebuildUi();
  }

  Future<void> requestNotificationPermission() async {
    final granted = await _permissionService.requestNotification();
    if (granted) {
      SnackbarHelper.success('Notification permission granted');
    }
  }

  Future<void> sendTestNotification() async {
    await requestNotificationPermission();
    await _notificationService.show(
      id: 0,
      title: 'Test Notification',
      body: 'This is a test notification from your template app.',
    );
    SnackbarHelper.info('Test notification sent');
  }

  Future<void> clearAppData() async {
    final response = await dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Clear All Data?',
      description: 'This will remove all cached data and preferences. This action cannot be undone.',
      data: {'type': 'error'},
    );

    if (response?.confirmed == true) {
      await runSafe(() async {
        await _sharedPrefs.clear();
        SnackbarHelper.success('App data cleared');
        rebuildUi();
      }, errorMessage: 'Failed to clear data');
    }
  }

  // --- Dialog / Sheet Demos ---
  Future<void> showInfoDialog() async {
    await dialogService.showCustomDialog(
      variant: DialogType.infoAlert,
      title: 'Info Alert Dialog',
      description: 'This is the InfoAlertDialog component. It can display information with a gradient icon badge.',
      data: {'type': 'info'},
    );
  }

  Future<void> showSuccessDialog() async {
    await dialogService.showCustomDialog(
      variant: DialogType.infoAlert,
      title: 'Success!',
      description: 'This is the InfoAlertDialog in success mode, showing a verified checkmark.',
      data: {'type': 'success'},
    );
  }

  Future<void> showErrorDialog() async {
    await dialogService.showCustomDialog(
      variant: DialogType.error,
      title: 'Error Dialog',
      description: 'This is the ErrorDialog component. Use it for error messages and confirmations.',
      data: {'type': 'error'},
    );
  }

  Future<void> showNoticeSheet() async {
    await bottomSheetService.showCustomSheet(
      variant: BottomSheetType.notice,
      title: 'Notice Sheet',
      description:
          'This is the NoticeSheet bottom sheet component. Great for quick notices, tips, or warnings.',
    );
  }
}
