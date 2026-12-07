import 'package:flutter/services.dart';

/// One installed app, as the platform lists it.
final class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
    required this.versionCode,
    required this.targetSdk,
    required this.isSystem,
    this.versionName,
    this.installer,
  });

  factory InstalledApp.fromMap(Map<Object?, Object?> map) => InstalledApp(
    packageName: map['package']! as String,
    label: map['label']! as String,
    versionName: map['versionName'] as String?,
    versionCode: (map['versionCode'] as num?)?.toInt() ?? 0,
    targetSdk: (map['targetSdk'] as num?)?.toInt() ?? 0,
    installer: map['installer'] as String?,
    isSystem: map['isSystem'] as bool? ?? false,
  );

  final String packageName;
  final String label;
  final String? versionName;
  final int versionCode;
  final int targetSdk;
  final String? installer;
  final bool isSystem;
}

/// What the platform read from an app's APK files. Facts only: whether the
/// app is Flutter is decided from these in `AppClassifier`.
final class ApkFacts {
  const ApkFacts({
    this.entries = const [],
    this.flutterAssetCount = 0,
    this.dartVersion,
    this.assetPackages = const [],
    this.plugins = const [],
    this.flutterEmbedding = false,
  });

  factory ApkFacts.fromMap(Map<Object?, Object?> map) => ApkFacts(
    entries: _strings(map['entries']),
    flutterAssetCount: (map['flutterAssetCount'] as num?)?.toInt() ?? 0,
    dartVersion: map['dartVersion'] as String?,
    assetPackages: _strings(map['assetPackages']),
    plugins: _strings(map['plugins']),
    flutterEmbedding: map['flutterEmbedding'] as bool? ?? false,
  );

  /// APK entries worth knowing about: native libraries, the Flutter asset
  /// manifest and snapshots, the React Native bundle.
  final List<String> entries;

  /// Files under `assets/flutter_assets/`.
  final int flutterAssetCount;

  /// "3.4.3", read from the Dart VM inside `libflutter.so`.
  final String? dartVersion;

  /// Packages that bundle assets (`packages/<name>/…` in the manifest).
  final List<String> assetPackages;

  /// Fully qualified names of the plugin classes in the dex files.
  final List<String> plugins;

  /// The manifest declares the v2 Flutter embedding.
  final bool flutterEmbedding;

  static List<String> _strings(Object? value) => [
    for (final v in value as List<Object?>? ?? const []) v! as String,
  ];
}

/// The native side of the scanner.
abstract interface class AppScannerPlatform {
  Future<List<InstalledApp>> listApps({required bool includeSystem});

  Future<ApkFacts> inspect(String packageName);

  /// The launcher icon as PNG bytes; `null` when the app has none.
  Future<Uint8List?> icon(String packageName);
}

/// Talks to `MainActivity` over a method channel (Android only).
class MethodChannelAppScanner implements AppScannerPlatform {
  const MethodChannelAppScanner([
    this._channel = const MethodChannel('com.flutter.scope.app/scanner'),
  ]);

  final MethodChannel _channel;

  @override
  Future<List<InstalledApp>> listApps({required bool includeSystem}) async {
    final list = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'listApps',
      {'includeSystem': includeSystem},
    );
    return [
      for (final map in list ?? <Map<Object?, Object?>>[])
        InstalledApp.fromMap(map),
    ];
  }

  @override
  Future<ApkFacts> inspect(String packageName) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('inspect', {
      'package': packageName,
    });
    return ApkFacts.fromMap(map ?? const {});
  }

  @override
  Future<Uint8List?> icon(String packageName) =>
      _channel.invokeMethod<Uint8List>('icon', {'package': packageName});
}
