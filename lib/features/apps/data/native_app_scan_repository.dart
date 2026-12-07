import 'dart:convert';
import 'dart:typed_data';

import '../../../core/constants/keys/storage_keys.dart';
import '../../../core/storage/prefs/preferences_storage.dart';
import '../domain/entities/app_details.dart';
import '../domain/entities/insights.dart';
import '../domain/entities/scan.dart';
import '../domain/entities/scanned_app.dart';
import '../domain/repositories/app_scan_repository.dart';
import 'app_classifier.dart';
import 'app_inspection.dart';
import 'app_inspection_mapper.dart';
import 'app_scanner_platform.dart';

/// Scans the apps really installed on the device. The platform reads each
/// APK, [AppClassifier] decides what it was built with, and the result of
/// the last finished scan is kept in preferences.
///
/// The permission is the user's consent inside this app: Android grants
/// `QUERY_ALL_PACKAGES` at install time.
class NativeAppScanRepository implements AppScanRepository {
  NativeAppScanRepository(
    this._platform,
    this._prefs, [
    this._classifier = const AppClassifier(),
  ]);

  final AppScannerPlatform _platform;
  final PreferencesStorage _prefs;
  final AppClassifier _classifier;

  @override
  Future<ScanPermission> permission() async =>
      _prefs.getString(StorageKeys.scanPermission) ==
          ScanPermission.granted.name
      ? ScanPermission.granted
      : ScanPermission.denied;

  @override
  Future<ScanPermission> requestPermission() async {
    await _prefs.setString(
      StorageKeys.scanPermission,
      ScanPermission.granted.name,
    );
    return ScanPermission.granted;
  }

  @override
  Future<List<ScannedApp>> apps() async => [
    for (final i in _load()) AppInspectionMapper.toApp(i),
  ];

  @override
  Stream<ScanProgress> scan() async* {
    final includeSystem = _flag(StorageKeys.includeSystemApps, false);
    final detectOthers = _flag(StorageKeys.detectOtherFrameworks, true);
    final installed = await _platform.listApps(includeSystem: includeSystem);

    final results = <AppInspection>[];
    final found = <ScannedApp>[];
    if (installed.isEmpty) {
      yield const ScanProgress(scanned: 0, total: 0, current: '', found: []);
    }
    for (var i = 0; i < installed.length; i++) {
      final app = installed[i];
      ApkFacts facts;
      try {
        facts = await _platform.inspect(app.packageName);
      } on Exception {
        // One unreadable APK must not stop the scan: it counts as native.
        facts = const ApkFacts();
      }
      final inspection = _classifier.classify(
        app,
        facts,
        detectOthers: detectOthers,
      );
      results.add(inspection);
      final scanned = AppInspectionMapper.toApp(inspection);
      if (scanned.isFlutter) found.add(scanned);
      yield ScanProgress(
        scanned: i + 1,
        total: installed.length,
        current: app.packageName,
        found: List.unmodifiable(found),
      );
    }
    // Only a finished scan replaces the kept result.
    await _save(results);
  }

  @override
  Future<AppDetails> details(String id) async {
    final inspection = _load().where((i) => i.packageName == id).firstOrNull;
    if (inspection == null) throw StateError('app $id was not scanned');
    return AppInspectionMapper.toDetails(inspection);
  }

  @override
  Future<Insights> insights() async => AppInspectionMapper.toInsights(_load());

  @override
  Future<Uint8List?> icon(String id) async {
    try {
      return await _platform.icon(id);
    } on Exception {
      // An app without an icon shows its first letter instead.
      return null;
    }
  }

  bool _flag(String key, bool fallback) => switch (_prefs.getString(key)) {
    'true' => true,
    'false' => false,
    _ => fallback,
  };

  List<AppInspection> _load() {
    final raw = _prefs.getString(StorageKeys.scanResult);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<Object?>)
          AppInspection.fromJson(item! as Map<String, Object?>),
      ];
    } on Object {
      // A result from an older version of the app: scan again.
      return const [];
    }
  }

  Future<void> _save(List<AppInspection> results) => _prefs.setString(
    StorageKeys.scanResult,
    jsonEncode([for (final r in results) r.toJson()]),
  );
}
