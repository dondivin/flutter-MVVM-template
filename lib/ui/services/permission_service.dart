import 'package:permission_handler/permission_handler.dart';
import 'package:template_project/ui/services/logger_service.dart';

class PermissionService {
  Future<bool> requestCamera() => _request(Permission.camera);
  Future<bool> requestPhotos() => _request(Permission.photos);
  Future<bool> requestStorage() => _request(Permission.storage);
  Future<bool> requestNotification() => _request(Permission.notification);
  Future<bool> requestLocation() => _request(Permission.location);

  Future<bool> _request(Permission permission) async {
    final status = await permission.status;

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      LoggerService.warning(
        '${permission.toString()} permanently denied',
        tag: 'Permission',
      );
      await openAppSettings();
      return false;
    }

    final result = await permission.request();
    return result.isGranted;
  }

  Future<bool> hasCamera() => Permission.camera.isGranted;
  Future<bool> hasPhotos() => Permission.photos.isGranted;
  Future<bool> hasStorage() => Permission.storage.isGranted;
  Future<bool> hasNotification() => Permission.notification.isGranted;
  Future<bool> hasLocation() => Permission.location.isGranted;
}
