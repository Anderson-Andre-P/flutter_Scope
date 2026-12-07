import 'dart:typed_data';

import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/app_icons_bloc.dart';
import 'package:flutter_scope/features/apps/data/app_scanner_platform.dart';
import 'package:flutter_scope/features/apps/data/native_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_app_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Platform implements AppScannerPlatform {
  final icons = <String, Uint8List>{
    'com.a': Uint8List.fromList([1, 2, 3]),
    'com.b': Uint8List.fromList([4, 5]),
  };
  final asked = <String>[];
  Object? error;

  @override
  Future<Uint8List?> icon(String packageName) async {
    asked.add(packageName);
    if (error != null) throw error!;
    return icons[packageName];
  }

  @override
  Future<List<InstalledApp>> listApps({required bool includeSystem}) async =>
      const [];

  @override
  Future<ApkFacts> inspect(String packageName) async => const ApkFacts();
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _Platform platform;
  late AppIconsBloc bloc;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    platform = _Platform();
    final repo = NativeAppScanRepository(
      platform,
      SharedPreferencesStorage(await SharedPreferences.getInstance()),
    );
    bloc = AppIconsBloc(GetAppIcon(repo));
  });

  test('an icon asked for is loaded and kept', () async {
    bloc.add(const AppIconRequested('com.a'));
    await _settle();
    expect(bloc.state.icons['com.a'], [1, 2, 3]);
    expect(bloc.state.missing, isEmpty);
  });

  test('asking again does not ask the platform again', () async {
    bloc
      ..add(const AppIconRequested('com.a'))
      ..add(const AppIconRequested('com.a'))
      ..add(const AppIconRequested('com.a'));
    await _settle();
    bloc.add(const AppIconRequested('com.a'));
    await _settle();
    expect(platform.asked, ['com.a']);
  });

  test('several tiles at once each get their own icon', () async {
    bloc
      ..add(const AppIconRequested('com.a'))
      ..add(const AppIconRequested('com.b'));
    await _settle();
    expect(bloc.state.icons.keys, containsAll(['com.a', 'com.b']));
    expect(bloc.state.icons['com.b'], [4, 5]);
  });

  test('an app with no icon is remembered as missing, not retried', () async {
    bloc.add(const AppIconRequested('com.none'));
    await _settle();
    bloc.add(const AppIconRequested('com.none'));
    await _settle();
    expect(bloc.state.icons, isEmpty);
    expect(bloc.state.missing, {'com.none'});
    expect(platform.asked, ['com.none']);
  });

  test('a platform error is just a missing icon', () async {
    platform.error = Exception('no such package');
    bloc.add(const AppIconRequested('com.a'));
    await _settle();
    expect(bloc.state.icons, isEmpty);
    expect(bloc.state.missing, {'com.a'});
  });

  test('every load announces itself, so a tile can pick its icon up', () async {
    final versions = <int>[];
    final sub = bloc.stream.listen((s) => versions.add(s.version));
    bloc
      ..add(const AppIconRequested('com.a'))
      ..add(const AppIconRequested('com.b'));
    await _settle();
    await sub.cancel();
    expect(versions, [1, 2]);
  });
}
