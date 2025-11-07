# Unique Device ID - Flutter

Project Flutter untuk mendapatkan unique device ID yang **persisten** (tetap sama meskipun aplikasi di-reinstall atau update).

## Features

- ✅ Support Android & Linux (bisa diperluas ke iOS, Windows, macOS)
- ✅ Device ID tetap sama setelah reinstall aplikasi
- ✅ Device ID tetap sama setelah update aplikasi
- ✅ Menggunakan plugin `device_info_plus` yang reliable dan well-maintained
- ✅ UI yang clean untuk menampilkan device ID dan informasi device

## Device ID Sources

### Android
- Menggunakan **ANDROID_ID** (`Settings.Secure.ANDROID_ID`)
- Persisten untuk kombinasi: app signing key + device
- Tidak berubah setelah reinstall (dengan signing key yang sama)
- Tidak berubah setelah app update

### Linux
- Menggunakan **Machine ID** dari `/etc/machine-id`
- Generated saat OS pertama kali di-install
- Persisten selama OS tidak di-reinstall
- Unique per instalasi OS

### iOS (Optional)
- Menggunakan **identifierForVendor**
- Sama untuk semua app dari vendor yang sama
- Persisten selama masih ada 1 app dari vendor terinstall

## Installation

1. Clone atau download project ini
2. Install dependencies:
```bash
flutter pub get
```

3. Run aplikasi:
```bash
# Untuk Android
flutter run

# Untuk Linux
flutter run -d linux

# Untuk iOS
flutter run -d ios
```

## Usage

### 1. Get Device ID (Offline)

```dart
import 'services/device_id_service.dart';

// Mendapatkan device ID
String deviceId = await DeviceIdService.getDeviceId();
print('Device ID: $deviceId');

// Mendapatkan informasi lengkap device
Map<String, dynamic> deviceInfo = await DeviceIdService.getDeviceInfo();
print('Device Info: $deviceInfo');
```

### 2. Firebase Integration (Online)

```dart
import 'services/firebase_device_service.dart';

// Register device ke Firebase
await FirebaseDeviceService.registerDevice();

// Check apakah device sudah terdaftar
bool isRegistered = await FirebaseDeviceService.isDeviceRegistered();

// Associate device dengan user
await FirebaseDeviceService.associateDeviceWithUser('user_123');

// Update last seen
await FirebaseDeviceService.updateLastSeen();
```

Lihat [FIREBASE_INTEGRATION.md](FIREBASE_INTEGRATION.md) untuk dokumentasi lengkap Firebase.

### Contoh Output

**Android:**
```
Device ID: 9774d56d682e549c
Platform: Android
Brand: samsung
Model: SM-G973F
Android Version: 12
SDK Int: 31
```

**Linux:**
```
Device ID: a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6
Platform: Linux
Name: Ubuntu
Version: 22.04
```

## File Structure

```
lib/
├── main.dart                      # UI untuk menampilkan device ID
└── services/
    └── device_id_service.dart     # Service untuk mendapatkan device ID
```

## Dependencies

- `device_info_plus: ^10.1.2` - Plugin untuk mendapatkan device information
- `firebase_core: ^3.8.1` - Firebase core
- `firebase_auth: ^5.3.4` - Firebase authentication
- `cloud_firestore: ^5.5.2` - Cloud Firestore for storing device data

## Important Notes

### Android
- `ANDROID_ID` akan **berubah** jika:
  - Factory reset (di Android 7 ke bawah)
  - Signing key app berubah (debug vs release)
- `ANDROID_ID` akan **tetap sama** jika:
  - Reinstall app (dengan signing key sama)
  - Update app
  - Device restart

### Linux
- `Machine ID` akan **berubah** jika:
  - OS di-reinstall
- `Machine ID` akan **tetap sama** jika:
  - Reinstall aplikasi
  - Update aplikasi
  - System reboot

## Privacy Considerations

Device ID adalah informasi sensitif. Pastikan:
1. ✅ Inform user bahwa Anda mengumpulkan device ID
2. ✅ Jelaskan untuk apa device ID digunakan
3. ✅ Simpan dengan aman (encrypt jika perlu)
4. ✅ Comply dengan GDPR, CCPA, dan regulasi privacy lainnya

## Alternative Plugins

Jika `device_info_plus` tidak sesuai, coba alternatif ini:

1. **platform_device_id** - API lebih sederhana
2. **mobile_device_identifier** - MediaDRM-based untuk Android (paling persisten)
3. **unique_identifier** - Support web juga

## License

MIT License

## Author

Created for Synapsis project
