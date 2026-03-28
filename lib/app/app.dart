import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:fileshare/ui/bottom_sheets/notice/notice_sheet.dart';
import 'package:fileshare/ui/dialogs/error/error_dialog.dart';
import 'package:fileshare/ui/dialogs/info_alert/info_alert_dialog.dart';
import 'package:fileshare/ui/services/app_settings_service.dart';
import 'package:fileshare/ui/services/authentication_service.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/firestore_service.dart';
import 'package:fileshare/ui/services/http_service.dart';
import 'package:fileshare/ui/services/loading_service.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/media_upload_service.dart';
import 'package:fileshare/ui/services/notification_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';
import 'package:fileshare/ui/services/session_service.dart';
import 'package:fileshare/ui/services/shared_preferences_service.dart';
import 'package:fileshare/ui/services/theme_service.dart';
import 'package:fileshare/ui/views/home/home_view.dart';
import 'package:fileshare/ui/views/login/login_view.dart';
import 'package:fileshare/ui/views/profile/profile_view.dart';
import 'package:fileshare/ui/views/register/register_view.dart';
import 'package:fileshare/ui/views/settings/settings_view.dart';
import 'package:fileshare/ui/views/startup/startup_view.dart';
import 'package:fileshare/ui/views/browser/browser_view.dart';
import 'package:fileshare/ui/views/files/file_category_view.dart';
import 'package:fileshare/ui/views/video_library/video_library_view.dart';
import 'package:fileshare/ui/views/music_library/music_library_view.dart';
import 'package:fileshare/ui/services/browser_service.dart';
// @stacked-import

@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: LoginView),
    MaterialRoute(page: RegisterView),
    MaterialRoute(page: HomeView),
    MaterialRoute(page: ProfileView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: BrowserView),
    MaterialRoute(page: FileCategoryView),
    MaterialRoute(page: VideoLibraryView),
    MaterialRoute(page: MusicLibraryView),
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
    LazySingleton(classType: LocalDbService),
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
