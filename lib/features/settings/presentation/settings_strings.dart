/// User-facing copy of the settings feature. English, as in the design.
abstract final class SettingsStrings {
  static const title = 'Settings';

  static const scanning = 'Scanning';
  static const includeSystem = 'Include system apps';
  static const includeSystemHint = 'Also scan pre-installed apps';
  static const detectOthers = 'Detect other frameworks';
  static const detectOthersHint = 'React Native, Kotlin Multiplatform and more';
  static const scanOnLaunch = 'Scan on launch';
  static const scanOnLaunchHint = 'Refresh the list when you open the app';

  static const appearance = 'Appearance';
  static const themeSystem = 'System';
  static const themeDark = 'Dark';
  static const themeLight = 'Light';

  static const notifications = 'Notifications';
  static const newFlutterApp = 'New Flutter app installed';
  static const newFlutterAppHint = 'Tell me when a new Flutter app appears';
  static const versionUpdates = 'Flutter version updates';
  static const versionUpdatesHint = 'When an app moves to a newer Flutter';

  static String footer(String version) =>
      'Apps are analyzed on-device and never uploaded. '
      'Flutter Scope $version.';
}
