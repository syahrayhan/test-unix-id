# Firebase Integration Guide

## Overview

Project ini sudah terintegrasi dengan Firebase untuk menyimpan dan mengelola device information di cloud.

## Setup

### 1. Firebase Project
Project sudah dikonfigurasi dengan Firebase project: `madhani-fms-tablet`

**Platforms yang sudah dikonfigurasi:**
- ✅ Android
- ✅ iOS
- ✅ Windows

**Platforms yang TIDAK dikonfigurasi:**
- ❌ Linux (tidak didukung Firebase secara native)
- ❌ macOS
- ❌ Web

### 2. Dependencies

```yaml
dependencies:
  firebase_core: ^3.8.1
  firebase_auth: ^5.3.4
  cloud_firestore: ^5.5.2
```

### 3. Initialization

Firebase sudah diinisialisasi di `main.dart`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}
```

## Firebase Device Service

### Register Device

```dart
import 'services/firebase_device_service.dart';

// Register device pertama kali
await FirebaseDeviceService.registerDevice();
```

**Data yang disimpan:**
```json
{
  "device_id": "abc123...",
  "platform": "Android",
  "registered_at": "2025-01-07T10:00:00Z",
  "last_seen": "2025-01-07T10:00:00Z",
  "device_info": {
    "brand": "Samsung",
    "model": "SM-G973F",
    "androidVersion": "12",
    "sdkInt": 31
  }
}
```

### Update Last Seen

```dart
// Update last seen setiap kali app dibuka
await FirebaseDeviceService.updateLastSeen();
```

### Check Device Registration

```dart
bool isRegistered = await FirebaseDeviceService.isDeviceRegistered();
if (isRegistered) {
  print('Device sudah terdaftar');
} else {
  print('Device belum terdaftar');
  await FirebaseDeviceService.registerDevice();
}
```

### Associate Device dengan User

```dart
// Login flow
String userId = 'user_123';
await FirebaseDeviceService.associateDeviceWithUser(userId);
```

### Get User's Devices

```dart
// Mendapatkan semua device yang terdaftar untuk user
List<Map<String, dynamic>> devices =
    await FirebaseDeviceService.getDevicesByUser('user_123');

print('User has ${devices.length} devices registered');
```

### Mark Device as Trusted

```dart
// Mark device sebagai trusted setelah verifikasi
await FirebaseDeviceService.markDeviceAsTrusted(true);
```

## Firestore Structure

### Collection: `devices`

```
devices/
├── abc123...  (Device ID sebagai Document ID)
│   ├── device_id: "abc123..."
│   ├── platform: "Android"
│   ├── user_id: "user_123" (optional)
│   ├── registered_at: Timestamp
│   ├── last_seen: Timestamp
│   ├── is_trusted: true/false
│   ├── verified_at: Timestamp
│   ├── status: "active" | "unregistered"
│   └── device_info: {
│       ├── brand: "Samsung"
│       ├── model: "SM-G973F"
│       ├── androidVersion: "12"
│       └── sdkInt: 31
│   }
```

## Use Cases

### 1. Device Verification Flow

```dart
Future<void> verifyDevice() async {
  // 1. Cek apakah device sudah terdaftar
  bool isRegistered = await FirebaseDeviceService.isDeviceRegistered();

  if (!isRegistered) {
    // 2. Register device baru
    await FirebaseDeviceService.registerDevice();

    // 3. Minta user untuk verifikasi (email/SMS)
    await sendVerificationCode();

    // 4. Setelah verifikasi, mark sebagai trusted
    await FirebaseDeviceService.markDeviceAsTrusted(true);
  } else {
    // 5. Update last seen
    await FirebaseDeviceService.updateLastSeen();
  }
}
```

### 2. Multi-Device Management

```dart
Future<void> showUserDevices(String userId) async {
  // Get all devices untuk user
  List<Map<String, dynamic>> devices =
      await FirebaseDeviceService.getDevicesByUser(userId);

  for (var device in devices) {
    print('Device: ${device['platform']}');
    print('Last seen: ${device['last_seen']}');
    print('Trusted: ${device['is_trusted']}');
  }
}
```

### 3. Device Limit Enforcement

```dart
Future<bool> canRegisterNewDevice(String userId, int maxDevices) async {
  List<Map<String, dynamic>> devices =
      await FirebaseDeviceService.getDevicesByUser(userId);

  // Filter only active devices
  final activeDevices = devices.where((d) =>
      d['status'] != 'unregistered'
  ).toList();

  if (activeDevices.length >= maxDevices) {
    print('Maximum device limit reached');
    return false;
  }

  return true;
}
```

### 4. Suspicious Activity Detection

```dart
Future<void> detectSuspiciousActivity(String userId) async {
  List<Map<String, dynamic>> devices =
      await FirebaseDeviceService.getDevicesByUser(userId);

  // Cek jika ada device baru yang tidak trusted
  final untrustedDevices = devices.where((d) =>
      d['is_trusted'] != true
  ).toList();

  if (untrustedDevices.isNotEmpty) {
    // Send notification ke user
    print('⚠️ New device detected! Please verify.');
  }
}
```

## Firestore Security Rules

Tambahkan security rules di Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Devices collection
    match /devices/{deviceId} {
      // Allow read if authenticated
      allow read: if request.auth != null;

      // Allow write only to own device
      allow create, update: if request.auth != null
                            && request.resource.data.device_id == deviceId;

      // Prevent delete
      allow delete: if false;
    }
  }
}
```

## Analytics dengan Firebase

### Device Count by Platform

```dart
Map<String, int> stats =
    await FirebaseDeviceService.getDeviceCountByPlatform();

print('Android devices: ${stats['Android']}');
print('iOS devices: ${stats['iOS']}');
print('Linux (Termux) devices: ${stats['Linux (Termux)']}');
```

## Linux Support

**Important:** Firebase tidak support Linux secara native. Namun:

1. **Termux di Android** akan terdeteksi sebagai `Linux (Termux)` dan tetap bisa menggunakan Firebase Android SDK
2. **Pure Linux Desktop** tidak bisa menggunakan Firebase
   - Solusi: Gunakan REST API atau Firebase Admin SDK dari backend

## Testing

### Test Firebase Connection

```dart
void testFirebaseConnection() async {
  try {
    await FirebaseDeviceService.registerDevice();
    print('✅ Firebase connected successfully');
  } catch (e) {
    print('❌ Firebase connection failed: $e');
  }
}
```

## Troubleshooting

### Error: Platform not supported

**Masalah:** Mencoba run di Linux pure
**Solusi:** Firebase hanya support Android, iOS, Windows, Web, macOS

### Error: Missing google-services.json

**Masalah:** Android build gagal
**Solusi:** Download `google-services.json` dari Firebase Console → Project Settings → Android app

### Error: Permission denied

**Masalah:** Firestore security rules terlalu strict
**Solusi:** Update Firestore rules di Firebase Console

## Best Practices

1. ✅ **Always update last_seen** ketika app dibuka
2. ✅ **Verify new devices** sebelum mark sebagai trusted
3. ✅ **Limit number of devices** per user (misal: max 5 devices)
4. ✅ **Log device changes** untuk audit trail
5. ✅ **Encrypt sensitive data** sebelum simpan ke Firestore
6. ✅ **Handle offline mode** dengan Firestore offline persistence

## Example: Complete Login Flow

```dart
Future<void> loginWithDeviceVerification(String userId) async {
  // 1. Get device ID
  String deviceId = await DeviceIdService.getDeviceId();

  // 2. Check if device is registered
  bool isRegistered = await FirebaseDeviceService.isDeviceRegistered();

  if (!isRegistered) {
    // 3. Register new device
    await FirebaseDeviceService.registerDevice();

    // 4. Send verification email/SMS
    print('New device detected. Please verify via email.');

    // 5. Wait for user verification
    // ... (implement verification logic)

    // 6. Mark as trusted after verification
    await FirebaseDeviceService.markDeviceAsTrusted(true);
  }

  // 7. Associate with user
  await FirebaseDeviceService.associateDeviceWithUser(userId);

  // 8. Update last seen
  await FirebaseDeviceService.updateLastSeen();

  print('✅ Login successful from device: $deviceId');
}
```

## Conclusion

Firebase integration memberikan:
- ✅ Cloud storage untuk device information
- ✅ Real-time sync antar devices
- ✅ Multi-device management
- ✅ Security & authentication
- ✅ Analytics & monitoring

Untuk Linux pure, gunakan alternative backend atau REST API.
