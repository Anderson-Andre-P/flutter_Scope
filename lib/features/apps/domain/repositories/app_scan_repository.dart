import 'dart:typed_data';

import '../entities/app_details.dart';
import '../entities/insights.dart';
import '../entities/scan.dart';
import '../entities/scanned_app.dart';

/// Where the installed apps and what was detected about them come from.
/// Implementations throw `AppException`s.
abstract interface class AppScanRepository {
  Future<ScanPermission> permission();

  /// Asks the user; resolves to the answer.
  Future<ScanPermission> requestPermission();

  /// The result of the last scan, every installed app.
  Future<List<ScannedApp>> apps();

  /// Runs a scan, emitting a snapshot per app checked. The result of a
  /// finished scan replaces what [apps] returns.
  Stream<ScanProgress> scan();

  Future<AppDetails> details(String id);

  Future<Insights> insights();

  /// The app's icon as PNG bytes, or `null` when there is none (an icon is
  /// decoration: failing to get one is not an error).
  Future<Uint8List?> icon(String id);
}
