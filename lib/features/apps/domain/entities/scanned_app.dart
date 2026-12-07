import 'package:equatable/equatable.dart';

import 'framework.dart';

/// One installed app and what the scan found about its framework.
final class ScannedApp extends Equatable {
  const ScannedApp({
    required this.id,
    required this.name,
    required this.packageName,
    required this.framework,
    this.frameworkVersion,
  });

  /// The package name is unique on a device.
  final String id;
  final String name;
  final String packageName;
  final Framework framework;

  /// `3.22.2` for Flutter, `0.74` for React Native; `null` for native.
  final String? frameworkVersion;

  bool get isFlutter => framework == Framework.flutter;

  /// First letter, used as the icon placeholder.
  String get initial => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  /// `3.22` out of `3.22.2`: what the "top version" is counted by.
  String? get minorVersion {
    final parts = frameworkVersion?.split('.');
    if (parts == null || parts.length < 2) return frameworkVersion;
    return '${parts[0]}.${parts[1]}';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    packageName,
    framework,
    frameworkVersion,
  ];
}
