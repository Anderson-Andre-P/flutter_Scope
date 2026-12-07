import 'dart:io' show Platform;

import 'package:get_it/get_it.dart';

import '../../core/storage/prefs/preferences_storage.dart';
import 'application/app_detail_bloc.dart';
import 'application/app_icons_bloc.dart';
import 'application/apps_bloc.dart';
import 'application/export_bloc.dart';
import 'application/insights_bloc.dart';
import 'application/scan_bloc.dart';
import 'data/app_scanner_platform.dart';
import 'data/fake_app_scan_repository.dart';
import 'data/native_app_scan_repository.dart';
import 'domain/repositories/app_scan_repository.dart';
import 'domain/usecases/export_apps.dart';
import 'domain/usecases/get_app_details.dart';
import 'domain/usecases/get_app_icon.dart';
import 'domain/usecases/get_apps.dart';
import 'domain/usecases/get_insights.dart';
import 'domain/usecases/get_permission.dart';
import 'domain/usecases/request_permission.dart';
import 'domain/usecases/scan_apps.dart';

/// Registers the apps feature. [native] picks the repository that reads the
/// real installed apps; only Android can do that, so everywhere else (and in
/// tests) a fake device is scanned.
void registerAppsFeature(GetIt sl, {bool? native}) {
  final useNative = native ?? Platform.isAndroid;
  sl
    ..registerLazySingleton<AppScanRepository>(
      () => useNative
          ? NativeAppScanRepository(
              const MethodChannelAppScanner(),
              sl<PreferencesStorage>(),
            )
          : FakeAppScanRepository(sl<PreferencesStorage>()),
    )
    ..registerLazySingleton(() => GetPermission(sl()))
    ..registerLazySingleton(() => RequestPermission(sl()))
    ..registerLazySingleton(() => GetApps(sl()))
    ..registerLazySingleton(() => ScanApps(sl()))
    ..registerLazySingleton(() => GetAppDetails(sl()))
    ..registerLazySingleton(() => GetAppIcon(sl()))
    ..registerLazySingleton(() => GetInsights(sl()))
    ..registerLazySingleton(() => const ExportApps())
    ..registerFactory(() => AppsBloc(sl(), sl(), sl(), sl()))
    // One for the whole app: the icons stay loaded as screens come and go.
    ..registerLazySingleton(() => AppIconsBloc(sl()))
    ..registerFactory(() => ScanBloc(sl()))
    ..registerFactory(() => AppDetailBloc(sl()))
    ..registerFactory(() => InsightsBloc(sl()))
    ..registerFactory(() => ExportBloc(sl(), sl(), sl()));
}
