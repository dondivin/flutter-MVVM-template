import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/services/logger_service.dart';

class ConnectivityService with ListenableServiceMixin {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _fallbackTimer;

  final ReactiveValue<bool> _isOnline = ReactiveValue<bool>(true);
  bool get isOnline => _isOnline.value;

  ConnectivityService() {
    listenToReactiveValues([_isOnline]);
  }

  Future<void> initialize() async {
    // Initial check
    await _checkFromConnectivityResult(await _connectivity.checkConnectivity());

    // Real-time OS-level listener — fires instantly on WiFi/mobile toggle
    _subscription = _connectivity.onConnectivityChanged.listen(
      _checkFromConnectivityResult,
      onError: (_) => _setOffline(),
    );

    // Lightweight fallback poll every 60s in case stream misses an edge case
    _fallbackTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => checkConnectivity(),
    );
  }

  Future<void> _checkFromConnectivityResult(
      List<ConnectivityResult> results) async {
    if (results.contains(ConnectivityResult.none) || results.isEmpty) {
      _setOffline();
      return;
    }
    // Has a network interface — verify actual internet with a fast DNS lookup
    await _verifyInternet();
  }

  /// Quick DNS lookup to confirm real internet access (not just WiFi with no internet).
  Future<bool> _verifyInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      final connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      _updateStatus(connected);
      return connected;
    } on SocketException catch (_) {
      _setOffline();
      return false;
    } on TimeoutException catch (_) {
      _setOffline();
      return false;
    } catch (e) {
      LoggerService.error('Internet verify failed', error: e);
      _setOffline();
      return false;
    }
  }

  /// Public method for manual re-check (called by HttpService on network errors).
  Future<bool> checkConnectivity() => _verifyInternet();

  void _setOffline() => _updateStatus(false);

  void _updateStatus(bool connected) {
    if (_isOnline.value != connected) {
      _isOnline.value = connected;
      LoggerService.info(
        connected ? 'Device is online' : 'Device is offline',
        tag: 'Connectivity',
      );
    }
  }

  /// Force-notify listeners even if value hasn't changed (re-shows banner).
  void forceOfflineNotify() {
    notifyListeners();
  }

  void dispose() {
    _subscription?.cancel();
    _fallbackTimer?.cancel();
  }
}
