import '../domain/entities/framework.dart';
import 'app_inspection.dart';
import 'app_scanner_platform.dart';
import 'flutter_versions.dart';

/// Decides what an app was built with from what its APK contains. Pure, so
/// every rule is unit-tested without a device.
class AppClassifier {
  const AppClassifier();

  static const _libFlutter = 'libflutter.so';
  static const _libApp = 'libapp.so';
  static const _manifest = 'assets/flutter_assets/AssetManifest.bin';
  static const _kernelBlob = 'assets/flutter_assets/kernel_blob.bin';
  static const _rnBundle = 'assets/index.android.bundle';
  static const _hermes = 'libhermes.so';
  static const _rnJni = 'libreactnativejni.so';

  /// [detectOthers] off leaves anything that is not Flutter as native.
  AppInspection classify(
    InstalledApp app,
    ApkFacts facts, {
    bool detectOthers = true,
  }) {
    final hasLib = _hasLib(facts, _libFlutter);
    final hasAssets = facts.flutterAssetCount > 0;
    final framework = hasLib || hasAssets
        ? Framework.flutter
        : detectOthers && _isReactNative(facts)
        ? Framework.reactNative
        : Framework.native;
    final isFlutter = framework == Framework.flutter;
    final debug =
        isFlutter && (_has(facts, _kernelBlob) || !_hasLib(facts, _libApp));

    return AppInspection(
      packageName: app.packageName,
      name: app.label,
      framework: framework,
      versionName: app.versionName,
      versionCode: app.versionCode,
      targetSdk: app.targetSdk,
      installer: app.installer,
      abi: _abi(facts),
      dartVersion: isFlutter ? facts.dartVersion : null,
      flutterMinor: isFlutter ? flutterMinorForDart(facts.dartVersion) : null,
      debugBuild: debug,
      packages: isFlutter ? _packages(facts) : const [],
      signals: switch (framework) {
        Framework.flutter => _flutterSignals(facts),
        Framework.reactNative => _reactNativeSignals(facts),
        Framework.native => _nativeSignals(facts),
      },
    );
  }

  bool _isReactNative(ApkFacts f) =>
      _has(f, _rnBundle) || _hasLib(f, _hermes) || _hasLib(f, _rnJni);

  bool _has(ApkFacts f, String entry) => f.entries.contains(entry);

  bool _hasLib(ApkFacts f, String lib) =>
      f.entries.any((e) => e.startsWith('lib/') && e.endsWith('/$lib'));

  String? _libPath(ApkFacts f, String lib) => f.entries
      .where((e) => e.startsWith('lib/') && e.endsWith('/$lib'))
      .firstOrNull;

  /// The ABI of the native libraries, e.g. `arm64-v8a`.
  String? _abi(ApkFacts f) {
    for (final e in f.entries) {
      final parts = e.split('/');
      if (parts.length == 3 && parts[0] == 'lib') return parts[1];
    }
    return null;
  }

  /// Packages that bundle assets, then the plugin classes (native code).
  List<InspectedPackage> _packages(ApkFacts f) {
    final plugins = {for (final cls in f.plugins) cls.split('.').last}.toList()
      ..sort();
    return [
      for (final name in f.assetPackages)
        InspectedPackage(name: name, hasNativeCode: false),
      for (final name in plugins)
        InspectedPackage(name: name, hasNativeCode: true),
    ];
  }

  InspectedSignal _signal(String path, String description, bool found) =>
      InspectedSignal(path: path, description: description, found: found);

  List<InspectedSignal> _flutterSignals(ApkFacts f) => [
    _signal(
      _libPath(f, _libFlutter) ?? 'lib/<abi>/$_libFlutter',
      'Flutter engine',
      _hasLib(f, _libFlutter),
    ),
    _signal(
      _libPath(f, _libApp) ?? 'lib/<abi>/$_libApp',
      'Dart AOT snapshot',
      _hasLib(f, _libApp),
    ),
    _signal(
      'assets/flutter_assets/',
      f.flutterAssetCount > 0
          ? 'Bundled assets · ${f.flutterAssetCount} files'
          : 'Bundled assets',
      f.flutterAssetCount > 0,
    ),
    _signal('AssetManifest.bin', 'Asset manifest', _has(f, _manifest)),
    _signal(
      'io.flutter.embedding.android',
      'Flutter embedding in manifest',
      f.flutterEmbedding,
    ),
    _signal(
      'kernel_blob.bin',
      'Only present in debug builds',
      _has(f, _kernelBlob),
    ),
  ];

  List<InspectedSignal> _reactNativeSignals(ApkFacts f) => [
    _signal(_rnBundle, 'JavaScript bundle', _has(f, _rnBundle)),
    _signal(
      _libPath(f, _hermes) ?? 'lib/<abi>/$_hermes',
      'Hermes engine',
      _hasLib(f, _hermes),
    ),
    _signal(
      _libPath(f, _rnJni) ?? 'lib/<abi>/$_rnJni',
      'React Native runtime',
      _hasLib(f, _rnJni),
    ),
    _signal('lib/<abi>/$_libFlutter', 'Flutter engine', false),
    _signal('lib/<abi>/$_libApp', 'Dart AOT snapshot', false),
  ];

  List<InspectedSignal> _nativeSignals(ApkFacts f) => [
    _signal('lib/<abi>/$_libFlutter', 'Flutter engine', false),
    _signal('lib/<abi>/$_libApp', 'Dart AOT snapshot', false),
  ];
}
