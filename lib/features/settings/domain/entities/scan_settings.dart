import 'package:equatable/equatable.dart';

/// The user's scanning and notification choices.
final class ScanSettings extends Equatable {
  const ScanSettings({
    this.includeSystemApps = false,
    this.detectOtherFrameworks = true,
    this.scanOnLaunch = true,
    this.notifyNewFlutterApp = false,
    this.notifyVersionUpdates = false,
  });

  final bool includeSystemApps;
  final bool detectOtherFrameworks;
  final bool scanOnLaunch;
  final bool notifyNewFlutterApp;
  final bool notifyVersionUpdates;

  ScanSettings copyWith({
    bool? includeSystemApps,
    bool? detectOtherFrameworks,
    bool? scanOnLaunch,
    bool? notifyNewFlutterApp,
    bool? notifyVersionUpdates,
  }) => ScanSettings(
    includeSystemApps: includeSystemApps ?? this.includeSystemApps,
    detectOtherFrameworks: detectOtherFrameworks ?? this.detectOtherFrameworks,
    scanOnLaunch: scanOnLaunch ?? this.scanOnLaunch,
    notifyNewFlutterApp: notifyNewFlutterApp ?? this.notifyNewFlutterApp,
    notifyVersionUpdates: notifyVersionUpdates ?? this.notifyVersionUpdates,
  );

  @override
  List<Object?> get props => [
    includeSystemApps,
    detectOtherFrameworks,
    scanOnLaunch,
    notifyNewFlutterApp,
    notifyVersionUpdates,
  ];
}
