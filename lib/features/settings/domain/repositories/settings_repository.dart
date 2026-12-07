import '../entities/scan_settings.dart';

/// Where the user's settings are kept. Implementations throw
/// `StorageException`s.
abstract interface class SettingsRepository {
  ScanSettings load();

  Future<void> save(ScanSettings settings);
}
