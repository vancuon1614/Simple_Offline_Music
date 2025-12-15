// lib/services/permission_service.dart
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request correct permission based on Android version
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;

    if (await _isAndroid13OrAbove()) {
      return _requestAudioPermission();
    } else {
      return _requestStoragePermission();
    }
  }

  /// Android < 13
  Future<bool> _requestStoragePermission() async {
    var status = await Permission.storage.status;

    if (status.isGranted) return true;

    status = await Permission.storage.request();

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    return status.isGranted;
  }

  /// Android 13+
  Future<bool> _requestAudioPermission() async {
    var status = await Permission.audio.status;

    if (status.isGranted) return true;

    status = await Permission.audio.request();

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    return status.isGranted;
  }

  /// Check permission correctly
  Future<bool> hasPermission() async {
    if (!Platform.isAndroid) return true;

    if (await _isAndroid13OrAbove()) {
      return Permission.audio.isGranted;
    } else {
      return Permission.storage.isGranted;
    }
  }

  /// Detect Android 13+
  Future<bool> _isAndroid13OrAbove() async {
    return (await Permission.audio.status) != PermissionStatus.restricted;
  }
}
