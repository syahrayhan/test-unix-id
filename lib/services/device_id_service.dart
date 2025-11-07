import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// Service untuk mendapatkan unique device ID yang persisten
/// ID akan tetap sama meskipun aplikasi di-reinstall atau update
class DeviceIdService {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Mendapatkan unique device ID berdasarkan platform
  ///
  /// Returns:
  /// - Android: ANDROID_ID (persisten setelah reinstall)
  /// - Linux: Machine ID dari /etc/machine-id
  /// - iOS: identifierForVendor
  /// - Unknown platform: 'unsupported_platform'
  static Future<String> getDeviceId() async {
    try {
      if (Platform.isAndroid) {
        return await _getAndroidId();
      } else if (Platform.isLinux) {
        return await _getLinuxId();
      } else if (Platform.isIOS) {
        return await _getIOSId();
      } else if (Platform.isWindows) {
        return await _getWindowsId();
      } else if (Platform.isMacOS) {
        return await _getMacOSId();
      }
      return 'unsupported_platform';
    } catch (e) {
      debugPrint('Error getting device ID: $e');
      return 'error_$e';
    }
  }

  /// Mendapatkan Android ID
  /// ANDROID_ID adalah unique ID yang:
  /// - Persisten setelah reinstall app (dengan signing key yang sama)
  /// - Berbeda per kombinasi app signing key + device
  /// - Tidak berubah setelah app update
  static Future<String> _getAndroidId() async {
    final androidInfo = await _deviceInfo.androidInfo;
    return androidInfo.id; // ANDROID_ID
  }

  /// Mendapatkan Linux Machine ID
  /// Machine ID adalah unique ID yang:
  /// - Generated saat OS pertama kali di-install
  /// - Tersimpan di /etc/machine-id atau /var/lib/dbus/machine-id
  /// - Tidak berubah setelah reinstall aplikasi
  /// - Persisten selama OS tidak di-reinstall
  static Future<String> _getLinuxId() async {
    final linuxInfo = await _deviceInfo.linuxInfo;
    return linuxInfo.machineId ?? 'unknown_linux';
  }

  /// Mendapatkan iOS Identifier For Vendor
  /// identifierForVendor adalah unique ID yang:
  /// - Sama untuk semua app dari vendor yang sama
  /// - Reset setelah semua app dari vendor di-uninstall
  /// - Persisten selama masih ada 1 app dari vendor yang terinstall
  static Future<String> _getIOSId() async {
    final iosInfo = await _deviceInfo.iosInfo;
    return iosInfo.identifierForVendor ?? 'unknown_ios';
  }

  /// Mendapatkan Windows Device ID
  static Future<String> _getWindowsId() async {
    final windowsInfo = await _deviceInfo.windowsInfo;
    return windowsInfo.deviceId;
  }

  /// Mendapatkan macOS Device ID
  static Future<String> _getMacOSId() async {
    final macosInfo = await _deviceInfo.macOsInfo;
    return macosInfo.systemGUID ?? 'unknown_macos';
  }

  /// Mendapatkan informasi lengkap device untuk debugging
  static Future<Map<String, dynamic>> getDeviceInfo() async {
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return {
        'platform': 'Android',
        'deviceId': androidInfo.id,
        'brand': androidInfo.brand,
        'model': androidInfo.model,
        'androidVersion': androidInfo.version.release,
        'sdkInt': androidInfo.version.sdkInt,
      };
    } else if (Platform.isLinux) {
      final linuxInfo = await _deviceInfo.linuxInfo;
      return {
        'platform': 'Linux',
        'deviceId': linuxInfo.machineId,
        'name': linuxInfo.name,
        'version': linuxInfo.version,
        'prettyName': linuxInfo.prettyName,
      };
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return {
        'platform': 'iOS',
        'deviceId': iosInfo.identifierForVendor,
        'name': iosInfo.name,
        'model': iosInfo.model,
        'systemVersion': iosInfo.systemVersion,
      };
    }
    return {'platform': 'unknown'};
  }
}
