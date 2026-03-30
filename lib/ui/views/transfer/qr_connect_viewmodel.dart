import 'dart:convert';
import 'dart:math';

import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/p2p_connection_service.dart';

class QrConnectViewModel extends AppBaseViewModel {
  final _p2p = locator<P2PConnectionService>();
  final _localDb = locator<LocalDbService>();

  bool _isConnecting = false;
  bool get isConnecting => _isConnecting;

  String? _connectionError;
  String? get connectionError => _connectionError;

  bool _scanSuccess = false;
  bool get scanSuccess => _scanSuccess;

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [connectivityService, _p2p];

  String get _endpointId {
    var id = _localDb.getPreference<String>('qr_endpoint_id');
    if (id == null || id.isEmpty) {
      final rng = Random.secure();
      id = List.generate(16, (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
      _localDb.setPreference('qr_endpoint_id', id);
    }
    return id;
  }

  String get qrPayload => jsonEncode({
        'app': 'fileshare',
        'name': _p2p.userName,
        'endpointId': _endpointId,
      });

  String get deviceName => _p2p.userName;

  Future<void> onQRScanned(String data) async {
    if (_isConnecting || _scanSuccess) return;

    try {
      final map = jsonDecode(data) as Map<String, dynamic>;
      if (map['app'] != 'fileshare') {
        _connectionError = 'Not a FileShare QR code';
        notifyListeners();
        return;
      }

      final endpointId = map['endpointId'] as String?;
      if (endpointId == null || endpointId.isEmpty) {
        _connectionError = 'Invalid QR code data';
        notifyListeners();
        return;
      }

      _isConnecting = true;
      _connectionError = null;
      notifyListeners();

      final success = await _p2p.requestConnection(endpointId);
      if (success) {
        _scanSuccess = true;
      } else {
        _connectionError = 'Could not connect to device';
      }
    } catch (_) {
      _connectionError = 'Invalid QR code';
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  void resetScanState() {
    _isConnecting = false;
    _connectionError = null;
    _scanSuccess = false;
    notifyListeners();
  }
}
