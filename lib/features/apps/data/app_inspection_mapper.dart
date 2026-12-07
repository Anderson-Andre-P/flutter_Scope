import '../domain/entities/app_details.dart';
import '../domain/entities/framework.dart';
import '../domain/entities/insights.dart';
import '../domain/entities/scanned_app.dart';
import 'app_inspection.dart';

/// Turns what a scan kept ([AppInspection]) into what the screens use.
abstract final class AppInspectionMapper {
  static ScannedApp toApp(AppInspection i) => ScannedApp(
    id: i.packageName,
    name: i.name,
    packageName: i.packageName,
    framework: i.framework,
    frameworkVersion: i.flutterMinor == null ? null : '${i.flutterMinor}.x',
  );

  static AppDetails toDetails(AppInspection i) {
    final flutter = i.framework == Framework.flutter;
    final reactNative = i.framework == Framework.reactNative;
    final hermes = i.signals.any(
      (s) => s.found && s.description == 'Hermes engine',
    );
    return AppDetails(
      app: toApp(i),
      headline: flutter ? 'Built with Flutter' : 'Not built with Flutter',
      summary: flutter
          ? [
              if (i.flutterMinor case final v?) 'Flutter $v.x' else 'Flutter',
              if (i.dartVersion case final v?) 'Dart $v',
            ].join(' · ')
          : reactNative
          ? (hermes ? 'React Native · Hermes' : 'React Native')
          : 'Native Android',
      tags: [
        if (flutter) i.debugBuild ? 'Debug · JIT' : 'Release · AOT',
        if (reactNative && hermes) 'Hermes',
      ],
      rows: [
        if (flutter) ...[
          DetailRow(
            'Flutter version',
            i.flutterMinor == null ? 'Unknown' : '${i.flutterMinor}.x',
          ),
          DetailRow('Dart version', i.dartVersion ?? 'Unknown'),
        ],
        DetailRow('App version', _appVersion(i)),
        DetailRow('Target SDK', _targetSdk(i.targetSdk)),
        if (i.abi case final abi?) DetailRow('ABI', abi),
        DetailRow('Installed from', _installer(i.installer)),
      ],
      packages: [
        for (final p in i.packages)
          AppPackage(
            name: p.name,
            description: p.hasNativeCode ? 'Native plugin' : 'Bundles assets',
            version: '',
            hasNativeCode: p.hasNativeCode,
          ),
      ],
      evidence: [
        for (final s in i.signals)
          Evidence(path: s.path, description: s.description, found: s.found),
      ],
    );
  }

  /// Counts over the Flutter apps among [all].
  static Insights toInsights(List<AppInspection> all) {
    final flutter = all.where((i) => i.framework == Framework.flutter);
    final usage = <String, int>{};
    for (final app in flutter) {
      for (final p in app.packages) {
        usage[p.name] = (usage[p.name] ?? 0) + 1;
      }
    }
    final ranked = usage.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });

    final byMinor = <String, int>{};
    var unknown = 0;
    for (final app in flutter) {
      final minor = app.flutterMinor;
      if (minor == null) {
        unknown++;
      } else {
        byMinor[minor] = (byMinor[minor] ?? 0) + 1;
      }
    }
    final minors = byMinor.keys.toList()..sort(_compareVersions);
    final newest = minors.reversed.toList();
    final shown = newest.take(2).toList();
    final older = newest.skip(2).fold(0, (sum, m) => sum + byMinor[m]!);

    return Insights(
      flutterApps: flutter.length,
      totalApps: all.length,
      uniquePackages: usage.length,
      topPackages: [
        for (final e in ranked.take(4))
          PackageUsage(name: e.key, apps: e.value, version: ''),
      ],
      versions: [
        for (final m in shown) VersionCount('$m.x', byMinor[m]!),
        if (older > 0) VersionCount('${newest[2]}.x or older', older),
        if (unknown > 0) VersionCount('Unknown', unknown),
      ],
    );
  }

  static int _compareVersions(String a, String b) {
    final x = a.split('.').map(int.parse).toList();
    final y = b.split('.').map(int.parse).toList();
    for (var i = 0; i < x.length && i < y.length; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return x.length.compareTo(y.length);
  }

  static String _appVersion(AppInspection i) => i.versionName == null
      ? '${i.versionCode}'
      : '${i.versionName} (${i.versionCode})';

  static const _androidNames = {
    23: '6',
    24: '7',
    25: '7.1',
    26: '8',
    27: '8.1',
    28: '9',
    29: '10',
    30: '11',
    31: '12',
    32: '12L',
    33: '13',
    34: '14',
    35: '15',
    36: '16',
  };

  static String _targetSdk(int sdk) => _androidNames[sdk] == null
      ? '$sdk'
      : '$sdk (Android ${_androidNames[sdk]})';

  static const _stores = {
    'com.android.vending': 'Google Play',
    'com.amazon.venezia': 'Amazon Appstore',
    'com.sec.android.app.samsungapps': 'Galaxy Store',
    'com.huawei.appmarket': 'AppGallery',
    'com.xiaomi.mipicks': 'GetApps',
  };

  static String _installer(String? installer) =>
      installer == null ? 'Unknown' : _stores[installer] ?? installer;
}
