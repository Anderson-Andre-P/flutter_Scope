import '../domain/entities/framework.dart';

/// A package found in a Flutter app's APK.
final class InspectedPackage {
  const InspectedPackage({required this.name, required this.hasNativeCode});

  factory InspectedPackage.fromJson(Map<String, Object?> json) =>
      InspectedPackage(
        name: json['name']! as String,
        hasNativeCode: json['native']! as bool,
      );

  final String name;
  final bool hasNativeCode;

  Map<String, Object?> toJson() => {'name': name, 'native': hasNativeCode};
}

/// One signal looked for in the APK.
final class InspectedSignal {
  const InspectedSignal({
    required this.path,
    required this.description,
    required this.found,
  });

  factory InspectedSignal.fromJson(Map<String, Object?> json) =>
      InspectedSignal(
        path: json['path']! as String,
        description: json['description']! as String,
        found: json['found']! as bool,
      );

  final String path;
  final String description;
  final bool found;

  Map<String, Object?> toJson() => {
    'path': path,
    'description': description,
    'found': found,
  };
}

/// Everything the scan concluded about one app. This is what is kept between
/// runs; the list, detail and insights are all built from it.
final class AppInspection {
  const AppInspection({
    required this.packageName,
    required this.name,
    required this.framework,
    required this.versionCode,
    required this.targetSdk,
    required this.packages,
    required this.signals,
    this.versionName,
    this.installer,
    this.abi,
    this.dartVersion,
    this.flutterMinor,
    this.debugBuild = false,
  });

  factory AppInspection.fromJson(Map<String, Object?> json) => AppInspection(
    packageName: json['package']! as String,
    name: json['name']! as String,
    framework: Framework.values.byName(json['framework']! as String),
    versionName: json['versionName'] as String?,
    versionCode: (json['versionCode']! as num).toInt(),
    targetSdk: (json['targetSdk']! as num).toInt(),
    installer: json['installer'] as String?,
    abi: json['abi'] as String?,
    dartVersion: json['dartVersion'] as String?,
    flutterMinor: json['flutterMinor'] as String?,
    debugBuild: json['debugBuild'] as bool? ?? false,
    packages: [
      for (final p in json['packages']! as List<Object?>)
        InspectedPackage.fromJson(p! as Map<String, Object?>),
    ],
    signals: [
      for (final s in json['signals']! as List<Object?>)
        InspectedSignal.fromJson(s! as Map<String, Object?>),
    ],
  );

  final String packageName;
  final String name;
  final Framework framework;
  final String? versionName;
  final int versionCode;
  final int targetSdk;
  final String? installer;
  final String? abi;

  /// "3.4.3", for a Flutter app whose engine could be read.
  final String? dartVersion;

  /// "3.22"; `null` for another framework or an unknown Dart.
  final String? flutterMinor;

  /// A debug (JIT) build instead of release (AOT).
  final bool debugBuild;
  final List<InspectedPackage> packages;
  final List<InspectedSignal> signals;

  Map<String, Object?> toJson() => {
    'package': packageName,
    'name': name,
    'framework': framework.name,
    'versionName': versionName,
    'versionCode': versionCode,
    'targetSdk': targetSdk,
    'installer': installer,
    'abi': abi,
    'dartVersion': dartVersion,
    'flutterMinor': flutterMinor,
    'debugBuild': debugBuild,
    'packages': [for (final p in packages) p.toJson()],
    'signals': [for (final s in signals) s.toJson()],
  };
}
