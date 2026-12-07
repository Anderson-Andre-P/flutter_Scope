import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/app_icons_bloc.dart';
import 'package:flutter_scope/features/apps/data/app_scanner_platform.dart';
import 'package:flutter_scope/features/apps/data/native_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/entities/framework.dart';
import 'package:flutter_scope/features/apps/domain/entities/scanned_app.dart';
import 'package:flutter_scope/features/apps/domain/usecases/get_app_icon.dart';
import 'package:flutter_scope/features/apps/presentation/widgets/app_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump_app.dart';

/// A 1 x 1 transparent PNG, so `Image.memory` has something real to decode.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _Platform implements AppScannerPlatform {
  _Platform(this.icons);

  final Map<String, Uint8List> icons;
  int asked = 0;

  @override
  Future<Uint8List?> icon(String packageName) async {
    asked++;
    return icons[packageName];
  }

  @override
  Future<List<InstalledApp>> listApps({required bool includeSystem}) async =>
      const [];

  @override
  Future<ApkFacts> inspect(String packageName) async => const ApkFacts();
}

const _nubank = ScannedApp(
  id: 'com.nu.production',
  name: 'Nubank',
  packageName: 'com.nu.production',
  framework: Framework.flutter,
  frameworkVersion: '3.22.x',
);

Future<(AppIconsBloc, _Platform)> _bloc(Map<String, Uint8List> icons) async {
  SharedPreferences.setMockInitialValues({});
  final platform = _Platform(icons);
  final repo = NativeAppScanRepository(
    platform,
    SharedPreferencesStorage(await SharedPreferences.getInstance()),
  );
  return (AppIconsBloc(GetAppIcon(repo)), platform);
}

Widget _tile(AppIconsBloc bloc, {VoidCallback? onTap}) => BlocProvider.value(
  value: bloc,
  child: AppTile(app: _nubank, onTap: onTap ?? () {}),
);

void main() {
  testBothThemes(
    'the first letter shows until the icon arrives, then the icon',
    (t, dark) async {
      final (bloc, _) = await _bloc({
        'com.nu.production': Uint8List.fromList(_png),
      });
      await pumpApp(t, _tile(bloc), dark: dark);

      // Before the platform answers: the letter, no image.
      expect(find.text('N'), findsOneWidget);
      expect(find.byType(Image), findsNothing);

      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('N'), findsNothing);
      expect(find.text('Nubank'), findsOneWidget);
    },
  );

  testBothThemes('an app without an icon keeps its first letter', (
    t,
    dark,
  ) async {
    final (bloc, platform) = await _bloc({});
    await pumpApp(t, _tile(bloc), dark: dark);
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();

    expect(platform.asked, 1);
    expect(find.byType(Image), findsNothing);
    expect(find.text('N'), findsOneWidget);
  });

  testWidgets('the icon is the size of the placeholder it replaces', (t) async {
    final (bloc, _) = await _bloc({
      'com.nu.production': Uint8List.fromList(_png),
    });
    await pumpApp(t, _tile(bloc));
    final letterSize = t.getSize(find.byType(AppInitial));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();
    expect(t.getSize(find.byType(Image)), letterSize);
  });

  testWidgets('the icon does not get in the way of tapping the tile', (
    t,
  ) async {
    final (bloc, _) = await _bloc({
      'com.nu.production': Uint8List.fromList(_png),
    });
    var taps = 0;
    await pumpApp(t, _tile(bloc, onTap: () => taps++));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();
    await t.tap(find.byType(Image));
    expect(taps, 1);
  });

  testWidgets('the same app on two screens asks for its icon once', (t) async {
    final (bloc, platform) = await _bloc({
      'com.nu.production': Uint8List.fromList(_png),
    });
    await pumpApp(
      t,
      BlocProvider.value(
        value: bloc,
        child: Column(
          children: [
            AppTile(app: _nubank, onTap: () {}),
            AppTile(app: _nubank, onTap: () {}),
          ],
        ),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();
    expect(platform.asked, 1);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('a tile reused for another app asks for that app\'s icon', (
    t,
  ) async {
    // Changing the filter or the search reuses the widget at the same list
    // position for a different app; its icon must follow the app.
    final (bloc, platform) = await _bloc({
      'com.nu.production': Uint8List.fromList(_png),
      'com.other': Uint8List.fromList(_png),
    });
    const other = ScannedApp(
      id: 'com.other',
      name: 'Other',
      packageName: 'com.other',
      framework: Framework.native,
    );
    Widget list(ScannedApp app) => BlocProvider.value(
      value: bloc,
      child: AppTile(app: app, onTap: () {}),
    );

    await pumpApp(t, list(_nubank));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();
    expect(platform.asked, 1);

    await pumpApp(t, list(other));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await t.pump();

    expect(platform.asked, 2);
    expect(
      bloc.state.icons.keys,
      containsAll(['com.nu.production', 'com.other']),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('O'), findsNothing);
  });

  testWidgets('going back to an app does not ask for its icon again', (
    t,
  ) async {
    final (bloc, platform) = await _bloc({
      'com.nu.production': Uint8List.fromList(_png),
    });
    const other = ScannedApp(
      id: 'com.other',
      name: 'Other',
      packageName: 'com.other',
      framework: Framework.native,
    );
    Widget list(ScannedApp app) => BlocProvider.value(
      value: bloc,
      child: AppTile(app: app, onTap: () {}),
    );
    for (final app in [_nubank, other, _nubank]) {
      await pumpApp(t, list(app));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
    }
    expect(platform.asked, 2);
  });
}
