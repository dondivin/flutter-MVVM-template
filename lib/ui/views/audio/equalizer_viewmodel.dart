import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/services/local_db_service.dart';

class EqPreset {
  final String name;
  final List<double> bands;

  const EqPreset(this.name, this.bands);
}

class EqualizerViewModel extends BaseViewModel {
  static const _eqEnabledKey = 'eq_enabled';
  static const _eqPresetKey = 'eq_preset';
  static const _eqBandsKey = 'eq_bands';

  static const bandLabels = ['60Hz', '250Hz', '1kHz', '4kHz', '16kHz'];

  static const presets = [
    EqPreset('Flat', [0, 0, 0, 0, 0]),
    EqPreset('Bass Boost', [6, 4, 0, 0, 1]),
    EqPreset('Rock', [4, 2, -1, 3, 4]),
    EqPreset('Pop', [-1, 2, 4, 2, -1]),
    EqPreset('Jazz', [3, 1, -2, 1, 3]),
    EqPreset('Classical', [4, 2, 0, 2, 4]),
    EqPreset('Electronic', [5, 3, 0, 2, 5]),
  ];

  final LocalDbService _db = locator<LocalDbService>();

  bool _enabled = false;
  bool get enabled => _enabled;

  String _activePreset = 'Flat';
  String get activePreset => _activePreset;

  List<double> _bands = [0, 0, 0, 0, 0];
  List<double> get bands => List.unmodifiable(_bands);

  void init() {
    _enabled = _db.getPreference<bool>(_eqEnabledKey, defaultValue: false) ?? false;
    _activePreset = _db.getPreference<String>(_eqPresetKey, defaultValue: 'Flat') ?? 'Flat';

    final savedBands = _db.getPreference<List>(_eqBandsKey);
    if (savedBands != null && savedBands.length == 5) {
      _bands = savedBands.map((e) => (e as num).toDouble()).toList();
    }
    rebuildUi();
  }

  void toggleEnabled() {
    _enabled = !_enabled;
    _db.setPreference(_eqEnabledKey, _enabled);
    rebuildUi();
  }

  void selectPreset(EqPreset preset) {
    _activePreset = preset.name;
    _bands = List.from(preset.bands);
    _persist();
    rebuildUi();
  }

  void setBand(int index, double value) {
    if (index < 0 || index >= _bands.length) return;
    _bands[index] = value.clamp(-10.0, 10.0);
    _activePreset = 'Custom';
    _persist();
    rebuildUi();
  }

  void resetToFlat() {
    selectPreset(presets.first);
  }

  void _persist() {
    _db.setPreference(_eqPresetKey, _activePreset);
    _db.setPreference(_eqBandsKey, _bands);
  }
}
