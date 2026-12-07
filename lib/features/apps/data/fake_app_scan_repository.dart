import 'dart:typed_data';

import '../../../core/constants/keys/storage_keys.dart';
import '../../../core/storage/prefs/preferences_storage.dart';
import '../domain/entities/app_details.dart';
import '../domain/entities/insights.dart';
import '../domain/entities/scan.dart';
import '../domain/entities/scanned_app.dart';
import '../domain/repositories/app_scan_repository.dart';
import 'fake_app_catalog.dart';

/// Scans a fixed pretend device ([FakeAppCatalog]); there is no native
/// detection yet. The permission answer survives restarts in preferences.
class FakeAppScanRepository implements AppScanRepository {
  FakeAppScanRepository(
    this._prefs, {
    this.latency = const Duration(milliseconds: 400),
    this.stepDelay = const Duration(milliseconds: 40),
  });

  final PreferencesStorage _prefs;

  /// How long a read takes, so the loading state is visible.
  final Duration latency;

  /// Time to check one app during a scan.
  final Duration stepDelay;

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
  Future<List<ScannedApp>> apps() async {
    await Future<void>.delayed(latency);
    return FakeAppCatalog.apps;
  }

  @override
  Stream<ScanProgress> scan() async* {
    final apps = FakeAppCatalog.apps;
    final found = <ScannedApp>[];
    for (var i = 0; i < apps.length; i++) {
      await Future<void>.delayed(stepDelay);
      if (apps[i].isFlutter) found.add(apps[i]);
      yield ScanProgress(
        scanned: i + 1,
        total: apps.length,
        current: apps[i].packageName,
        found: List.unmodifiable(found),
      );
    }
  }

  @override
  Future<AppDetails> details(String id) async {
    await Future<void>.delayed(latency);
    final app = FakeAppCatalog.apps.where((a) => a.id == id).firstOrNull;
    if (app == null) throw StateError('unknown app $id');
    return FakeAppCatalog.details(app);
  }

  @override
  Future<Insights> insights() async {
    await Future<void>.delayed(latency);
    return FakeAppCatalog.insights(FakeAppCatalog.apps);
  }

  /// The pretend apps have no icons: the list shows their first letter.
  @override
  Future<Uint8List?> icon(String id) async => null;
}
