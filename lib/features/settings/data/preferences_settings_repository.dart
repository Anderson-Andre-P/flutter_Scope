import '../../../core/constants/keys/storage_keys.dart';
import '../../../core/storage/prefs/preferences_storage.dart';
import '../domain/entities/scan_settings.dart';
import '../domain/repositories/settings_repository.dart';

/// Keeps the settings as `true` / `false` strings in preferences; a missing
/// key falls back to the default of [ScanSettings].
class PreferencesSettingsRepository implements SettingsRepository {
  const PreferencesSettingsRepository(this._prefs);

  final PreferencesStorage _prefs;

  @override
  ScanSettings load() {
    const defaults = ScanSettings();
    bool read(String key, bool fallback) => switch (_prefs.getString(key)) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    return ScanSettings(
      includeSystemApps: read(
        StorageKeys.includeSystemApps,
        defaults.includeSystemApps,
      ),
      detectOtherFrameworks: read(
        StorageKeys.detectOtherFrameworks,
        defaults.detectOtherFrameworks,
      ),
      scanOnLaunch: read(StorageKeys.scanOnLaunch, defaults.scanOnLaunch),
      notifyNewFlutterApp: read(
        StorageKeys.notifyNewFlutterApp,
        defaults.notifyNewFlutterApp,
      ),
      notifyVersionUpdates: read(
        StorageKeys.notifyVersionUpdates,
        defaults.notifyVersionUpdates,
      ),
    );
  }

  @override
  Future<void> save(ScanSettings settings) async {
    await _prefs.setString(
      StorageKeys.includeSystemApps,
      '${settings.includeSystemApps}',
    );
    await _prefs.setString(
      StorageKeys.detectOtherFrameworks,
      '${settings.detectOtherFrameworks}',
    );
    await _prefs.setString(
      StorageKeys.scanOnLaunch,
      '${settings.scanOnLaunch}',
    );
    await _prefs.setString(
      StorageKeys.notifyNewFlutterApp,
      '${settings.notifyNewFlutterApp}',
    );
    await _prefs.setString(
      StorageKeys.notifyVersionUpdates,
      '${settings.notifyVersionUpdates}',
    );
  }
}
