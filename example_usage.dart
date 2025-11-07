// Contoh penggunaan DeviceIdService
// File ini menunjukkan berbagai cara menggunakan service

import 'lib/services/device_id_service.dart';

void main() async {
  // Contoh 1: Mendapatkan device ID sederhana
  await example1GetDeviceId();

  // Contoh 2: Mendapatkan device info lengkap
  await example2GetDeviceInfo();

  // Contoh 3: Menggunakan dalam login flow
  await example3LoginWithDeviceId();

  // Contoh 4: Error handling
  await example4ErrorHandling();
}

/// Contoh 1: Mendapatkan device ID sederhana
Future<void> example1GetDeviceId() async {
  print('\n=== Contoh 1: Get Device ID ===');

  String deviceId = await DeviceIdService.getDeviceId();
  print('Device ID: $deviceId');

  // Gunakan device ID untuk:
  // - Analytics tracking
  // - Device verification
  // - User session management
}

/// Contoh 2: Mendapatkan device info lengkap
Future<void> example2GetDeviceInfo() async {
  print('\n=== Contoh 2: Get Device Info ===');

  Map<String, dynamic> deviceInfo = await DeviceIdService.getDeviceInfo();
  print('Platform: ${deviceInfo['platform']}');
  print('Device ID: ${deviceInfo['deviceId']}');

  // Android specific
  if (deviceInfo['platform'] == 'Android') {
    print('Brand: ${deviceInfo['brand']}');
    print('Model: ${deviceInfo['model']}');
    print('Android Version: ${deviceInfo['androidVersion']}');
  }

  // Linux specific
  if (deviceInfo['platform'] == 'Linux') {
    print('Distribution: ${deviceInfo['prettyName']}');
    print('Version: ${deviceInfo['version']}');
  }
}

/// Contoh 3: Menggunakan dalam login flow
Future<void> example3LoginWithDeviceId() async {
  print('\n=== Contoh 3: Login with Device ID ===');

  String username = 'user@example.com';
  String password = 'password123';
  String deviceId = await DeviceIdService.getDeviceId();

  // Kirim ke backend
  Map<String, dynamic> loginPayload = {
    'username': username,
    'password': password,
    'device_id': deviceId,
    'timestamp': DateTime.now().toIso8601String(),
  };

  print('Login payload: $loginPayload');

  // Backend bisa menggunakan device_id untuk:
  // - Detect login dari device baru
  // - Enforce device limit (max 5 devices)
  // - Track user activity per device
}

/// Contoh 4: Error handling
Future<void> example4ErrorHandling() async {
  print('\n=== Contoh 4: Error Handling ===');

  try {
    String deviceId = await DeviceIdService.getDeviceId();

    if (deviceId.startsWith('error_')) {
      print('Failed to get device ID: $deviceId');
      // Fallback: generate temporary ID atau gunakan UUID
    } else if (deviceId == 'unsupported_platform') {
      print('Platform not supported');
      // Handle unsupported platform
    } else {
      print('Successfully got device ID: $deviceId');
    }
  } catch (e) {
    print('Exception occurred: $e');
    // Handle exception
  }
}

/// Contoh 5: Caching device ID
class DeviceIdCache {
  static String? _cachedDeviceId;

  static Future<String> getDeviceId() async {
    // Return cached value if available
    if (_cachedDeviceId != null) {
      return _cachedDeviceId!;
    }

    // Get and cache device ID
    _cachedDeviceId = await DeviceIdService.getDeviceId();
    return _cachedDeviceId!;
  }

  static void clearCache() {
    _cachedDeviceId = null;
  }
}

/// Contoh 6: Integration dengan API
class ApiService {
  static const String baseUrl = 'https://api.example.com';

  static Future<void> registerDevice() async {
    String deviceId = await DeviceIdService.getDeviceId();
    Map<String, dynamic> deviceInfo = await DeviceIdService.getDeviceInfo();

    Map<String, dynamic> payload = {
      'device_id': deviceId,
      'platform': deviceInfo['platform'],
      'device_info': deviceInfo,
      'registered_at': DateTime.now().toIso8601String(),
    };

    // POST ke backend
    print('POST $baseUrl/devices/register');
    print('Payload: $payload');

    // Backend response example:
    // {
    //   "success": true,
    //   "device_id": "abc123",
    //   "device_token": "xyz789",
    //   "message": "Device registered successfully"
    // }
  }

  static Future<void> checkDeviceStatus() async {
    String deviceId = await DeviceIdService.getDeviceId();

    // GET device status dari backend
    print('GET $baseUrl/devices/$deviceId/status');

    // Backend response example:
    // {
    //   "device_id": "abc123",
    //   "status": "active",
    //   "last_seen": "2025-01-07T10:30:00Z",
    //   "is_trusted": true
    // }
  }
}
