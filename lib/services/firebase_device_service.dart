import 'package:firebase_app_installations/firebase_app_installations.dart';
import 'package:flutter/foundation.dart';

/// Service sederhana untuk mengambil informasi Firebase Installation ID dan token
class FirebaseDeviceService {
  static final FirebaseInstallations _installations =
      FirebaseInstallations.instance;

  /// Mengambil installation ID yang diberikan oleh Firebase
  static Future<String?> getInstallationId() async {
    try {
      final id = await _installations.getId();
      debugPrint('Firebase Installation ID: $id');
      return id;
    } catch (e) {
      debugPrint('Error getting installation ID: $e');
      return null;
    }
  }

  /// Mengambil token authentication untuk installation ID
  static Future<String?> getAuthToken({bool forceRefresh = false}) async {
    try {
      final token = await _installations.getToken(forceRefresh);
      debugPrint('Firebase Installation Token fetched');
      return token;
    } catch (e) {
      debugPrint('Error getting installation token: $e');
      return null;
    }
  }

  /// Helper untuk mendapatkan ID + token sekaligus
  static Future<FirebaseInstallationData> getInstallationData(
      {bool forceRefresh = false}) async {
    final installationId = await getInstallationId();
    final authToken = await getAuthToken(forceRefresh: forceRefresh);

    return FirebaseInstallationData(
      installationId: installationId,
      authToken: authToken,
    );
  }
}

class FirebaseInstallationData {
  final String? installationId;
  final String? authToken;

  const FirebaseInstallationData({
    required this.installationId,
    required this.authToken,
  });
}
