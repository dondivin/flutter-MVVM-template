// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// StackedLocatorGenerator
// **************************************************************************

// ignore_for_file: public_member_api_docs, implementation_imports, depend_on_referenced_packages

import 'package:stacked_services/src/bottom_sheet/bottom_sheet_service.dart';
import 'package:stacked_services/src/dialog/dialog_service.dart';
import 'package:stacked_services/src/navigation/navigation_service.dart';
import 'package:stacked_services/src/snackbar/snackbar_service.dart';
import 'package:stacked_shared/stacked_shared.dart';

import '../ui/services/app_settings_service.dart';
import '../ui/services/authentication_service.dart';
import '../ui/services/browser_service.dart';
import '../ui/services/cloud_share_service.dart';
import '../ui/services/connectivity_service.dart';
import '../ui/services/firestore_service.dart';
import '../ui/services/football_api_service.dart';
import '../ui/services/http_service.dart';
import '../ui/services/loading_service.dart';
import '../ui/services/local_db_service.dart';
import '../ui/services/match_service.dart';
import '../ui/services/media_upload_service.dart';
import '../ui/services/music_library_service.dart';
import '../ui/services/notification_service.dart';
import '../ui/services/permission_service.dart';
import '../ui/services/session_service.dart';
import '../ui/services/share_intent_service.dart';
import '../ui/services/shared_preferences_service.dart';
import '../ui/services/theme_service.dart';
import '../ui/services/tmdb_service.dart';
import '../ui/services/tv_channels_service.dart';

final locator = StackedLocator.instance;

Future<void> setupLocator(
    {String? environment, EnvironmentFilter? environmentFilter}) async {
// Register environments
  locator.registerEnvironment(
      environment: environment, environmentFilter: environmentFilter);

// Register dependencies
  locator.registerLazySingleton(() => BottomSheetService());
  locator.registerLazySingleton(() => DialogService());
  locator.registerLazySingleton(() => NavigationService());
  locator.registerLazySingleton(() => SnackbarService());
  locator.registerLazySingleton(() => SharedPreferencesService());
  locator.registerLazySingleton(() => ThemeService());
  locator.registerLazySingleton(() => ConnectivityService());
  locator.registerLazySingleton(() => FirestoreService());
  locator.registerLazySingleton(() => AuthenticationService());
  locator.registerLazySingleton(() => NotificationService());
  locator.registerLazySingleton(() => SessionService());
  locator.registerLazySingleton(() => AppSettingsService());
  locator.registerLazySingleton(() => HttpService());
  locator.registerLazySingleton(() => MediaUploadService());
  locator.registerLazySingleton(() => PermissionService());
  locator.registerLazySingleton(() => LoadingService());
  locator.registerLazySingleton(() => BrowserService());
  locator.registerLazySingleton(() => LocalDbService());
  locator.registerLazySingleton(() => FootballApiService());
  locator.registerLazySingleton(() => TvChannelsService());
  locator.registerLazySingleton(() => TmdbService());
  locator.registerLazySingleton(() => CloudShareService());
  locator.registerLazySingleton(() => ShareIntentService());
  locator.registerLazySingleton(() => MusicLibraryService());
  locator.registerLazySingleton(() => MatchService());
}
