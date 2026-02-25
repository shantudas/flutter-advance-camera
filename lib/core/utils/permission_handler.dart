import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

/// Handles permission requests for camera and storage
@lazySingleton
class AppPermissionHandler {
  /// Request camera permission
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Check if camera permission is granted
  Future<bool> isCameraPermissionGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Request storage permission
  Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted || status.isLimited;
  }

  /// Check if storage permission is granted
  Future<bool> isStoragePermissionGranted() async {
    final status = await Permission.storage.status;
    return status.isGranted || status.isLimited;
  }

  /// Request both camera and storage permissions
  Future<Map<Permission, PermissionStatus>>
  requestCameraAndStoragePermissions() async {
    return await [Permission.camera, Permission.storage].request();
  }

  /// Open app settings
  Future<bool> openAppSettings() async {
    return await openAppSettings();
  }

  /// Check if permission is permanently denied
  Future<bool> isPermissionPermanentlyDenied(Permission permission) async {
    final status = await permission.status;
    return status.isPermanentlyDenied;
  }
}
