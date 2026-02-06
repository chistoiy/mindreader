
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  // 检查并申请存储权限
  static Future<bool> requestStoragePermission() async {
    try {
      // 检查Android版本，确定需要申请的权限
      // 注意：permission_handler 库不再提供获取Android SDK版本的直接API
      // 这里我们直接申请所有可能需要的权限
      
      // 申请存储权限
      final status = await Permission.storage.request();
      
      // 申请媒体权限（Android 13+）
      final mediaStatus = await Permission.photos.request();
      
      return status.isGranted || mediaStatus.isGranted;
    } catch (e) {
      print('申请存储权限失败: $e');
      return false;
    }
  }

  // 检查存储权限状态
  static Future<bool> checkStoragePermission() async {
    try {
      // 检查存储权限
      final status = await Permission.storage.status;
      
      // 检查媒体权限（Android 13+）
      final mediaStatus = await Permission.photos.status;
      
      return status.isGranted || mediaStatus.isGranted;
    } catch (e) {
      print('检查存储权限失败: $e');
      return false;
    }
  }

  // 打开应用权限设置页面
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  // 检查并申请所有必要的权限
  static Future<Map<String, bool>> requestAllPermissions() async {
    final permissions = {
      'storage': await requestStoragePermission(),
    };
    return permissions;
  }

  // 检查所有必要的权限状态
  static Future<Map<String, bool>> checkAllPermissions() async {
    final permissions = {
      'storage': await checkStoragePermission(),
    };
    return permissions;
  }
}
