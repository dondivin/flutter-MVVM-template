import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:fileshare/ui/bottom_sheets/notice/notice_sheet.dart';
import 'package:fileshare/ui/dialogs/error/error_dialog.dart';
import 'package:fileshare/ui/dialogs/info_alert/info_alert_dialog.dart';
import 'package:fileshare/ui/services/app_settings_service.dart';
import 'package:fileshare/ui/services/authentication_service.dart';
import 'package:fileshare/ui/services/browser_service.dart';
import 'package:fileshare/ui/services/cloud_share_service.dart';
import 'package:fileshare/ui/services/connectivity_service.dart';
import 'package:fileshare/ui/services/firestore_service.dart';
import 'package:fileshare/ui/services/football_api_service.dart';
import 'package:fileshare/ui/services/http_service.dart';
import 'package:fileshare/ui/services/loading_service.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/media_upload_service.dart';
import 'package:fileshare/ui/services/match_service.dart';
import 'package:fileshare/ui/services/music_library_service.dart';
import 'package:fileshare/ui/services/notification_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';
import 'package:fileshare/ui/services/session_service.dart';
import 'package:fileshare/ui/services/share_intent_service.dart';
import 'package:fileshare/ui/services/shared_preferences_service.dart';
import 'package:fileshare/ui/services/theme_service.dart';
import 'package:fileshare/ui/services/tmdb_service.dart';
import 'package:fileshare/ui/services/tv_channels_service.dart';
import 'package:fileshare/ui/views/audio/album_detail_view.dart';
import 'package:fileshare/ui/views/audio/artist_detail_view.dart';
import 'package:fileshare/ui/views/audio/equalizer_view.dart';
import 'package:fileshare/ui/views/audio/playlist_detail_view.dart';
import 'package:fileshare/ui/views/browser/browser_view.dart';
import 'package:fileshare/ui/views/cloud_share/cloud_share_view.dart';
import 'package:fileshare/ui/views/files/file_category_view.dart';
import 'package:fileshare/ui/views/files/file_detail_view.dart';
import 'package:fileshare/ui/views/home/home_view.dart';
import 'package:fileshare/ui/views/music_library/music_library_view.dart';
import 'package:fileshare/ui/views/now_playing/now_playing_view.dart';
import 'package:fileshare/ui/views/now_playing/queue_view.dart';
import 'package:fileshare/ui/views/profile/profile_view.dart';
import 'package:fileshare/ui/views/settings/settings_view.dart';
import 'package:fileshare/ui/views/startup/startup_view.dart';
import 'package:fileshare/ui/views/transfer/device_discovery_view.dart';
import 'package:fileshare/ui/views/transfer/file_select_view.dart';
import 'package:fileshare/ui/views/transfer/qr_connect_view.dart';
import 'package:fileshare/ui/views/transfer/transfer_history_view.dart';
import 'package:fileshare/ui/views/transfer/transfer_progress_view.dart';
import 'package:fileshare/ui/views/video_library/video_library_view.dart';
import 'package:fileshare/ui/views/video_player/video_player_view.dart';
import 'package:fileshare/ui/views/watch/watch_view.dart';
// @stacked-import

@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: HomeView),
    MaterialRoute(page: WatchView),
    MaterialRoute(page: ProfileView),
    MaterialRoute(page: SettingsView),
    MaterialRoute(page: BrowserView),
    MaterialRoute(page: FileCategoryView),
    MaterialRoute(page: FileDetailView),
    MaterialRoute(page: VideoLibraryView),
    MaterialRoute(page: MusicLibraryView),
    MaterialRoute(page: DeviceDiscoveryView),
    MaterialRoute(page: FileSelectView),
    MaterialRoute(page: TransferProgressView),
    MaterialRoute(page: TransferHistoryView),
    MaterialRoute(page: QrConnectView),
    MaterialRoute(page: VideoPlayerView),
    MaterialRoute(page: NowPlayingView),
    MaterialRoute(page: QueueView),
    MaterialRoute(page: CloudShareView),
    MaterialRoute(page: AlbumDetailView),
    MaterialRoute(page: ArtistDetailView),
    MaterialRoute(page: PlaylistDetailView),
    MaterialRoute(page: EqualizerView),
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
    LazySingleton(classType: FootballApiService),
    LazySingleton(classType: TvChannelsService),
    LazySingleton(classType: TmdbService),
    LazySingleton(classType: CloudShareService),
    LazySingleton(classType: ShareIntentService),
    LazySingleton(classType: MusicLibraryService),
    LazySingleton(classType: MatchService),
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
