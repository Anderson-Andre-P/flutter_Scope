import 'package:get_it/get_it.dart';

import '../../core/storage/prefs/preferences_storage.dart';
import 'application/settings_bloc.dart';
import 'data/preferences_settings_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/get_scan_settings.dart';
import 'domain/usecases/save_scan_settings.dart';

void registerSettingsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SettingsRepository>(
      () => PreferencesSettingsRepository(sl<PreferencesStorage>()),
    )
    ..registerLazySingleton(() => GetScanSettings(sl()))
    ..registerLazySingleton(() => SaveScanSettings(sl()))
    ..registerFactory(() => SettingsBloc(sl(), sl()));
}
