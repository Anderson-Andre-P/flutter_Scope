import 'dart:typed_data';

import 'package:flutter_scope/core/constants/keys/storage_keys.dart';
import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/data/app_classifier.dart';
import 'package:flutter_scope/features/apps/data/app_inspection.dart';
import 'package:flutter_scope/features/apps/data/app_inspection_mapper.dart';
import 'package:flutter_scope/features/apps/data/app_scanner_platform.dart';
import 'package:flutter_scope/features/apps/data/flutter_versions.dart';
import 'package:flutter_scope/features/apps/data/native_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/entities/framework.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _app = InstalledApp(
  packageName: 'com.nu.production',
  label: 'Nubank',
  versionName: '8.12.0',
  versionCode: 81200,
  targetSdk: 34,
  installer: 'com.android.vending',
  isSystem: false,
);

const _flutterRelease = ApkFacts(
  entries: [
    'lib/arm64-v8a/libflutter.so',
    'lib/arm64-v8a/libapp.so',
    'assets/flutter_assets/AssetManifest.bin',
  ],
  flutterAssetCount: 312,
  dartVersion: '3.4.3',
  assetPackages: ['cupertino_icons', 'font_awesome_flutter'],
  plugins: [
    'io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin',
    'io.flutter.plugins.urllauncher.UrlLauncherPlugin',
  ],
  flutterEmbedding: true,
);

const _reactNative = ApkFacts(
  entries: [
    'lib/arm64-v8a/libhermes.so',
    'lib/arm64-v8a/libreactnativejni.so',
    'assets/index.android.bundle',
  ],
);

const _native = ApkFacts(entries: ['lib/arm64-v8a/libsqlite.so']);

class _Platform implements AppScannerPlatform {
  _Platform(this.apps, this.facts, {this.failOn});

  final List<InstalledApp> apps;
  final Map<String, ApkFacts> facts;
  final String? failOn;
  bool? includeSystemAsked;

  @override
  Future<List<InstalledApp>> listApps({required bool includeSystem}) async {
    includeSystemAsked = includeSystem;
    return apps;
  }

  final iconBytes = <String, Uint8List>{};
  Object? iconError;

  @override
  Future<Uint8List?> icon(String packageName) async {
    if (iconError != null) throw iconError!;
    return iconBytes[packageName];
  }

  @override
  Future<ApkFacts> inspect(String packageName) async {
    if (packageName == failOn) throw Exception('unreadable');
    return facts[packageName] ?? const ApkFacts();
  }
}

InstalledApp _installed(String pkg, String label) => InstalledApp(
  packageName: pkg,
  label: label,
  versionCode: 1,
  targetSdk: 34,
  isSystem: false,
);

void main() {
  const classifier = AppClassifier();

  group('flutterMinorForDart', () {
    test('maps the Dart of a stable to its Flutter', () {
      expect(flutterMinorForDart('3.4.3'), '3.22');
      expect(flutterMinorForDart('3.13.2'), '3.47');
      expect(flutterMinorForDart('3.2.0'), '3.16');
    });

    test('an unknown or missing Dart gives no Flutter version', () {
      expect(flutterMinorForDart('3.99.0'), isNull);
      expect(flutterMinorForDart(null), isNull);
      expect(flutterMinorForDart('x'), isNull);
    });
  });

  group('AppClassifier', () {
    test('a release Flutter app', () {
      final i = classifier.classify(_app, _flutterRelease);
      expect(i.framework, Framework.flutter);
      expect(i.dartVersion, '3.4.3');
      expect(i.flutterMinor, '3.22');
      expect(i.debugBuild, isFalse);
      expect(i.abi, 'arm64-v8a');
      expect(i.signals.where((s) => s.found), hasLength(5));
      expect(i.signals.firstWhere((s) => !s.found).path, 'kernel_blob.bin');
    });

    test('packages list the asset packages, then the native plugins', () {
      final i = classifier.classify(_app, _flutterRelease);
      expect(i.packages.map((p) => p.name), [
        'cupertino_icons',
        'font_awesome_flutter',
        'SharedPreferencesPlugin',
        'UrlLauncherPlugin',
      ]);
      expect(i.packages.where((p) => p.hasNativeCode), hasLength(2));
    });

    test('a debug build has a kernel blob and no libapp', () {
      final i = classifier.classify(
        _app,
        const ApkFacts(
          entries: [
            'lib/arm64-v8a/libflutter.so',
            'assets/flutter_assets/kernel_blob.bin',
          ],
          flutterAssetCount: 4,
        ),
      );
      expect(i.framework, Framework.flutter);
      expect(i.debugBuild, isTrue);
      expect(i.flutterMinor, isNull);
    });

    test('flutter_assets alone is enough, an engine alone too', () {
      expect(
        classifier
            .classify(_app, const ApkFacts(flutterAssetCount: 1))
            .framework,
        Framework.flutter,
      );
      expect(
        classifier
            .classify(
              _app,
              const ApkFacts(entries: ['lib/x86_64/libflutter.so']),
            )
            .framework,
        Framework.flutter,
      );
    });

    test('React Native is found by its bundle and runtime', () {
      final i = classifier.classify(_app, _reactNative);
      expect(i.framework, Framework.reactNative);
      expect(i.packages, isEmpty);
      expect(i.signals.where((s) => s.found), hasLength(3));
    });

    test('with other frameworks off, React Native counts as native', () {
      final i = classifier.classify(_app, _reactNative, detectOthers: false);
      expect(i.framework, Framework.native);
    });

    test('Flutter wins over React Native when both are present', () {
      final both = ApkFacts(
        entries: [..._reactNative.entries, ..._flutterRelease.entries],
        flutterAssetCount: 3,
      );
      expect(classifier.classify(_app, both).framework, Framework.flutter);
    });

    test('anything else is native', () {
      expect(classifier.classify(_app, _native).framework, Framework.native);
      expect(
        classifier.classify(_app, const ApkFacts()).framework,
        Framework.native,
      );
    });
  });

  group('AppInspectionMapper', () {
    test('a Flutter app shows its versions and where it came from', () {
      final d = AppInspectionMapper.toDetails(
        classifier.classify(_app, _flutterRelease),
      );
      expect(d.headline, 'Built with Flutter');
      expect(d.summary, 'Flutter 3.22.x · Dart 3.4.3');
      expect(d.tags, ['Release · AOT']);
      final rows = {for (final r in d.rows) r.label: r.value};
      expect(rows['Flutter version'], '3.22.x');
      expect(rows['App version'], '8.12.0 (81200)');
      expect(rows['Target SDK'], '34 (Android 14)');
      expect(rows['Installed from'], 'Google Play');
      expect(d.nativePluginCount, 2);
      expect(d.app.minorVersion, '3.22');
    });

    test('an unknown Dart is said, not guessed', () {
      final d = AppInspectionMapper.toDetails(
        classifier.classify(
          _app,
          const ApkFacts(
            entries: ['lib/arm64-v8a/libflutter.so'],
            dartVersion: '3.99.0',
          ),
        ),
      );
      expect(d.summary, 'Flutter · Dart 3.99.0');
      expect(d.app.frameworkVersion, isNull);
      expect(
        {for (final r in d.rows) r.label: r.value}['Flutter version'],
        'Unknown',
      );
    });

    test('an app that is not Flutter says so', () {
      final d = AppInspectionMapper.toDetails(
        classifier.classify(_app, _reactNative),
      );
      expect(d.headline, 'Not built with Flutter');
      expect(d.summary, 'React Native · Hermes');
      expect(d.packages, isEmpty);
    });

    test('insights count packages and group versions', () {
      InstalledApp app(String p) => _installed(p, p);
      ApkFacts flutter(String dart, List<String> pkgs) => ApkFacts(
        entries: const ['lib/arm64-v8a/libflutter.so'],
        dartVersion: dart,
        assetPackages: pkgs,
      );
      final insights = AppInspectionMapper.toInsights([
        classifier.classify(app('a'), flutter('3.4.1', ['provider', 'dio'])),
        classifier.classify(app('b'), flutter('3.4.3', ['provider'])),
        classifier.classify(app('c'), flutter('3.3.0', ['provider', 'uuid'])),
        classifier.classify(app('d'), flutter('3.2.0', ['dio'])),
        classifier.classify(app('e'), flutter('3.1.0', [])),
        classifier.classify(app('f'), _native),
        classifier.classify(app('g'), flutter('9.9.9', [])),
      ]);
      expect(insights.flutterApps, 6);
      expect(insights.totalApps, 7);
      expect(insights.uniquePackages, 3);
      expect(insights.topPackages.first.name, 'provider');
      expect(insights.topPackages.first.apps, 3);
      expect(insights.versions.map((v) => (v.label, v.apps)), [
        ('3.22.x', 2),
        ('3.19.x', 1),
        ('3.16.x or older', 2),
        ('Unknown', 1),
      ]);
    });

    test('an inspection survives JSON', () {
      final i = classifier.classify(_app, _flutterRelease);
      final back = AppInspection.fromJson(i.toJson());
      expect(back.toJson(), i.toJson());
      expect(back.framework, Framework.flutter);
      expect(back.packages, hasLength(i.packages.length));
    });
  });

  group('NativeAppScanRepository', () {
    late PreferencesStorage prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
    });

    NativeAppScanRepository repo(_Platform p) =>
        NativeAppScanRepository(p, prefs);

    final apps = [
      _app,
      _installed('com.discord', 'Discord'),
      _installed('com.android.chrome', 'Chrome'),
    ];
    final facts = {
      'com.nu.production': _flutterRelease,
      'com.discord': _reactNative,
      'com.android.chrome': _native,
    };

    test('a scan streams progress and keeps the result', () async {
      final r = repo(_Platform(apps, facts));
      expect(await r.apps(), isEmpty);

      final progress = await r.scan().toList();
      expect(progress.map((p) => p.scanned), [1, 2, 3]);
      expect(progress.last.isDone, isTrue);
      expect(progress.last.found.single.name, 'Nubank');

      final kept = await r.apps();
      expect(kept.map((a) => a.framework), [
        Framework.flutter,
        Framework.reactNative,
        Framework.native,
      ]);
      expect(
        (await r.details('com.nu.production')).headline,
        'Built with Flutter',
      );
      expect((await r.insights()).flutterApps, 1);
    });

    test('the kept result is there for a new repository', () async {
      await repo(_Platform(apps, facts)).scan().drain<void>();
      expect(await repo(_Platform(const [], const {})).apps(), hasLength(3));
    });

    test('an unreadable APK counts as native and the scan goes on', () async {
      final r = repo(_Platform(apps, facts, failOn: 'com.discord'));
      await r.scan().drain<void>();
      final kept = await r.apps();
      expect(kept, hasLength(3));
      expect(kept[1].framework, Framework.native);
      expect(kept[0].framework, Framework.flutter);
    });

    test('the settings reach the scan', () async {
      await prefs.setString(StorageKeys.includeSystemApps, 'true');
      await prefs.setString(StorageKeys.detectOtherFrameworks, 'false');
      final p = _Platform(apps, facts);
      final r = repo(p);
      await r.scan().drain<void>();
      expect(p.includeSystemAsked, isTrue);
      expect((await r.apps())[1].framework, Framework.native);
    });

    test('a device with no apps still finishes', () async {
      final progress = await repo(_Platform(const [], const {}))
          .scan()
          .toList();
      expect(progress.single.isDone, isTrue);
      expect(progress.single.total, 0);
    });

    test('a stopped scan keeps the previous result', () async {
      final r = repo(_Platform(apps, facts));
      await r.scan().drain<void>();
      final partial = repo(_Platform([apps.first], facts));
      await partial.scan().first;
      expect(await partial.apps(), hasLength(3));
    });

    test('a result that cannot be read means scan again', () async {
      await prefs.setString(StorageKeys.scanResult, '{not json');
      expect(await repo(_Platform(apps, facts)).apps(), isEmpty);
    });

    test('an icon comes from the platform', () async {
      final p = _Platform(apps, facts)
        ..iconBytes['com.nu.production'] = Uint8List.fromList([9, 8, 7]);
      expect(await repo(p).icon('com.nu.production'), [9, 8, 7]);
      expect(await repo(p).icon('com.discord'), isNull);
    });

    test('an icon the platform cannot draw is simply missing', () async {
      final p = _Platform(apps, facts)..iconError = Exception('no icon');
      expect(await repo(p).icon('com.nu.production'), isNull);
    });

    test('permission is the in-app consent', () async {
      final r = repo(_Platform(apps, facts));
      expect((await r.permission()).name, 'denied');
      await r.requestPermission();
      expect((await r.permission()).name, 'granted');
    });
  });
}
