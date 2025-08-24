import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();

  static Future<PermissionStatus> requestCameraPermission() async {
    if (kIsWeb) return PermissionStatus.granted;
    final status = await Permission.camera.status;
    if (status.isGranted) return status;
    return Permission.camera.request();
  }

  static Future<PermissionStatus> requestLocationPermission() async {
    if (kIsWeb) return PermissionStatus.granted;
    final status = await Permission.locationWhenInUse.status;
    if (status.isGranted) return status;
    return Permission.locationWhenInUse.request();
  }

  static Future<PermissionStatus> requestPhotosPermission() async {
    if (kIsWeb) return PermissionStatus.granted;
    // permission_handler maps photos to the appropriate platform permission
    final status = await Permission.photos.status;
    if (status.isGranted) return status;
    return Permission.photos.request();
  }

  // Convenience boolean helpers
  static Future<bool> ensureCameraPermission() async {
    final res = await requestCameraPermission();
    return res.isGranted;
  }

  static Future<bool> ensureLocationPermission() async {
    final res = await requestLocationPermission();
    return res.isGranted;
  }

  static Future<bool> ensurePhotosPermission() async {
    final res = await requestPhotosPermission();
    return res.isGranted;
  }
}
