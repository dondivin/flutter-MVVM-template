import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:template_project/ui/bottom_sheets/notice/notice_sheet.dart';
import 'package:template_project/ui/dialogs/error/error_dialog.dart';
import 'package:template_project/ui/dialogs/info_alert/info_alert_dialog.dart';
import 'package:template_project/ui/services/app_settings_service.dart';
import 'package:template_project/ui/services/authentication_service.dart';
import 'package:template_project/ui/services/connectivity_service.dart';
import 'package:template_project/ui/services/firestore_service.dart';
import 'package:template_project/ui/services/http_service.dart';
import 'package:template_project/ui/services/loading_service.dart';
import 'package:template_project/ui/services/media_upload_service.dart';
import 'package:template_project/ui/services/notification_service.dart';
import 'package:template_project/ui/services/permission_service.dart';
import 'package:template_project/ui/services/session_service.dart';
import 'package:template_project/ui/services/shared_preferences_service.dart';
import 'package:template_project/ui/services/theme_service.dart';
import 'package:template_project/ui/views/home/home_view.dart';
import 'package:template_project/ui/views/login/login_view.dart';
import 'package:template_project/ui/views/profile/profile_view.dart';
import 'package:template_project/ui/views/register/register_view.dart';
import 'package:template_project/ui/views/settings/settings_view.dart';
import 'package:template_project/ui/views/startup/startup_view.dart';
import 'package:template_project/ui/views/browser/browser_view.dart';
import 'package:template_project/ui/views/watch/watch_view.dart';
import 'package:template_project/ui/services/browser_service.dart';
import 'package:template_project/ui/services/football_api_service.dart';
import 'package:template_project/ui/services/tmdb_service.dart';
import 'package:template_project/ui/services/tv_channels_service.dart';
// @stacked-import

@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: LoginView),
    MaterialRoute(page: RegisterView),
    MaterialRoute(page: HomeView),
    MaterialRoute(page: WatchView),
    MaterialRoute(page: ProfileView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: BrowserView),
    // @stacked-route
  ],
  dependencies: [
    // Stacked Services
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: SnackbarService),
    // @stacked-service

    // App Services
    LazySingleton(classType: SharedPreferencesService),
    LazySingleton(classType: ThemeService),
    LazySingleton(classType: ConnectivityService),
    LazySingleton(classType: FirestoreService),
    LazySingleton(classType: AuthenticationService),
    LazySingleton(classType: NotificationService),
    LazySingleton(classType: SessionService),
    LazySingleton(classType: AppSettingsService),
    LazySingleton(classType: HttpService),
    LazySingleton(classType: MediaUploadService),
    LazySingleton(classType: PermissionService),
    LazySingleton(classType: LoadingService),
    LazySingleton(classType: BrowserService),
    LazySingleton(classType: TvChannelsService),
    LazySingleton(classType: FootballApiService),
    LazySingleton(classType: TmdbService),
  ],
  bottomsheets: [
    StackedBottomsheet(classType: NoticeSheet),
    // @stacked-bottom-sheet
  ],
  dialogs: [
    StackedDialog(classType: InfoAlertDialog),
    StackedDialog(classType: ErrorDialog),
    // @stacked-dialog
  ],
)
class App {}
