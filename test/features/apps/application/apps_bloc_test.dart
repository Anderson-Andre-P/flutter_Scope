import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/apps_bloc.dart';
import 'package:flutter_scope/features/apps/data/fake_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_apps.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/request_permission.dart';
import 'package:flutter_scope/features/apps/domain/usecases/scan_apps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppsBloc> _bloc() async {
  SharedPreferences.setMockInitialValues({});
  final repo = FakeAppScanRepository(
    SharedPreferencesStorage(await SharedPreferences.getInstance()),
    latency: Duration.zero,
    stepDelay: Duration.zero,
  );
  return AppsBloc(
    GetPermission(repo),
    RequestPermission(repo),
    GetApps(repo),
    ScanApps(repo),
  );
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  test('without permission it asks for it', () async {
    final bloc = await _bloc()
      ..add(const AppsStarted());
    await _settle();
    expect(bloc.state.status, AppsStatus.permissionNeeded);
  });

  test('allowing access loads the apps, Flutter filter first', () async {
    final bloc = await _bloc()
      ..add(const AppsPermissionRequested());
    await _settle();
    expect(bloc.state.status, AppsStatus.ready);
    expect(bloc.state.filter, AppFilter.flutter);
    expect(bloc.state.visible, hasLength(12));
    expect(bloc.state.total, 87);
    expect(bloc.state.topVersion, (version: '3.22', apps: 5));
  });

  test('Not now leaves the screen without apps', () async {
    final bloc = await _bloc()
      ..add(const AppsPermissionDeclined());
    await _settle();
    expect(bloc.state.status, AppsStatus.declined);
  });

  test('filters and search narrow the list', () async {
    final bloc = await _bloc()
      ..add(const AppsPermissionRequested());
    await _settle();
    bloc.add(const AppsFilterChanged(AppFilter.all));
    await _settle();
    expect(bloc.state.visible, hasLength(87));
    bloc.add(const AppsFilterChanged(AppFilter.other));
    await _settle();
    expect(bloc.state.visible, hasLength(75));
    bloc.add(const AppsQueryChanged('discord'));
    await _settle();
    expect(bloc.state.visible.single.name, 'Discord');
  });

  test('a stored permission skips the prompt on the next start', () async {
    final first = await _bloc()
      ..add(const AppsPermissionRequested());
    await _settle();
    await first.close();
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeAppScanRepository(
      SharedPreferencesStorage(prefs),
      latency: Duration.zero,
    );
    final second = AppsBloc(
      GetPermission(repo),
      RequestPermission(repo),
      GetApps(repo),
      ScanApps(repo),
    )..add(const AppsStarted());
    await _settle();
    expect(second.state.status, AppsStatus.ready);
  });
}
