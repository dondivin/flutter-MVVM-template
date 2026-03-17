import 'dart:async';
import 'dart:io';

import 'package:stacked/stacked.dart';
import 'package:template_project/ui/services/logger_service.dart';

class ConnectivityService with ListenableServiceMixin {
  Timer? _checkTimer;
  final ReactiveValue<bool> _isOnline = ReactiveValue<bool>(true);
  bool get isOnline => _isOnline.value;

  ConnectivityService() {
    listenToReactiveValues([_isOnline]);
  }

  Future<void> initialize() async {
    await checkConnectivity();
    _checkTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => checkConnectivity(),
    );
  }

  Future<bool> checkConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      final connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      _updateStatus(connected);
      return connected;
    } on SocketException catch (_) {
      _updateStatus(false);
      return false;
    } on TimeoutException catch (_) {
      _updateStatus(false);
      return false;
    } catch (e) {
      LoggerService.error('Connectivity check failed', error: e);
      _updateStatus(false);
      return false;
    }
  }

  void _updateStatus(bool connected) {
    if (_isOnline.value != connected) {
      _isOnline.value = connected;
      LoggerService.info(
        connected ? 'Device is online' : 'Device is offline',
        tag: 'Connectivity',
      );
    }
  }

  void dispose() {
    _checkTimer?.cancel();
  }
}
