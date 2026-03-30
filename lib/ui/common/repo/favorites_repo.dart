import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/services/local_db_service.dart';

class FavoritesRepo {
  final LocalDbService _db = locator<LocalDbService>();

  Future<void> toggleFavorite(String filePath) async {
    await _db.toggleFavorite(filePath);
  }

  bool isFavorite(String filePath) {
    return _db.isFavorite(filePath);
  }

  List<String> getAllFavoritePaths() {
    final box = _db.audioStatsBox;
    final paths = <String>[];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw == null) continue;
      final stats = Map<String, dynamic>.from(raw as Map);
      if (stats['isFavorite'] == true) {
        paths.add(key as String);
      }
    }
    return paths;
  }

  Future<void> clearAll() async {
    final box = _db.audioStatsBox;
    for (final key in box.keys.toList()) {
      final raw = box.get(key);
      if (raw == null) continue;
      final stats = Map<String, dynamic>.from(raw as Map);
      stats['isFavorite'] = false;
      await box.put(key, stats);
    }
  }
}
