// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// StackedNavigatorGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:fileshare/ui/common/model/file_item_model.dart' as _i26;
import 'package:fileshare/ui/common/model/playlist_model.dart' as _i29;
import 'package:fileshare/ui/services/music_library_service.dart' as _i28;
import 'package:fileshare/ui/views/audio/album_detail_view.dart' as _i21;
import 'package:fileshare/ui/views/audio/artist_detail_view.dart' as _i22;
import 'package:fileshare/ui/views/audio/equalizer_view.dart' as _i24;
import 'package:fileshare/ui/views/audio/playlist_detail_view.dart' as _i23;
import 'package:fileshare/ui/views/browser/browser_view.dart' as _i7;
import 'package:fileshare/ui/views/cloud_share/cloud_share_view.dart' as _i20;
import 'package:fileshare/ui/views/files/file_category_view.dart' as _i8;
import 'package:fileshare/ui/views/files/file_detail_view.dart' as _i9;
import 'package:fileshare/ui/views/home/home_view.dart' as _i3;
import 'package:fileshare/ui/views/music_library/music_library_view.dart'
    as _i11;
import 'package:fileshare/ui/views/now_playing/now_playing_view.dart' as _i18;
import 'package:fileshare/ui/views/now_playing/queue_view.dart' as _i19;
import 'package:fileshare/ui/views/profile/profile_view.dart' as _i5;
import 'package:fileshare/ui/views/settings/settings_view.dart' as _i6;
import 'package:fileshare/ui/views/startup/startup_view.dart' as _i2;
import 'package:fileshare/ui/views/transfer/device_discovery_view.dart' as _i12;
import 'package:fileshare/ui/views/transfer/device_discovery_viewmodel.dart'
    as _i27;
import 'package:fileshare/ui/views/transfer/file_select_view.dart' as _i13;
import 'package:fileshare/ui/views/transfer/qr_connect_view.dart' as _i16;
import 'package:fileshare/ui/views/transfer/transfer_history_view.dart' as _i15;
import 'package:fileshare/ui/views/transfer/transfer_progress_view.dart'
    as _i14;
import 'package:fileshare/ui/views/video_library/video_library_view.dart'
    as _i10;
import 'package:fileshare/ui/views/video_player/video_player_view.dart' as _i17;
import 'package:fileshare/ui/views/watch/watch_view.dart' as _i4;
import 'package:flutter/material.dart' as _i25;
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart' as _i1;
import 'package:stacked_services/stacked_services.dart' as _i30;

class Routes {
  static const startupView = '/';

  static const homeView = '/home-view';

  static const watchView = '/watch-view';

  static const profileView = '/profile-view';

  static const settingsView = '/settings-view';

  static const browserView = '/browser-view';

  static const fileCategoryView = '/file-category-view';

  static const fileDetailView = '/file-detail-view';

  static const videoLibraryView = '/video-library-view';

  static const musicLibraryView = '/music-library-view';

  static const deviceDiscoveryView = '/device-discovery-view';

  static const fileSelectView = '/file-select-view';

  static const transferProgressView = '/transfer-progress-view';

  static const transferHistoryView = '/transfer-history-view';

  static const qrConnectView = '/qr-connect-view';

  static const videoPlayerView = '/video-player-view';

  static const nowPlayingView = '/now-playing-view';

  static const queueView = '/queue-view';

  static const cloudShareView = '/cloud-share-view';

  static const albumDetailView = '/album-detail-view';

  static const artistDetailView = '/artist-detail-view';

  static const playlistDetailView = '/playlist-detail-view';

  static const equalizerView = '/equalizer-view';

  static const all = <String>{
    startupView,
    homeView,
    watchView,
    profileView,
    settingsView,
    browserView,
    fileCategoryView,
    fileDetailView,
    videoLibraryView,
    musicLibraryView,
    deviceDiscoveryView,
    fileSelectView,
    transferProgressView,
    transferHistoryView,
    qrConnectView,
    videoPlayerView,
    nowPlayingView,
    queueView,
    cloudShareView,
    albumDetailView,
    artistDetailView,
    playlistDetailView,
    equalizerView,
  };
}

class StackedRouter extends _i1.RouterBase {
  final _routes = <_i1.RouteDef>[
    _i1.RouteDef(
      Routes.startupView,
      page: _i2.StartupView,
    ),
    _i1.RouteDef(
      Routes.homeView,
      page: _i3.HomeView,
    ),
    _i1.RouteDef(
      Routes.watchView,
      page: _i4.WatchView,
    ),
    _i1.RouteDef(
      Routes.profileView,
      page: _i5.ProfileView,
    ),
    _i1.RouteDef(
      Routes.settingsView,
      page: _i6.SettingsView,
    ),
    _i1.RouteDef(
      Routes.browserView,
      page: _i7.BrowserView,
    ),
    _i1.RouteDef(
      Routes.fileCategoryView,
      page: _i8.FileCategoryView,
    ),
    _i1.RouteDef(
      Routes.fileDetailView,
      page: _i9.FileDetailView,
    ),
    _i1.RouteDef(
      Routes.videoLibraryView,
      page: _i10.VideoLibraryView,
    ),
    _i1.RouteDef(
      Routes.musicLibraryView,
      page: _i11.MusicLibraryView,
    ),
    _i1.RouteDef(
      Routes.deviceDiscoveryView,
      page: _i12.DeviceDiscoveryView,
    ),
    _i1.RouteDef(
      Routes.fileSelectView,
      page: _i13.FileSelectView,
    ),
    _i1.RouteDef(
      Routes.transferProgressView,
      page: _i14.TransferProgressView,
    ),
    _i1.RouteDef(
      Routes.transferHistoryView,
      page: _i15.TransferHistoryView,
    ),
    _i1.RouteDef(
      Routes.qrConnectView,
      page: _i16.QrConnectView,
    ),
    _i1.RouteDef(
      Routes.videoPlayerView,
      page: _i17.VideoPlayerView,
    ),
    _i1.RouteDef(
      Routes.nowPlayingView,
      page: _i18.NowPlayingView,
    ),
    _i1.RouteDef(
      Routes.queueView,
      page: _i19.QueueView,
    ),
    _i1.RouteDef(
      Routes.cloudShareView,
      page: _i20.CloudShareView,
    ),
    _i1.RouteDef(
      Routes.albumDetailView,
      page: _i21.AlbumDetailView,
    ),
    _i1.RouteDef(
      Routes.artistDetailView,
      page: _i22.ArtistDetailView,
    ),
    _i1.RouteDef(
      Routes.playlistDetailView,
      page: _i23.PlaylistDetailView,
    ),
    _i1.RouteDef(
      Routes.equalizerView,
      page: _i24.EqualizerView,
    ),
  ];

  final _pagesMap = <Type, _i1.StackedRouteFactory>{
    _i2.StartupView: (data) {
      final args = data.getArgs<StartupViewArguments>(
        orElse: () => const StartupViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i2.StartupView(key: args.key),
        settings: data,
      );
    },
    _i3.HomeView: (data) {
      final args = data.getArgs<HomeViewArguments>(
        orElse: () => const HomeViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i3.HomeView(key: args.key),
        settings: data,
      );
    },
    _i4.WatchView: (data) {
      final args = data.getArgs<WatchViewArguments>(
        orElse: () => const WatchViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i4.WatchView(key: args.key),
        settings: data,
      );
    },
    _i5.ProfileView: (data) {
      final args = data.getArgs<ProfileViewArguments>(
        orElse: () => const ProfileViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i5.ProfileView(key: args.key),
        settings: data,
      );
    },
    _i6.SettingsView: (data) {
      final args = data.getArgs<SettingsViewArguments>(
        orElse: () => const SettingsViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i6.SettingsView(key: args.key),
        settings: data,
      );
    },
    _i7.BrowserView: (data) {
      final args = data.getArgs<BrowserViewArguments>(
        orElse: () => const BrowserViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i7.BrowserView(key: args.key, initialUrl: args.initialUrl),
        settings: data,
      );
    },
    _i8.FileCategoryView: (data) {
      final args = data.getArgs<FileCategoryViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i8.FileCategoryView(key: args.key, category: args.category),
        settings: data,
      );
    },
    _i9.FileDetailView: (data) {
      final args = data.getArgs<FileDetailViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i9.FileDetailView(key: args.key, file: args.file),
        settings: data,
      );
    },
    _i10.VideoLibraryView: (data) {
      final args = data.getArgs<VideoLibraryViewArguments>(
        orElse: () => const VideoLibraryViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i10.VideoLibraryView(key: args.key),
        settings: data,
      );
    },
    _i11.MusicLibraryView: (data) {
      final args = data.getArgs<MusicLibraryViewArguments>(
        orElse: () => const MusicLibraryViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i11.MusicLibraryView(key: args.key),
        settings: data,
      );
    },
    _i12.DeviceDiscoveryView: (data) {
      final args = data.getArgs<DeviceDiscoveryViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i12.DeviceDiscoveryView(key: args.key, mode: args.mode),
        settings: data,
      );
    },
    _i13.FileSelectView: (data) {
      final args = data.getArgs<FileSelectViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i13.FileSelectView(key: args.key, endpointId: args.endpointId),
        settings: data,
      );
    },
    _i14.TransferProgressView: (data) {
      final args = data.getArgs<TransferProgressViewArguments>(
        orElse: () => const TransferProgressViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i14.TransferProgressView(key: args.key),
        settings: data,
      );
    },
    _i15.TransferHistoryView: (data) {
      final args = data.getArgs<TransferHistoryViewArguments>(
        orElse: () => const TransferHistoryViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i15.TransferHistoryView(key: args.key),
        settings: data,
      );
    },
    _i16.QrConnectView: (data) {
      final args = data.getArgs<QrConnectViewArguments>(
        orElse: () => const QrConnectViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i16.QrConnectView(key: args.key),
        settings: data,
      );
    },
    _i17.VideoPlayerView: (data) {
      final args = data.getArgs<VideoPlayerViewArguments>(
        orElse: () => const VideoPlayerViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i17.VideoPlayerView(key: args.key),
        settings: data,
      );
    },
    _i18.NowPlayingView: (data) {
      final args = data.getArgs<NowPlayingViewArguments>(
        orElse: () => const NowPlayingViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i18.NowPlayingView(key: args.key),
        settings: data,
      );
    },
    _i19.QueueView: (data) {
      final args = data.getArgs<QueueViewArguments>(
        orElse: () => const QueueViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i19.QueueView(key: args.key),
        settings: data,
      );
    },
    _i20.CloudShareView: (data) {
      final args = data.getArgs<CloudShareViewArguments>(
        orElse: () => const CloudShareViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i20.CloudShareView(key: args.key),
        settings: data,
      );
    },
    _i21.AlbumDetailView: (data) {
      final args = data.getArgs<AlbumDetailViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i21.AlbumDetailView(key: args.key, album: args.album),
        settings: data,
      );
    },
    _i22.ArtistDetailView: (data) {
      final args = data.getArgs<ArtistDetailViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i22.ArtistDetailView(key: args.key, artist: args.artist),
        settings: data,
      );
    },
    _i23.PlaylistDetailView: (data) {
      final args = data.getArgs<PlaylistDetailViewArguments>(nullOk: false);
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) =>
            _i23.PlaylistDetailView(key: args.key, playlist: args.playlist),
        settings: data,
      );
    },
    _i24.EqualizerView: (data) {
      final args = data.getArgs<EqualizerViewArguments>(
        orElse: () => const EqualizerViewArguments(),
      );
      return _i25.MaterialPageRoute<dynamic>(
        builder: (context) => _i24.EqualizerView(key: args.key),
        settings: data,
      );
    },
  };

  @override
  List<_i1.RouteDef> get routes => _routes;

  @override
  Map<Type, _i1.StackedRouteFactory> get pagesMap => _pagesMap;
}

class StartupViewArguments {
  const StartupViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant StartupViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class HomeViewArguments {
  const HomeViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant HomeViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class WatchViewArguments {
  const WatchViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant WatchViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class ProfileViewArguments {
  const ProfileViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant ProfileViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class SettingsViewArguments {
  const SettingsViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant SettingsViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class BrowserViewArguments {
  const BrowserViewArguments({
    this.key,
    this.initialUrl,
  });

  final _i25.Key? key;

  final String? initialUrl;

  @override
  String toString() {
    return '{"key": "$key", "initialUrl": "$initialUrl"}';
  }

  @override
  bool operator ==(covariant BrowserViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.initialUrl == initialUrl;
  }

  @override
  int get hashCode {
    return key.hashCode ^ initialUrl.hashCode;
  }
}

class FileCategoryViewArguments {
  const FileCategoryViewArguments({
    this.key,
    required this.category,
  });

  final _i25.Key? key;

  final _i26.FileCategory category;

  @override
  String toString() {
    return '{"key": "$key", "category": "$category"}';
  }

  @override
  bool operator ==(covariant FileCategoryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.category == category;
  }

  @override
  int get hashCode {
    return key.hashCode ^ category.hashCode;
  }
}

class FileDetailViewArguments {
  const FileDetailViewArguments({
    this.key,
    required this.file,
  });

  final _i25.Key? key;

  final _i26.FileItem file;

  @override
  String toString() {
    return '{"key": "$key", "file": "$file"}';
  }

  @override
  bool operator ==(covariant FileDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.file == file;
  }

  @override
  int get hashCode {
    return key.hashCode ^ file.hashCode;
  }
}

class VideoLibraryViewArguments {
  const VideoLibraryViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant VideoLibraryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class MusicLibraryViewArguments {
  const MusicLibraryViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant MusicLibraryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class DeviceDiscoveryViewArguments {
  const DeviceDiscoveryViewArguments({
    this.key,
    required this.mode,
  });

  final _i25.Key? key;

  final _i27.DiscoveryMode mode;

  @override
  String toString() {
    return '{"key": "$key", "mode": "$mode"}';
  }

  @override
  bool operator ==(covariant DeviceDiscoveryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.mode == mode;
  }

  @override
  int get hashCode {
    return key.hashCode ^ mode.hashCode;
  }
}

class FileSelectViewArguments {
  const FileSelectViewArguments({
    this.key,
    required this.endpointId,
  });

  final _i25.Key? key;

  final String endpointId;

  @override
  String toString() {
    return '{"key": "$key", "endpointId": "$endpointId"}';
  }

  @override
  bool operator ==(covariant FileSelectViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.endpointId == endpointId;
  }

  @override
  int get hashCode {
    return key.hashCode ^ endpointId.hashCode;
  }
}

class TransferProgressViewArguments {
  const TransferProgressViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant TransferProgressViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class TransferHistoryViewArguments {
  const TransferHistoryViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant TransferHistoryViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class QrConnectViewArguments {
  const QrConnectViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant QrConnectViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class VideoPlayerViewArguments {
  const VideoPlayerViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant VideoPlayerViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class NowPlayingViewArguments {
  const NowPlayingViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant NowPlayingViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class QueueViewArguments {
  const QueueViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant QueueViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class CloudShareViewArguments {
  const CloudShareViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant CloudShareViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

class AlbumDetailViewArguments {
  const AlbumDetailViewArguments({
    this.key,
    required this.album,
  });

  final _i25.Key? key;

  final _i28.AlbumInfo album;

  @override
  String toString() {
    return '{"key": "$key", "album": "$album"}';
  }

  @override
  bool operator ==(covariant AlbumDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.album == album;
  }

  @override
  int get hashCode {
    return key.hashCode ^ album.hashCode;
  }
}

class ArtistDetailViewArguments {
  const ArtistDetailViewArguments({
    this.key,
    required this.artist,
  });

  final _i25.Key? key;

  final _i28.ArtistInfo artist;

  @override
  String toString() {
    return '{"key": "$key", "artist": "$artist"}';
  }

  @override
  bool operator ==(covariant ArtistDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.artist == artist;
  }

  @override
  int get hashCode {
    return key.hashCode ^ artist.hashCode;
  }
}

class PlaylistDetailViewArguments {
  const PlaylistDetailViewArguments({
    this.key,
    required this.playlist,
  });

  final _i25.Key? key;

  final _i29.Playlist playlist;

  @override
  String toString() {
    return '{"key": "$key", "playlist": "$playlist"}';
  }

  @override
  bool operator ==(covariant PlaylistDetailViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key && other.playlist == playlist;
  }

  @override
  int get hashCode {
    return key.hashCode ^ playlist.hashCode;
  }
}

class EqualizerViewArguments {
  const EqualizerViewArguments({this.key});

  final _i25.Key? key;

  @override
  String toString() {
    return '{"key": "$key"}';
  }

  @override
  bool operator ==(covariant EqualizerViewArguments other) {
    if (identical(this, other)) return true;
    return other.key == key;
  }

  @override
  int get hashCode {
    return key.hashCode;
  }
}

extension NavigatorStateExtension on _i30.NavigationService {
  Future<dynamic> navigateToStartupView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.startupView,
        arguments: StartupViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToHomeView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.homeView,
        arguments: HomeViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToWatchView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.watchView,
        arguments: WatchViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToProfileView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.profileView,
        arguments: ProfileViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToSettingsView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.settingsView,
        arguments: SettingsViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToBrowserView({
    _i25.Key? key,
    String? initialUrl,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.browserView,
        arguments: BrowserViewArguments(key: key, initialUrl: initialUrl),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToFileCategoryView({
    _i25.Key? key,
    required _i26.FileCategory category,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.fileCategoryView,
        arguments: FileCategoryViewArguments(key: key, category: category),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToFileDetailView({
    _i25.Key? key,
    required _i26.FileItem file,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.fileDetailView,
        arguments: FileDetailViewArguments(key: key, file: file),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToVideoLibraryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.videoLibraryView,
        arguments: VideoLibraryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToMusicLibraryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.musicLibraryView,
        arguments: MusicLibraryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToDeviceDiscoveryView({
    _i25.Key? key,
    required _i27.DiscoveryMode mode,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.deviceDiscoveryView,
        arguments: DeviceDiscoveryViewArguments(key: key, mode: mode),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToFileSelectView({
    _i25.Key? key,
    required String endpointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.fileSelectView,
        arguments: FileSelectViewArguments(key: key, endpointId: endpointId),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToTransferProgressView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.transferProgressView,
        arguments: TransferProgressViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToTransferHistoryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.transferHistoryView,
        arguments: TransferHistoryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToQrConnectView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.qrConnectView,
        arguments: QrConnectViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToVideoPlayerView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.videoPlayerView,
        arguments: VideoPlayerViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToNowPlayingView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.nowPlayingView,
        arguments: NowPlayingViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToQueueView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.queueView,
        arguments: QueueViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToCloudShareView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.cloudShareView,
        arguments: CloudShareViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToAlbumDetailView({
    _i25.Key? key,
    required _i28.AlbumInfo album,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.albumDetailView,
        arguments: AlbumDetailViewArguments(key: key, album: album),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToArtistDetailView({
    _i25.Key? key,
    required _i28.ArtistInfo artist,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.artistDetailView,
        arguments: ArtistDetailViewArguments(key: key, artist: artist),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToPlaylistDetailView({
    _i25.Key? key,
    required _i29.Playlist playlist,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.playlistDetailView,
        arguments: PlaylistDetailViewArguments(key: key, playlist: playlist),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> navigateToEqualizerView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return navigateTo<dynamic>(Routes.equalizerView,
        arguments: EqualizerViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithStartupView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.startupView,
        arguments: StartupViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithHomeView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.homeView,
        arguments: HomeViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithWatchView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.watchView,
        arguments: WatchViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithProfileView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.profileView,
        arguments: ProfileViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithSettingsView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.settingsView,
        arguments: SettingsViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithBrowserView({
    _i25.Key? key,
    String? initialUrl,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.browserView,
        arguments: BrowserViewArguments(key: key, initialUrl: initialUrl),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithFileCategoryView({
    _i25.Key? key,
    required _i26.FileCategory category,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.fileCategoryView,
        arguments: FileCategoryViewArguments(key: key, category: category),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithFileDetailView({
    _i25.Key? key,
    required _i26.FileItem file,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.fileDetailView,
        arguments: FileDetailViewArguments(key: key, file: file),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithVideoLibraryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.videoLibraryView,
        arguments: VideoLibraryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithMusicLibraryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.musicLibraryView,
        arguments: MusicLibraryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithDeviceDiscoveryView({
    _i25.Key? key,
    required _i27.DiscoveryMode mode,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.deviceDiscoveryView,
        arguments: DeviceDiscoveryViewArguments(key: key, mode: mode),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithFileSelectView({
    _i25.Key? key,
    required String endpointId,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.fileSelectView,
        arguments: FileSelectViewArguments(key: key, endpointId: endpointId),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithTransferProgressView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.transferProgressView,
        arguments: TransferProgressViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithTransferHistoryView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.transferHistoryView,
        arguments: TransferHistoryViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithQrConnectView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.qrConnectView,
        arguments: QrConnectViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithVideoPlayerView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.videoPlayerView,
        arguments: VideoPlayerViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithNowPlayingView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.nowPlayingView,
        arguments: NowPlayingViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithQueueView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.queueView,
        arguments: QueueViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithCloudShareView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.cloudShareView,
        arguments: CloudShareViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithAlbumDetailView({
    _i25.Key? key,
    required _i28.AlbumInfo album,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.albumDetailView,
        arguments: AlbumDetailViewArguments(key: key, album: album),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithArtistDetailView({
    _i25.Key? key,
    required _i28.ArtistInfo artist,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.artistDetailView,
        arguments: ArtistDetailViewArguments(key: key, artist: artist),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithPlaylistDetailView({
    _i25.Key? key,
    required _i29.Playlist playlist,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.playlistDetailView,
        arguments: PlaylistDetailViewArguments(key: key, playlist: playlist),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }

  Future<dynamic> replaceWithEqualizerView({
    _i25.Key? key,
    int? routerId,
    bool preventDuplicates = true,
    Map<String, String>? parameters,
    Widget Function(BuildContext, Animation<double>, Animation<double>, Widget)?
        transition,
  }) async {
    return replaceWith<dynamic>(Routes.equalizerView,
        arguments: EqualizerViewArguments(key: key),
        id: routerId,
        preventDuplicates: preventDuplicates,
        parameters: parameters,
        transition: transition);
  }
}
