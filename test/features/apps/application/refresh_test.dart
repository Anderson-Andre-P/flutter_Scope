import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/apps_bloc.dart';
import 'package:flutter_scope/features/apps/application/insights_bloc.dart';
import 'package:flutter_scope/features/apps/data/app_scanner_platform.dart';
import 'package:flutter_scope/features/apps/data/native_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_apps.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_insights.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/request_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/scan_apps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A device whose apps can change between scans, and whose scan can fail.
class _Device implements AppScannerPlatform {
  List<InstalledApp> apps = [_installed('com.a', 'Alpha')];
  bool failing = false;
  int listCalls = 0;

  @override
  Future<List<InstalledApp>> listApps({required bool includeSystem}) async {
    listCalls++;
    if (failing) throw Exception('package manager is gone');
    return apps;
  }

  @override
  Future<Uint8List?> icon(String packageName) async => null;

  @override
  Future<ApkFacts> inspect(String packageName) async => const ApkFacts(
    entries: ['lib/arm64-v8a/libflutter.so'],
    dartVersion: '3.4.3',
  );
}

InstalledApp _installed(String pkg, String label) => InstalledApp(
  packageName: pkg,
  label: label,
  versionCode: 1,
  targetSdk: 34,
  isSystem: false,
);

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _Device device;
  late NativeAppScanRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'scan_permission': 'granted'});
    device = _Device();
    repo = NativeAppScanRepository(
      device,
      SharedPreferencesStorage(await SharedPreferences.getInstance()),
    );
  });

  Future<AppsBloc> readyBloc() async {
    // The list the user already has: one scan, then the tab opens.
    await repo.scan().drain<void>();
    final bloc = AppsBloc(
      GetPermission(repo),
      RequestPermission(repo),
      GetApps(repo),
      ScanApps(repo),
    )..add(const AppsStarted());
    await _settle();
    return bloc;
  }

  group('AppsBloc pull to refresh', () {
    test('a rescan brings in an app installed since the last one', () async {
      final bloc = await readyBloc();
      expect(bloc.state.apps.map((a) => a.name), ['Alpha']);

      device.apps = [_installed('com.a', 'Alpha'), _installed('com.b', 'Beta')];
      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future;

      expect(bloc.state.apps.map((a) => a.name), ['Alpha', 'Beta']);
      expect(bloc.state.refreshing, isFalse);
      expect(bloc.state.refreshFailed, isFalse);
    });

    test('a rescan also drops an app that was uninstalled', () async {
      final bloc = await readyBloc();
      device.apps = const [];
      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future;
      expect(bloc.state.apps, isEmpty);
    });

    test('it shows the refresh as running, then as over', () async {
      final bloc = await readyBloc();
      final seen = <bool>[];
      final sub = bloc.stream.listen((s) => seen.add(s.refreshing));
      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future;
      await sub.cancel();
      expect(seen.first, isTrue);
      expect(seen.last, isFalse);
    });

    test('a failed scan keeps the list and says it failed', () async {
      final bloc = await readyBloc();
      device.failing = true;
      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future;

      expect(bloc.state.apps.map((a) => a.name), ['Alpha']);
      expect(bloc.state.refreshFailed, isTrue);
      expect(bloc.state.refreshing, isFalse);
    });

    test('a later success clears the failure', () async {
      final bloc = await readyBloc();
      device.failing = true;
      final failed = Completer<void>();
      bloc.add(AppsRescanRequested(failed));
      await failed.future;

      device.failing = false;
      final ok = Completer<void>();
      bloc.add(AppsRescanRequested(ok));
      await ok.future;
      expect(bloc.state.refreshFailed, isFalse);
    });

    test('the refresh always ends, even with nothing to refresh', () async {
      // Not ready: still asking for permission.
      SharedPreferences.setMockInitialValues({});
      final fresh = NativeAppScanRepository(
        device,
        SharedPreferencesStorage(await SharedPreferences.getInstance()),
      );
      final bloc = AppsBloc(
        GetPermission(fresh),
        RequestPermission(fresh),
        GetApps(fresh),
        ScanApps(fresh),
      )..add(const AppsStarted());
      await _settle();
      expect(bloc.state.status, AppsStatus.permissionNeeded);

      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future.timeout(const Duration(seconds: 2));
      expect(device.listCalls, 0);
    });

    test('a filter chosen before the refresh is kept', () async {
      final bloc = await readyBloc();
      bloc.add(const AppsFilterChanged(AppFilter.all));
      bloc.add(const AppsQueryChanged('alp'));
      final done = Completer<void>();
      bloc.add(AppsRescanRequested(done));
      await done.future;
      expect(bloc.state.filter, AppFilter.all);
      expect(bloc.state.query, 'alp');
    });
  });

  group('InsightsBloc refresh', () {
    Future<InsightsBloc> loaded() async {
      await repo.scan().drain<void>();
      final bloc = InsightsBloc(GetInsights(repo))
        ..add(const InsightsStarted());
      await _settle();
      return bloc;
    }

    test('it picks up a new scan without going back to loading', () async {
      final bloc = await loaded();
      expect(bloc.state.insights?.flutterApps, 1);

      device.apps = [_installed('com.a', 'Alpha'), _installed('com.b', 'Beta')];
      await repo.scan().drain<void>();
      final statuses = <InsightsStatus>[];
      final sub = bloc.stream.listen((s) => statuses.add(s.status));
      final done = Completer<void>();
      bloc.add(InsightsRefreshed(done));
      await done.future;
      await sub.cancel();

      expect(bloc.state.insights?.flutterApps, 2);
      expect(statuses, isNot(contains(InsightsStatus.loading)));
    });

    test('the refresh ends even when nothing changed', () async {
      final bloc = await loaded();
      final done = Completer<void>();
      bloc.add(InsightsRefreshed(done));
      await done.future.timeout(const Duration(seconds: 2));
      expect(bloc.state.insights?.flutterApps, 1);
    });
  });
}
