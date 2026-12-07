import 'package:get_it/get_it.dart';

import '../../core/storage/prefs/preferences_storage.dart';
import 'application/app_detail_bloc.dart';
import 'application/apps_bloc.dart';
import 'application/export_bloc.dart';
import 'application/insights_bloc.dart';
import 'application/scan_bloc.dart';
import 'data/fake_app_scan_repository.dart';
import 'domain/repositories/app_scan_repository.dart';
import 'domain/usecases/export_apps.dart';
import 'domain/usecases/get_app_details.dart';
import 'domain/usecases/get_apps.dart';
import 'domain/usecases/get_insights.dart';
import 'domain/usecases/get_permission.dart';
import 'domain/usecases/request_permission.dart';
import 'domain/usecases/scan_apps.dart';

/// Registers the apps feature. To detect real apps, register another
/// [AppScanRepository] here — nothing else changes.
void registerAppsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<AppScanRepository>(
      () => FakeAppScanRepository(sl<PreferencesStorage>()),
    )
    ..registerLazySingleton(() => GetPermission(sl()))
    ..registerLazySingleton(() => RequestPermission(sl()))
    ..registerLazySingleton(() => GetApps(sl()))
    ..registerLazySingleton(() => ScanApps(sl()))
    ..registerLazySingleton(() => GetAppDetails(sl()))
    ..registerLazySingleton(() => GetInsights(sl()))
    ..registerLazySingleton(() => const ExportApps())
    ..registerFactory(() => AppsBloc(sl(), sl(), sl()))
    ..registerFactory(() => ScanBloc(sl()))
    ..registerFactory(() => AppDetailBloc(sl()))
    ..registerFactory(() => InsightsBloc(sl()))
    ..registerFactory(() => ExportBloc(sl(), sl()));
}
