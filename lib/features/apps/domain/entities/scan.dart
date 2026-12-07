import 'package:equatable/equatable.dart';

import 'scanned_app.dart';

/// Whether the app may read the list of installed apps.
enum ScanPermission { granted, denied }

/// A snapshot of a running scan.
final class ScanProgress extends Equatable {
  const ScanProgress({
    required this.scanned,
    required this.total,
    required this.current,
    required this.found,
  });

  final int scanned;
  final int total;

  /// Package being checked right now.
  final String current;

  /// Flutter apps found so far.
  final List<ScannedApp> found;

  double get fraction => total == 0 ? 0 : scanned / total;
  int get percent => (fraction * 100).round();
  bool get isDone => scanned >= total;

  @override
  List<Object?> get props => [scanned, total, current, found];
}
