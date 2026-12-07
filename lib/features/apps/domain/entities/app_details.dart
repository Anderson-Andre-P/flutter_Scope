import 'package:equatable/equatable.dart';

import 'scanned_app.dart';

/// A dependency found in `pubspec.lock`.
final class AppPackage extends Equatable {
  const AppPackage({
    required this.name,
    required this.description,
    required this.version,
    this.hasNativeCode = false,
  });

  final String name;
  final String description;
  final String version;
  final bool hasNativeCode;

  @override
  List<Object?> get props => [name, description, version, hasNativeCode];
}

/// One signal looked for in the APK; [found] says whether it was there.
final class Evidence extends Equatable {
  const Evidence({
    required this.path,
    required this.description,
    required this.found,
  });

  final String path;
  final String description;
  final bool found;

  @override
  List<Object?> get props => [path, description, found];
}

/// A label → value row of the overview.
final class DetailRow extends Equatable {
  const DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  List<Object?> get props => [label, value];
}

/// Everything the detail screen shows about one [app].
final class AppDetails extends Equatable {
  const AppDetails({
    required this.app,
    required this.headline,
    required this.summary,
    required this.tags,
    required this.rows,
    required this.packages,
    required this.evidence,
  });

  final ScannedApp app;

  /// "Built with Flutter" / "Not built with Flutter".
  final String headline;

  /// "Flutter 3.22.2 · Dart 3.4.3".
  final String summary;
  final List<String> tags;
  final List<DetailRow> rows;
  final List<AppPackage> packages;
  final List<Evidence> evidence;

  int get nativePluginCount => packages.where((p) => p.hasNativeCode).length;
  int get foundSignals => evidence.where((e) => e.found).length;

  @override
  List<Object?> get props => [
    app,
    headline,
    summary,
    tags,
    rows,
    packages,
    evidence,
  ];
}
