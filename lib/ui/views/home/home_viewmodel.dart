import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/firebase_match_model.dart';
import 'package:fileshare/ui/common/model/football_match_model.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/common/repo/transfer_history_repo.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';
import 'package:fileshare/ui/services/match_service.dart';
import 'package:fileshare/ui/services/p2p_connection_service.dart';
import 'package:fileshare/ui/services/video_player_service.dart';
import 'package:fileshare/ui/views/transfer/device_discovery_viewmodel.dart';
import 'package:fileshare/ui/views/video_player/video_player_view.dart';

class HomeViewModel extends AppBaseViewModel {
  final _p2p = locator<P2PConnectionService>();
  final _matchService = locator<MatchService>();
  final _audioPlayer = locator<AudioPlayerService>();
  final _videoPlayer = locator<VideoPlayerService>();
  final _scanner = locator<FileScannerService>();
  final _historyRepo = TransferHistoryRepo();

  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  String get deviceName => _p2p.userName;
  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ── Matches ──

  bool get isMatchesLoading => _matchService.isLoading;
  List<FirebaseMatch> get firebaseMatches => _matchService.firebaseMatches;
  List<FootballMatchModel> get apiMatches => _matchService.apiMatches;
  DateTime get serverNow => _matchService.serverNow;
  int get totalMatchCount => _matchService.totalMatchCount;

  // ── Audio ──

  FileItem? get currentTrack => _audioPlayer.currentTrack;
  bool get isMusicPlaying => _audioPlayer.isPlaying;
  Duration get musicPosition => _audioPlayer.position;
  Duration get musicDuration => _audioPlayer.duration;

  // ── Videos ──

  List<FileItem> get recentVideos {
    final videos = _scanner.getFilesByCategory(FileCategory.video);
    return videos.take(10).toList();
  }

  // ── Music ──

  List<FileItem> get recentMusic {
    final songs = _scanner.getFilesByCategory(FileCategory.audio);
    return songs.take(10).toList();
  }

  // ── Transfers ──

  List<TransferTask> get recentTransfers {
    return _historyRepo.getAll().take(5).toList();
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _matchService,
        _audioPlayer,
        _scanner,
      ];

  void setCurrentTab(int index) {
    _currentTabIndex = index;
    rebuildUi();
  }

  Future<void> initialise() async {
    await _matchService.init();
    if (_scanner.allFiles.isEmpty) {
      final granted = await _scanner.requestPermissions();
      if (granted) await _scanner.scanFiles();
    }
    rebuildUi();
  }

  // ── Navigation ──

  void openBrowser({String? url}) {
    navigationService.navigateToBrowserView(initialUrl: url);
  }

  void openSettings() {
    navigationService.navigateToSettingsView();
  }

  void openWatch() {
    setCurrentTab(4);
  }

  void startSending() {
    navigationService.navigateToDeviceDiscoveryView(mode: DiscoveryMode.send);
  }

  void startReceiving() {
    navigationService.navigateToDeviceDiscoveryView(mode: DiscoveryMode.receive);
  }

  void openTransferHistory() {
    navigationService.navigateToTransferHistoryView();
  }

  void openNowPlaying() {
    navigationService.navigateToNowPlayingView();
  }

  void openFirebaseMatchInBrowser(FirebaseMatch match) {
    if (match.matchUrl.isNotEmpty) {
      openBrowser(url: match.matchUrl);
    }
  }

  void openApiMatchInBrowser(FootballMatchModel match) {
    final url = match.embedUrl ??
        'https://www.google.com/search?q=${Uri.encodeComponent("${match.homeTeam} vs ${match.awayTeam} live")}';
    openBrowser(url: url);
  }

  void switchToVideoTab() => setCurrentTab(2);
  void switchToMusicTab() => setCurrentTab(3);
  void switchToMatchesTab() => setCurrentTab(4);

  Future<void> playVideo(FileItem video) async {
    await _videoPlayer.openFile(video);
    navigationService.navigateWithTransition(
      const VideoPlayerView(),
      routeName: '/video-player-view',
    );
  }

  Future<void> playTrack(FileItem track, List<FileItem> allTracks) async {
    final index = allTracks.indexOf(track);
    await _audioPlayer.setQueue(allTracks, startIndex: index >= 0 ? index : 0);
    navigationService.navigateToNowPlayingView();
  }

  Future<void> toggleMusic() async {
    await _audioPlayer.toggle();
  }
}
