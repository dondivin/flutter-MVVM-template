import 'dart:convert';
import 'dart:math';

import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/p2p_connection_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';

enum DiscoveryMode { send, receive }

class DeviceDiscoveryViewModel extends AppBaseViewModel {
  final _p2p = locator<P2PConnectionService>();
  final _permissionService = locator<PermissionService>();
  final _localDb = locator<LocalDbService>();

  late DiscoveryMode _mode;
  DiscoveryMode get mode => _mode;

  bool _hasPermission = false;
  bool get hasPermission => _hasPermission;

  bool _permissionChecked = false;
  bool get permissionChecked => _permissionChecked;

  List<PeerDevice> get discoveredPeers => _p2p.discoveredPeers;
  List<PeerDevice> get connectedPeers => _p2p.connectedPeers;
  List<PeerDevice> get allPeers => [...connectedPeers, ...discoveredPeers];
  bool get isScanning => _p2p.isDiscovering || _p2p.isAdvertising;
  PeerDevice? get pendingRequest => _p2p.pendingConnectionRequest;

  String get deviceName => _p2p.userName;

  String get _endpointId {
    var id = _localDb.getPreference<String>('qr_endpoint_id');
    if (id == null || id.isEmpty) {
      final rng = Random.secure();
      id = List.generate(
              16, (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'))
          .join();
      _localDb.setPreference('qr_endpoint_id', id);
    }
    return id;
  }

  String get qrPayload => jsonEncode({
        'app': 'fileshare',
        'name': _p2p.userName,
        'endpointId': _endpointId,
      });

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [connectivityService, _p2p];

  void init(DiscoveryMode mode) {
    _mode = mode;
    _checkPermissionsAndStart();
  }

  Future<void> _checkPermissionsAndStart() async {
    _hasPermission = await _permissionService.requestP2PPermissions();
    _permissionChecked = true;
    notifyListeners();

    if (_hasPermission) {
      await startScanning();
    }
  }

  Future<void> retryPermissions() async {
    _hasPermission = await _permissionService.requestP2PPermissions();
    notifyListeners();
    if (_hasPermission) {
      await startScanning();
    }
  }

  Future<void> startScanning() async {
    if (_mode == DiscoveryMode.send) {
      // Sender advertises so receivers can find it
      await _p2p.startAdvertising();
    } else {
      // Receiver discovers nearby senders
      await _p2p.startDiscovery();
    }
  }

  Future<void> stopScanning() async {
    if (_mode == DiscoveryMode.send) {
      await _p2p.stopAdvertising();
    } else {
      await _p2p.stopDiscovery();
    }
  }

  Future<void> connectToPeer(String endpointId) async {
    await _p2p.requestConnection(endpointId);
  }

  void acceptConnection() {
    final peer = pendingRequest;
    if (peer != null) {
      _p2p.acceptConnection(peer.endpointId);
    }
  }

  void rejectConnection() {
    final peer = pendingRequest;
    if (peer != null) {
      _p2p.rejectConnection(peer.endpointId);
    }
  }

  @override
  void dispose() {
    stopScanning();
    super.dispose();
  }
}
