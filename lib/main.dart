import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'firebase_options.dart';
import 'services/device_id_service.dart';
import 'services/firebase_device_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unique Device ID Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const DeviceIdPage(),
    );
  }
}

class DeviceIdPage extends StatefulWidget {
  const DeviceIdPage({super.key});

  @override
  State<DeviceIdPage> createState() => _DeviceIdPageState();
}

class _DeviceIdPageState extends State<DeviceIdPage> {
  static const _deviceIdHistoryKey = 'history_device_id';
  static const _firebaseIdHistoryKey = 'history_firebase_installation_id';
  static const _firebaseTokenHistoryKey = 'history_firebase_token';
  static const _uuidHistoryKey = 'history_uuid';
  static const _uuidPersistentKey = 'persistent_uuid';

  String _deviceId = 'Loading...';
  Map<String, dynamic> _deviceInfo = {};
  String? _firebaseInstallationId;
  String? _firebaseToken;
  String? _uuidValue;
  List<IdComparisonRow> _comparisonRows = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIdentifiers();
  }

  Future<void> _loadIdentifiers() async {
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final deviceId = await DeviceIdService.getDeviceId();
      final deviceInfo = await DeviceIdService.getDeviceInfo();
      final firebaseData = await FirebaseDeviceService.getInstallationData();
      final uuidValue = await _getOrCreateUuid(prefs);

      final previousDeviceId = prefs.getString(_deviceIdHistoryKey);
      final previousFirebaseId = prefs.getString(_firebaseIdHistoryKey);
      final previousFirebaseToken = prefs.getString(_firebaseTokenHistoryKey);
      final previousUuid = prefs.getString(_uuidHistoryKey);

      final comparisonRows = [
        IdComparisonRow(
          label: 'Device ID (OS)',
          currentValue: deviceId,
          previousValue: previousDeviceId,
          status: _resolveStatus(deviceId, previousDeviceId),
          persistsAfterUpdate: true,
          persistsAfterReinstall: true,
          description:
              'Menggunakan ANDROID_ID / identifierForVendor langsung dari OS.',
        ),
        IdComparisonRow(
          label: 'Firebase Installation ID',
          currentValue: firebaseData.installationId,
          previousValue: previousFirebaseId,
          status: _resolveStatus(
              firebaseData.installationId, previousFirebaseId),
          persistsAfterUpdate: true,
          persistsAfterReinstall: false,
          description:
              'ID unik dari Firebase Installations. Reset ketika aplikasi di-install ulang.',
        ),
        IdComparisonRow(
          label: 'Firebase Installation Token',
          currentValue: firebaseData.authToken,
          previousValue: previousFirebaseToken,
          status:
              _resolveStatus(firebaseData.authToken, previousFirebaseToken),
          persistsAfterUpdate: true,
          persistsAfterReinstall: false,
          description:
              'Token otentikasi yang dipakai backend untuk mem-validasi installation ID.',
        ),
        IdComparisonRow(
          label: 'UUID Lokal',
          currentValue: uuidValue,
          previousValue: previousUuid,
          status: _resolveStatus(uuidValue, previousUuid),
          persistsAfterUpdate: true,
          persistsAfterReinstall: false,
          description:
              'UUID disimpan di SharedPreferences. Hilang ketika storage aplikasi ikut terhapus.',
        ),
      ];

      if (!mounted) return;
      setState(() {
        _deviceId = deviceId;
        _deviceInfo = deviceInfo;
        _firebaseInstallationId = firebaseData.installationId;
        _firebaseToken = firebaseData.authToken;
        _uuidValue = uuidValue;
        _comparisonRows = comparisonRows;
        _isLoading = false;
      });

      await _persistCurrentValues(
        prefs: prefs,
        deviceId: deviceId,
        firebaseId: firebaseData.installationId,
        firebaseToken: firebaseData.authToken,
        uuidValue: uuidValue,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deviceId = 'Error: $e';
        _deviceInfo = {};
        _firebaseInstallationId = null;
        _firebaseToken = null;
        _uuidValue = null;
        _comparisonRows = const [];
        _isLoading = false;
      });
    }
  }

  Future<void> _persistCurrentValues({
    required SharedPreferences prefs,
    required String deviceId,
    required String? firebaseId,
    required String? firebaseToken,
    required String uuidValue,
  }) async {
    await prefs.setString(_deviceIdHistoryKey, deviceId);
    await _setOrRemove(prefs, _firebaseIdHistoryKey, firebaseId);
    await _setOrRemove(prefs, _firebaseTokenHistoryKey, firebaseToken);
    await prefs.setString(_uuidHistoryKey, uuidValue);
  }

  Future<void> _setOrRemove(
      SharedPreferences prefs, String key, String? value) async {
    if (value == null || value.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, value);
    }
  }

  Future<String> _getOrCreateUuid(SharedPreferences prefs) async {
    final existing = prefs.getString(_uuidPersistentKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = const Uuid().v4();
    await prefs.setString(_uuidPersistentKey, generated);
    return generated;
  }

  ComparisonStatus _resolveStatus(String? current, String? previous) {
    if (current == null || current.isEmpty) return ComparisonStatus.noData;
    if (previous == null || previous.isEmpty) return ComparisonStatus.noData;
    return current == previous
        ? ComparisonStatus.same
        : ComparisonStatus.different;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Unique Device ID'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadIdentifiers,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDeviceIdCard(context),
                    const SizedBox(height: 20),
                    _buildDeviceInfoCard(context),
                    const SizedBox(height: 20),
                    _buildFirebaseCard(context),
                    const SizedBox(height: 20),
                    _buildComparisonCard(context),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadIdentifiers,
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh'),
      ),
    );
  }

  Widget _buildDeviceIdCard(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.fingerprint,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Device ID',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildValueContainer(_deviceId),
            const SizedBox(height: 12),
            Text(
              'ID ini akan tetap sama meskipun aplikasi di-update atau di-reinstall '
              '(selama OS tidak di-reset).',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 32,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Device Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._deviceInfo.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        '${entry.key}:',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: SelectableText(
                        '${entry.value}',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirebaseCard(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cloud_done_outlined,
                  size: 32,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Firebase Installation & UUID',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildKeyValue('Installation ID', _firebaseInstallationId),
            const SizedBox(height: 12),
            _buildKeyValue('Installation Token', _firebaseToken),
            const SizedBox(height: 12),
            _buildKeyValue('UUID Lokal', _uuidValue),
            const SizedBox(height: 12),
            Text(
              'Installation ID & token berasal dari Firebase App Installations. '
              'UUID lokal hanyalah fallback yang disimpan di storage aplikasi.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCard(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.compare_arrows,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Skema Perbandingan ID',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...List.generate(_comparisonRows.length, (index) {
              final row = _comparisonRows[index];
              return Column(
                children: [
                  _buildComparisonRow(row),
                  if (index != _comparisonRows.length - 1)
                    const Divider(height: 32),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonRow(IdComparisonRow row) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildKeyValue('Sekarang', row.currentValue),
        const SizedBox(height: 4),
        _buildKeyValue(
          'Sebelumnya',
          row.previousValue ?? 'Belum ada data (kemungkinan instalasi baru)',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildStatusChip(row.status),
            _buildExpectationChip('Update', row.persistsAfterUpdate),
            _buildExpectationChip('Reinstall', row.persistsAfterReinstall),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          row.description,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildKeyValue(String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: SelectableText(
            value == null || value.isEmpty ? '-' : value,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
      ],
    );
  }

  Widget _buildValueContainer(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: SelectableText(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildStatusChip(ComparisonStatus status) {
    late final Color color;
    late final IconData icon;
    late final String label;

    switch (status) {
      case ComparisonStatus.same:
        color = Colors.green;
        icon = Icons.check_circle;
        label = 'Sama dengan sebelumnya';
      case ComparisonStatus.different:
        color = Colors.redAccent;
        icon = Icons.highlight_off;
        label = 'Berbeda dari sebelumnya';
      case ComparisonStatus.noData:
        color = Colors.grey;
        icon = Icons.help_outline;
        label = 'Belum ada data pembanding';
    }

    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.white),
      label: Text(label),
      labelStyle: const TextStyle(color: Colors.white),
      backgroundColor: color,
    );
  }

  Widget _buildExpectationChip(String label, bool persists) {
    final color = persists ? Colors.blueGrey : Colors.deepOrange;
    final icon = persists ? Icons.lock_clock : Icons.autorenew;
    final text = persists ? '$label • Tetap' : '$label • Berubah';

    return Chip(
      avatar: Icon(icon, size: 18, color: Colors.white),
      label: Text(text),
      labelStyle: const TextStyle(color: Colors.white),
      backgroundColor: color,
    );
  }
}

enum ComparisonStatus { same, different, noData }

class IdComparisonRow {
  final String label;
  final String? currentValue;
  final String? previousValue;
  final ComparisonStatus status;
  final bool persistsAfterUpdate;
  final bool persistsAfterReinstall;
  final String description;

  const IdComparisonRow({
    required this.label,
    required this.currentValue,
    required this.previousValue,
    required this.status,
    required this.persistsAfterUpdate,
    required this.persistsAfterReinstall,
    required this.description,
  });
}
