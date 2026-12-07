abstract final class StorageKeys {
  /// Bearer token `ApiClient` sends, once a backend needs one.
  static const authToken = 'auth_token';
  static const themeMode = 'theme_mode';
  static const scanPermission = 'scan_permission';
  static const scanResult = 'scan_result';
  static const includeSystemApps = 'scan_include_system_apps';
  static const detectOtherFrameworks = 'scan_detect_other_frameworks';
  static const scanOnLaunch = 'scan_on_launch';
  static const notifyNewFlutterApp = 'notify_new_flutter_app';
  static const notifyVersionUpdates = 'notify_version_updates';
}
