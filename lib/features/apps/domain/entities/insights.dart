import 'package:equatable/equatable.dart';

/// A package and how many Flutter apps depend on it.
final class PackageUsage extends Equatable {
  const PackageUsage({
    required this.name,
    required this.apps,
    required this.version,
  });

  final String name;
  final int apps;

  /// The most common version.
  final String version;

  @override
  List<Object?> get props => [name, apps, version];
}

/// Flutter apps grouped by version.
final class VersionCount extends Equatable {
  const VersionCount(this.label, this.apps);

  final String label;
  final int apps;

  @override
  List<Object?> get props => [label, apps];
}

final class Insights extends Equatable {
  const Insights({
    required this.flutterApps,
    required this.totalApps,
    required this.uniquePackages,
    required this.topPackages,
    required this.versions,
  });

  final int flutterApps;
  final int totalApps;
  final int uniquePackages;
  final List<PackageUsage> topPackages;
  final List<VersionCount> versions;

  @override
  List<Object?> get props => [
    flutterApps,
    totalApps,
    uniquePackages,
    topPackages,
    versions,
  ];
}
