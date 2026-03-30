import 'dart:io';

import 'package:permission_handler/permission_handler.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class PermissionService {
  // ──────────────────────────────────────────────
  //  CAMERA & NOTIFICATIONS
  // ──────────────────────────────────────────────

  Future<bool> requestCamera() => _request(Permission.camera);
  Future<bool> requestNotification() => _request(Permission.notification);

  Future<bool> hasCamera() => Permission.camera.isGranted;
  Future<bool> hasNotification() => Permission.notification.isGranted;

  // ──────────────────────────────────────────────
  //  MEDIA ACCESS (policy-compliant per Android version)
  //
  //  Android 13+ (API 33): granular READ_MEDIA_* permissions
  //  Android 12 and below: legacy READ_EXTERNAL_STORAGE
  //  iOS: Permission.photos
  // ──────────────────────────────────────────────

  Future<bool> requestMediaImages() async {
    if (Platform.isAndroid) {
      return _request(Permission.photos);
    }
    return _request(Permission.photos);
  }

  Future<bool> requestMediaVideos() async {
    if (Platform.isAndroid) {
      return _request(Permission.videos);
    }
    return _request(Permission.photos);
  }

  Future<bool> requestMediaAudio() async {
    if (Platform.isAndroid) {
      return _request(Permission.audio);
    }
    return _request(Permission.mediaLibrary);
  }

  /// Requests all media permissions needed for the file browser.
  /// On Android 13+ this requests READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_AUDIO.
  /// On older Android it requests READ_EXTERNAL_STORAGE.
  Future<bool> requestAllMedia() async {
    if (Platform.isAndroid) {
      final statuses = await [
        Permission.photos,
        Permission.videos,
        Permission.audio,
      ].request();

      final allGranted = statuses.values.every(
        (s) => s.isGranted || s.isLimited,
      );

      if (!allGranted) {
        final anyPermanentlyDenied = statuses.values.any(
          (s) => s.isPermanentlyDenied,
        );
        if (anyPermanentlyDenied) {
          LoggerService.warning(
            'Some media permissions permanently denied',
            tag: 'Permission',
          );
          await openAppSettings();
        }
      }
      return allGranted;
    }

    return _request(Permission.photos);
  }

  /// For file management features that need access beyond media files
  /// (documents, archives, etc). Requires Play Console declaration.
  Future<bool> requestManageExternalStorage() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.manageExternalStorage.status;
    if (status.isGranted) return true;

    final result = await Permission.manageExternalStorage.request();
    return result.isGranted;
  }

  /// Legacy storage for Android 12 and below.
  Future<bool> requestStorage() => _request(Permission.storage);
  Future<bool> hasStorage() => Permission.storage.isGranted;

  // ──────────────────────────────────────────────
  //  P2P / NEARBY CONNECTIONS
  //
  //  WiFi Direct and Nearby Connections need location (Android 12-)
  //  or NEARBY_WIFI_DEVICES (Android 13+) plus Bluetooth.
  // ──────────────────────────────────────────────

  /// Requests all permissions needed for P2P device discovery and transfer.
  Future<bool> requestP2PPermissions() async {
    if (Platform.isAndroid) {
      final statuses = await [
        Permission.location,
        Permission.nearbyWifiDevices,
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
      ].request();

      final allGranted = statuses.values.every(
        (s) => s.isGranted || s.isLimited,
      );

      if (!allGranted) {
        final permanentlyDenied = statuses.entries
            .where((e) => e.value.isPermanentlyDenied)
            .map((e) => e.key.toString())
            .toList();
        if (permanentlyDenied.isNotEmpty) {
          LoggerService.warning(
            'P2P permissions permanently denied: $permanentlyDenied',
            tag: 'Permission',
          );
          await openAppSettings();
        }
      }
      return allGranted;
    }

    // iOS: local network + Bluetooth
    final locationGranted = await _request(Permission.location);
    final bluetoothGranted = await _request(Permission.bluetooth);
    return locationGranted && bluetoothGranted;
  }

  Future<bool> requestLocation() => _request(Permission.location);
  Future<bool> hasLocation() => Permission.location.isGranted;

  Future<bool> requestBluetooth() async {
    if (Platform.isAndroid) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ].request();
      return statuses.values.every((s) => s.isGranted);
    }
    return _request(Permission.bluetooth);
  }

  // ──────────────────────────────────────────────
  //  CORE REQUEST HELPER
  // ──────────────────────────────────────────────

  Future<bool> _request(Permission permission) async {
    final status = await permission.status;

    if (status.isGranted || status.isLimited) return true;

    if (status.isPermanentlyDenied) {
      LoggerService.warning(
        '${permission.toString()} permanently denied',
        tag: 'Permission',
      );
      await openAppSettings();
      return false;
    }

    final result = await permission.request();
    return result.isGranted || result.isLimited;
  }
}
