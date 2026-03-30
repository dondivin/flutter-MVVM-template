import 'package:hive_flutter/hive_flutter.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class LocalDbService {
  static const _transferHistoryBox = 'transfer_history';
  static const _playlistsBox = 'playlists';
  static const _videoPositionsBox = 'video_positions';
  static const _audioStatsBox = 'audio_stats';
  static const _pairedDevicesBox = 'paired_devices';
  static const _fileScanCacheBox = 'file_scan_cache';
  static const _appPreferencesBox = 'app_preferences';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Hive.initFlutter();
      await Future.wait([
        Hive.openBox(_transferHistoryBox),
        Hive.openBox(_playlistsBox),
        Hive.openBox<int>(_videoPositionsBox),
        Hive.openBox(_audioStatsBox),
        Hive.openBox(_pairedDevicesBox),
        Hive.openBox(_fileScanCacheBox),
        Hive.openBox(_appPreferencesBox),
      ]);
      _initialized = true;
      LoggerService.info('LocalDbService initialized', tag: 'LocalDB');
    } catch (e) {
      LoggerService.error('LocalDbService init failed: $e', tag: 'LocalDB');
      rethrow;
    }
  }

  // ── Transfer History ──

  Box get transferHistoryBox => Hive.box(_transferHistoryBox);

  Future<void> addTransferRecord(Map<String, dynamic> record) async {
    await transferHistoryBox.add(record);
  }

  List<Map<String, dynamic>> getTransferHistory() {
    return transferHistoryBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList()
        .reversed
        .toList();
  }

  Future<void> clearTransferHistory() async {
    await transferHistoryBox.clear();
  }

  // ── Video Positions (resume playback) ──

  Box<int> get videoPositionsBox => Hive.box<int>(_videoPositionsBox);

  Future<void> saveVideoPosition(String filePath, int positionMs) async {
    await videoPositionsBox.put(filePath, positionMs);
  }

  int? getVideoPosition(String filePath) {
    return videoPositionsBox.get(filePath);
  }

  Future<void> clearVideoPosition(String filePath) async {
    await videoPositionsBox.delete(filePath);
  }

  // ── Audio Stats ──

  Box get audioStatsBox => Hive.box(_audioStatsBox);

  Future<void> recordAudioPlay(String filePath) async {
    final existing = audioStatsBox.get(filePath);
    final stats = existing != null
        ? Map<String, dynamic>.from(existing as Map)
        : {'playCount': 0, 'lastPlayed': null, 'isFavorite': false};
    stats['playCount'] = (stats['playCount'] as int) + 1;
    stats['lastPlayed'] = DateTime.now().toIso8601String();
    await audioStatsBox.put(filePath, stats);
  }

  Future<void> toggleFavorite(String filePath) async {
    final existing = audioStatsBox.get(filePath);
    final stats = existing != null
        ? Map<String, dynamic>.from(existing as Map)
        : {'playCount': 0, 'lastPlayed': null, 'isFavorite': false};
    stats['isFavorite'] = !(stats['isFavorite'] as bool);
    await audioStatsBox.put(filePath, stats);
  }

  bool isFavorite(String filePath) {
    final existing = audioStatsBox.get(filePath);
    if (existing == null) return false;
    return (existing as Map)['isFavorite'] == true;
  }

  // ── Playlists ──

  Box get playlistsBox => Hive.box(_playlistsBox);

  Future<void> savePlaylist(String id, Map<String, dynamic> playlist) async {
    await playlistsBox.put(id, playlist);
  }

  Map<String, dynamic>? getPlaylist(String id) {
    final data = playlistsBox.get(id);
    return data != null ? Map<String, dynamic>.from(data as Map) : null;
  }

  List<Map<String, dynamic>> getAllPlaylists() {
    return playlistsBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> deletePlaylist(String id) async {
    await playlistsBox.delete(id);
  }

  // ── Paired Devices ──

  Box get pairedDevicesBox => Hive.box(_pairedDevicesBox);

  Future<void> savePairedDevice(String id, Map<String, dynamic> device) async {
    await pairedDevicesBox.put(id, device);
  }

  List<Map<String, dynamic>> getPairedDevices() {
    return pairedDevicesBox.values
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ── File Scan Cache ──

  Box get fileScanCacheBox => Hive.box(_fileScanCacheBox);

  Future<void> cacheFileScan(String category, Map<String, dynamic> data) async {
    await fileScanCacheBox.put(category, {
      ...data,
      'cachedAt': DateTime.now().toIso8601String(),
    });
  }

  Map<String, dynamic>? getCachedFileScan(String category, {Duration maxAge = const Duration(minutes: 5)}) {
    final data = fileScanCacheBox.get(category);
    if (data == null) return null;
    final map = Map<String, dynamic>.from(data as Map);
    final cachedAt = DateTime.tryParse(map['cachedAt'] as String? ?? '');
    if (cachedAt == null || DateTime.now().difference(cachedAt) > maxAge) return null;
    return map;
  }

  // ── App Preferences ──

  Box get preferencesBox => Hive.box(_appPreferencesBox);

  Future<void> setPreference(String key, dynamic value) async {
    await preferencesBox.put(key, value);
  }

  T? getPreference<T>(String key, {T? defaultValue}) {
    return preferencesBox.get(key, defaultValue: defaultValue) as T?;
  }

  // ── Cleanup ──

  Future<void> clearAll() async {
    await Future.wait([
      transferHistoryBox.clear(),
      videoPositionsBox.clear(),
      audioStatsBox.clear(),
      playlistsBox.clear(),
      pairedDevicesBox.clear(),
      fileScanCacheBox.clear(),
    ]);
    LoggerService.info('All local data cleared', tag: 'LocalDB');
  }
}
