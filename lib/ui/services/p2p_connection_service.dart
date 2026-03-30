import 'dart:io';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';

class P2PConnectionService with ListenableServiceMixin {
  static const _tag = 'P2P';
  static const _serviceId = 'com.fileshare.p2p';
  static const _strategy = Strategy.P2P_STAR;

  final _permissionService = locator<PermissionService>();
  final _localDb = locator<LocalDbService>();
  final _nearby = Nearby();

  final ReactiveValue<bool> _isAdvertising = ReactiveValue<bool>(false);
  bool get isAdvertising => _isAdvertising.value;

  final ReactiveValue<bool> _isDiscovering = ReactiveValue<bool>(false);
  bool get isDiscovering => _isDiscovering.value;

  final ReactiveValue<List<PeerDevice>> _discoveredPeers =
      ReactiveValue<List<PeerDevice>>([]);
  List<PeerDevice> get discoveredPeers => List.unmodifiable(_discoveredPeers.value);

  final ReactiveValue<List<PeerDevice>> _connectedPeers =
      ReactiveValue<List<PeerDevice>>([]);
  List<PeerDevice> get connectedPeers => List.unmodifiable(_connectedPeers.value);

  final ReactiveValue<PeerDevice?> _pendingConnectionRequest =
      ReactiveValue<PeerDevice?>(null);
  PeerDevice? get pendingConnectionRequest => _pendingConnectionRequest.value;

  String get userName {
    final stored = _localDb.getPreference<String>('device_name');
    if (stored != null && stored.isNotEmpty) return stored;
    try {
      return Platform.localHostname;
    } catch (_) {
      return 'FileShare Device';
    }
  }

  P2PConnectionService() {
    listenToReactiveValues([
      _isAdvertising,
      _isDiscovering,
      _discoveredPeers,
      _connectedPeers,
      _pendingConnectionRequest,
    ]);
  }

  // ── Advertising ──

  Future<bool> startAdvertising() async {
    if (_isAdvertising.value) return true;

    final hasPermissions = await _permissionService.requestP2PPermissions();
    if (!hasPermissions) {
      LoggerService.warning('P2P permissions denied', tag: _tag);
      return false;
    }

    try {
      final success = await _nearby.startAdvertising(
        userName,
        _strategy,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
        serviceId: _serviceId,
      );
      _isAdvertising.value = success;
      notifyListeners();
      LoggerService.info('Advertising started: $success', tag: _tag);
      return success;
    } catch (e) {
      LoggerService.error('Failed to start advertising: $e', tag: _tag);
      return false;
    }
  }

  Future<void> stopAdvertising() async {
    try {
      await _nearby.stopAdvertising();
    } catch (_) {}
    _isAdvertising.value = false;
    notifyListeners();
  }

  // ── Discovery ──

  Future<bool> startDiscovery() async {
    if (_isDiscovering.value) return true;

    final hasPermissions = await _permissionService.requestP2PPermissions();
    if (!hasPermissions) {
      LoggerService.warning('P2P permissions denied', tag: _tag);
      return false;
    }

    try {
      final success = await _nearby.startDiscovery(
        userName,
        _strategy,
        onEndpointFound: _onEndpointFound,
        onEndpointLost: _onEndpointLost,
        serviceId: _serviceId,
      );
      _isDiscovering.value = success;
      notifyListeners();
      LoggerService.info('Discovery started: $success', tag: _tag);
      return success;
    } catch (e) {
      LoggerService.error('Failed to start discovery: $e', tag: _tag);
      return false;
    }
  }

  Future<void> stopDiscovery() async {
    try {
      await _nearby.stopDiscovery();
    } catch (_) {}
    _isDiscovering.value = false;
    _discoveredPeers.value = [];
    notifyListeners();
  }

  // ── Connection Management ──

  Future<bool> requestConnection(String endpointId) async {
    try {
      _updatePeerState(endpointId, PeerConnectionState.requesting);
      final success = await _nearby.requestConnection(
        userName,
        endpointId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
      if (!success) {
        _updatePeerState(endpointId, PeerConnectionState.discovered);
      }
      return success;
    } catch (e) {
      LoggerService.error('Connection request failed: $e', tag: _tag);
      _updatePeerState(endpointId, PeerConnectionState.discovered);
      return false;
    }
  }

  void acceptConnection(String endpointId) {
    _nearby.acceptConnection(
      endpointId,
      onPayLoadRecieved: _onPayloadReceived,
      onPayloadTransferUpdate: _onPayloadTransferUpdate,
    );
    _pendingConnectionRequest.value = null;
    notifyListeners();
    LoggerService.info('Accepted connection from $endpointId', tag: _tag);
  }

  void rejectConnection(String endpointId) {
    _nearby.rejectConnection(endpointId);
    _pendingConnectionRequest.value = null;
    notifyListeners();
    LoggerService.info('Rejected connection from $endpointId', tag: _tag);
  }

  Future<void> disconnectFromEndpoint(String endpointId) async {
    _nearby.disconnectFromEndpoint(endpointId);
    _removePeer(endpointId);
    LoggerService.info('Disconnected from $endpointId', tag: _tag);
  }

  Future<void> stopAll() async {
    await _nearby.stopAllEndpoints();
    await stopAdvertising();
    await stopDiscovery();
    _connectedPeers.value = [];
    _discoveredPeers.value = [];
    _pendingConnectionRequest.value = null;
    notifyListeners();
    LoggerService.info('All P2P connections stopped', tag: _tag);
  }

  // ── Payload forwarding (used by TransferService) ──

  void Function(String endpointId, Payload payload)? onPayloadReceived;
  void Function(String endpointId, PayloadTransferUpdate update)?
      onPayloadTransferUpdate;

  Future<int> sendFilePayload(String endpointId, String filePath) {
    return _nearby.sendFilePayload(endpointId, filePath);
  }

  Future<void> sendBytesPayload(String endpointId, List<int> bytes) {
    return _nearby.sendBytesPayload(endpointId, Uint8List.fromList(bytes));
  }

  Future<void> cancelPayload(int payloadId) {
    return _nearby.cancelPayload(payloadId);
  }

  // ── Nearby Connections Callbacks ──

  void _onConnectionInitiated(String endpointId, ConnectionInfo info) {
    LoggerService.info(
      'Connection initiated: $endpointId (${info.endpointName}), '
      'incoming: ${info.isIncomingConnection}',
      tag: _tag,
    );

    final peer = PeerDevice(
      endpointId: endpointId,
      name: info.endpointName,
      state: PeerConnectionState.requesting,
      discoveredAt: DateTime.now(),
    );

    if (info.isIncomingConnection) {
      _pendingConnectionRequest.value = peer;
      notifyListeners();
    } else {
      _nearby.acceptConnection(
        endpointId,
        onPayLoadRecieved: _onPayloadReceived,
        onPayloadTransferUpdate: _onPayloadTransferUpdate,
      );
    }
  }

  void _onConnectionResult(String endpointId, Status status) {
    LoggerService.info(
      'Connection result: $endpointId -> ${status.name}',
      tag: _tag,
    );

    if (status == Status.CONNECTED) {
      final existing = _findPeer(endpointId);
      final connected = (existing ?? PeerDevice(
        endpointId: endpointId,
        name: endpointId,
        discoveredAt: DateTime.now(),
      )).copyWith(state: PeerConnectionState.connected);

      _connectedPeers.value = [..._connectedPeers.value, connected];
      _discoveredPeers.value =
          _discoveredPeers.value.where((p) => p.endpointId != endpointId).toList();

      _savePairedDevice(connected);
    } else {
      _updatePeerState(endpointId, PeerConnectionState.disconnected);
    }
    notifyListeners();
  }

  void _onDisconnected(String endpointId) {
    LoggerService.info('Disconnected: $endpointId', tag: _tag);
    _removePeer(endpointId);
  }

  void _onEndpointFound(String endpointId, String name, String serviceId) {
    LoggerService.info('Endpoint found: $endpointId ($name)', tag: _tag);

    final alreadyExists = _discoveredPeers.value.any((p) => p.endpointId == endpointId) ||
        _connectedPeers.value.any((p) => p.endpointId == endpointId);

    if (!alreadyExists) {
      _discoveredPeers.value = [
        ..._discoveredPeers.value,
        PeerDevice(
          endpointId: endpointId,
          name: name,
          state: PeerConnectionState.discovered,
          discoveredAt: DateTime.now(),
        ),
      ];
      notifyListeners();
    }
  }

  void _onEndpointLost(String? endpointId) {
    if (endpointId == null) return;
    LoggerService.info('Endpoint lost: $endpointId', tag: _tag);
    _discoveredPeers.value =
        _discoveredPeers.value.where((p) => p.endpointId != endpointId).toList();
    notifyListeners();
  }

  void _onPayloadReceived(String endpointId, Payload payload) {
    onPayloadReceived?.call(endpointId, payload);
  }

  void _onPayloadTransferUpdate(
      String endpointId, PayloadTransferUpdate update) {
    onPayloadTransferUpdate?.call(endpointId, update);
  }

  // ── Helpers ──

  PeerDevice? _findPeer(String endpointId) {
    final discovered = _discoveredPeers.value.where((p) => p.endpointId == endpointId);
    if (discovered.isNotEmpty) return discovered.first;
    final connected = _connectedPeers.value.where((p) => p.endpointId == endpointId);
    if (connected.isNotEmpty) return connected.first;
    return null;
  }

  void _updatePeerState(String endpointId, PeerConnectionState state) {
    _discoveredPeers.value = _discoveredPeers.value.map((p) {
      return p.endpointId == endpointId ? p.copyWith(state: state) : p;
    }).toList();
    _connectedPeers.value = _connectedPeers.value.map((p) {
      return p.endpointId == endpointId ? p.copyWith(state: state) : p;
    }).toList();
    notifyListeners();
  }

  void _removePeer(String endpointId) {
    _connectedPeers.value =
        _connectedPeers.value.where((p) => p.endpointId != endpointId).toList();
    _discoveredPeers.value =
        _discoveredPeers.value.where((p) => p.endpointId != endpointId).toList();
    notifyListeners();
  }

  Future<void> _savePairedDevice(PeerDevice peer) async {
    try {
      await _localDb.savePairedDevice(peer.endpointId, {
        'endpointId': peer.endpointId,
        'name': peer.name,
        'deviceModel': peer.deviceModel,
        'lastConnected': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      LoggerService.warning('Failed to save paired device: $e', tag: _tag);
    }
  }

  List<Map<String, dynamic>> getPairedDevices() {
    return _localDb.getPairedDevices();
  }
}
