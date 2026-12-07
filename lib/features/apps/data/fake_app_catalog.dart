import '../domain/entities/app_details.dart';
import '../domain/entities/framework.dart';
import '../domain/entities/insights.dart';
import '../domain/entities/scanned_app.dart';

/// The fixed device the fake repository pretends to scan: 87 apps, of which
/// 12 are Flutter, 9 React Native and 66 native.
abstract final class FakeAppCatalog {
  static const _flutter = <(String, String, String)>[
    ('Google Pay', 'com.google.android.apps.nbu.paisa.user', '3.19.6'),
    ('Nubank', 'com.nu.production', '3.22.2'),
    ('Google Ads', 'com.google.android.apps.adwords', '3.22.2'),
    ('My BMW', 'de.bmw.connected.mobile20.row', '3.16.9'),
    ('Rapido', 'com.rapido.passenger', '3.13.9'),
    ('Hamilton', 'com.hamilton.musical', '3.22.0'),
    ('Reflectly', 'com.reflectly.app', '3.22.1'),
    ('Alibaba', 'com.alibaba.intl.android.apps.poseidon', '3.22.0'),
    ('Philips Hue', 'com.philips.lighting.hue2', '3.19.0'),
    ('eBay Motors', 'com.ebay.motors', '3.19.5'),
    ('Groupon', 'com.groupon', '3.19.2'),
    ('Toyota', 'com.toyota.oneapp', '3.16.0'),
  ];

  static const _reactNative = <(String, String, String)>[
    ('Discord', 'com.discord', '0.74'),
    ('Skype', 'com.skype.raider', '0.72'),
    ('Shopify', 'com.shopify.mobile', '0.73'),
    ('Bloomberg', 'com.bloomberg.android.plus', '0.71'),
    ('Coinbase', 'com.coinbase.android', '0.72'),
    ('Tesla', 'com.teslamotors.tesla', '0.70'),
    ('Walmart', 'com.walmart.android', '0.72'),
    ('Office', 'com.microsoft.office.officehubrow', '0.73'),
    ('Mercado Livre', 'com.mercadolibre', '0.72'),
  ];

  static const _native = <(String, String)>[
    ('Chrome', 'com.android.chrome'),
    ('Maps', 'com.google.android.apps.maps'),
    ('Gmail', 'com.google.android.gm'),
    ('YouTube', 'com.google.android.youtube'),
    ('Photos', 'com.google.android.apps.photos'),
    ('Drive', 'com.google.android.apps.docs'),
    ('Play Store', 'com.android.vending'),
    ('Calendar', 'com.google.android.calendar'),
    ('Keep', 'com.google.android.keep'),
    ('Translate', 'com.google.android.apps.translate'),
    ('Phone', 'com.google.android.dialer'),
    ('Messages', 'com.google.android.apps.messaging'),
    ('Contacts', 'com.google.android.contacts'),
    ('Clock', 'com.google.android.deskclock'),
    ('Calculator', 'com.google.android.calculator'),
    ('Camera', 'com.google.android.GoogleCamera'),
    ('Files', 'com.google.android.apps.nbu.files'),
    ('Settings', 'com.android.settings'),
    ('WhatsApp', 'com.whatsapp'),
    ('Telegram', 'org.telegram.messenger'),
    ('Instagram', 'com.instagram.android'),
    ('Facebook', 'com.facebook.katana'),
    ('Messenger', 'com.facebook.orca'),
    ('Spotify', 'com.spotify.music'),
    ('Netflix', 'com.netflix.mediaclient'),
    ('Uber', 'com.ubercab'),
    ('Waze', 'com.waze'),
    ('Amazon', 'com.amazon.mShop.android.shopping'),
    ('Outlook', 'com.microsoft.office.outlook'),
    ('Teams', 'com.microsoft.teams'),
    ('Zoom', 'us.zoom.videomeetings'),
    ('Slack', 'com.Slack'),
    ('LinkedIn', 'com.linkedin.android'),
    ('X', 'com.twitter.android'),
    ('TikTok', 'com.zhiliaoapp.musically'),
    ('Snapchat', 'com.snapchat.android'),
    ('Pinterest', 'com.pinterest'),
    ('Reddit', 'com.reddit.frontpage'),
    ('Shazam', 'com.shazam.android'),
    ('Dropbox', 'com.dropbox.android'),
    ('OneDrive', 'com.microsoft.skydrive'),
    ('Evernote', 'com.evernote'),
    ('Notion', 'notion.id'),
    ('Banco do Brasil', 'br.com.bb.android'),
    ('Itaú', 'com.itau'),
    ('Bradesco', 'com.bradesco'),
    ('iFood', 'br.com.brainweb.ifood'),
    ('Shopee', 'com.shopee.br'),
    ('Magalu', 'com.luizalabs.mlapp'),
    ('Americanas', 'com.b2w.americanas'),
    ('Tinder', 'com.tinder'),
    ('Strava', 'com.strava'),
    ('Duolingo', 'com.duolingo'),
    ('Authenticator', 'com.google.android.apps.authenticator2'),
    ('Wallet', 'com.google.android.apps.walletnfcrel'),
    ('Assistant', 'com.google.android.apps.googleassistant'),
    ('Docs', 'com.google.android.apps.docs.editors.docs'),
    ('Sheets', 'com.google.android.apps.docs.editors.sheets'),
    ('Slides', 'com.google.android.apps.docs.editors.slides'),
    ('Meet', 'com.google.android.apps.tachyon'),
    ('Podcasts', 'com.google.android.apps.podcasts'),
    ('Fit', 'com.google.android.apps.fitness'),
    ('Lens', 'com.google.ar.lens'),
    ('Home', 'com.google.android.apps.chromecast.app'),
    ('Pixel Tips', 'com.google.android.apps.tips'),
    ('Gboard', 'com.google.android.inputmethod.latin'),
  ];

  /// Every installed app: the first rows are the ones the design shows.
  static final List<ScannedApp> apps = _build();

  static List<ScannedApp> _build() {
    ScannedApp flutter((String, String, String) f) => ScannedApp(
      id: f.$2,
      name: f.$1,
      packageName: f.$2,
      framework: Framework.flutter,
      frameworkVersion: f.$3,
    );
    ScannedApp rn((String, String, String) r) => ScannedApp(
      id: r.$2,
      name: r.$1,
      packageName: r.$2,
      framework: Framework.reactNative,
      frameworkVersion: r.$3,
    );
    ScannedApp native((String, String) n) => ScannedApp(
      id: n.$2,
      name: n.$1,
      packageName: n.$2,
      framework: Framework.native,
    );
    return [
      flutter(_flutter[0]),
      flutter(_flutter[1]),
      native(_native[0]),
      rn(_reactNative[0]),
      flutter(_flutter[2]),
      native(_native[1]),
      for (final f in _flutter.skip(3)) flutter(f),
      for (final r in _reactNative.skip(1)) rn(r),
      for (final n in _native.skip(2)) native(n),
    ];
  }

  static const _dart = {
    '3.22': ('3.4.3', 'a14f74ff39'),
    '3.19': ('3.3.0', 'ba39319843'),
    '3.16': ('3.2.3', 'e4a5c24d19'),
    '3.13': ('3.1.0', '9064459a8b'),
  };

  static const _packages = <(String, String, String, bool)>[
    ('provider', 'State management', '6.1.2', false),
    ('dio', 'HTTP client', '5.4.3', false),
    ('firebase_core', 'Firebase for Flutter', '2.30.0', true),
    ('flutter_bloc', 'State management with Bloc', '8.1.5', false),
    ('cached_network_image', 'Load and cache network images', '3.3.1', false),
    ('shared_preferences', 'Persistent key-value storage', '2.2.3', true),
    ('get_it', 'Service locator', '7.7.0', false),
    ('go_router', 'Declarative routing', '14.0.2', false),
    ('equatable', 'Value equality', '2.0.5', false),
    ('intl', 'Dates, numbers and messages', '0.19.0', false),
    ('http', 'HTTP requests', '1.2.1', false),
    ('url_launcher', 'Open links and apps', '6.2.6', true),
    ('path_provider', 'Common file system paths', '2.1.3', true),
    ('permission_handler', 'Runtime permissions', '11.3.1', true),
    ('connectivity_plus', 'Network connectivity', '6.0.3', true),
    ('package_info_plus', 'App version and name', '8.0.0', true),
    ('device_info_plus', 'Device information', '10.1.0', true),
    ('firebase_auth', 'Firebase authentication', '4.19.5', true),
    ('cloud_firestore', 'Cloud Firestore', '4.17.3', true),
    ('flutter_svg', 'SVG rendering', '2.0.10', false),
    ('google_fonts', 'Google Fonts', '6.2.1', false),
    ('freezed_annotation', 'Immutable data classes', '2.4.1', false),
    ('json_annotation', 'JSON serialisation', '4.9.0', false),
    ('rxdart', 'Reactive extensions', '0.27.7', false),
    ('uuid', 'Unique identifiers', '4.4.0', false),
    ('collection', 'Collection utilities', '1.18.0', false),
    ('logger', 'Pretty logging', '2.2.0', false),
    ('sqflite', 'SQLite database', '2.3.3', true),
  ];

  /// What the detail screen shows for [app].
  static AppDetails details(ScannedApp app) => switch (app.framework) {
    Framework.flutter => _flutterDetails(app),
    Framework.reactNative => _reactNativeDetails(app),
    Framework.native => _nativeDetails(app),
  };

  static AppDetails _flutterDetails(ScannedApp app) {
    final version = app.frameworkVersion ?? '';
    final (dart, engine) = _dart[app.minorVersion] ?? ('3.4.3', 'a14f74ff39');
    return AppDetails(
      app: app,
      headline: 'Built with Flutter',
      summary: 'Flutter $version · Dart $dart',
      tags: const ['Release · AOT', 'Impeller'],
      rows: [
        DetailRow('Flutter version', '$version (stable)'),
        DetailRow('Dart version', dart),
        DetailRow('Engine revision', engine),
        const DetailRow('Renderer', 'Impeller'),
        const DetailRow('App version', '8.12.0 (81200)'),
        const DetailRow('Target SDK', '34 (Android 14)'),
        const DetailRow('ABI', 'arm64-v8a'),
        const DetailRow('Installed from', 'Google Play'),
      ],
      packages: [
        for (final p in _packages)
          AppPackage(
            name: p.$1,
            description: p.$2,
            version: p.$3,
            hasNativeCode: p.$4,
          ),
      ],
      evidence: const [
        Evidence(
          path: 'lib/arm64-v8a/libflutter.so',
          description: 'Flutter engine · 8.9 MB',
          found: true,
        ),
        Evidence(
          path: 'lib/arm64-v8a/libapp.so',
          description: 'Dart AOT snapshot · 14.2 MB',
          found: true,
        ),
        Evidence(
          path: 'assets/flutter_assets/',
          description: 'Bundled assets · 312 files',
          found: true,
        ),
        Evidence(
          path: 'AssetManifest.bin',
          description: 'Asset manifest',
          found: true,
        ),
        Evidence(
          path: 'io.flutter.embedding.android',
          description: 'FlutterActivity in manifest',
          found: true,
        ),
        Evidence(
          path: 'kernel_blob.bin',
          description: 'Only present in debug builds',
          found: false,
        ),
      ],
    );
  }

  static AppDetails _reactNativeDetails(ScannedApp app) => AppDetails(
    app: app,
    headline: 'Not built with Flutter',
    summary: 'React Native ${app.frameworkVersion} · Hermes',
    tags: const ['Hermes', 'New Architecture'],
    rows: [
      DetailRow('React Native', app.frameworkVersion ?? ''),
      const DetailRow('JS engine', 'Hermes'),
      const DetailRow('Target SDK', '34 (Android 14)'),
      const DetailRow('ABI', 'arm64-v8a'),
      const DetailRow('Installed from', 'Google Play'),
    ],
    packages: const [],
    evidence: const [
      Evidence(
        path: 'assets/index.android.bundle',
        description: 'Hermes bytecode · 9.8 MB',
        found: true,
      ),
      Evidence(
        path: 'lib/arm64-v8a/libhermes.so',
        description: 'Hermes engine',
        found: true,
      ),
      Evidence(
        path: 'lib/arm64-v8a/libflutter.so',
        description: 'Flutter engine',
        found: false,
      ),
      Evidence(
        path: 'lib/arm64-v8a/libapp.so',
        description: 'Dart AOT snapshot',
        found: false,
      ),
    ],
  );

  static AppDetails _nativeDetails(ScannedApp app) => AppDetails(
    app: app,
    headline: 'Not built with Flutter',
    summary: 'Native Android · Kotlin',
    tags: const ['Kotlin'],
    rows: const [
      DetailRow('Target SDK', '34 (Android 14)'),
      DetailRow('ABI', 'arm64-v8a'),
      DetailRow('Installed from', 'Google Play'),
    ],
    packages: const [],
    evidence: const [
      Evidence(
        path: 'lib/arm64-v8a/libflutter.so',
        description: 'Flutter engine',
        found: false,
      ),
      Evidence(
        path: 'lib/arm64-v8a/libapp.so',
        description: 'Dart AOT snapshot',
        found: false,
      ),
    ],
  );

  /// Counts over [apps]; the package ranking is fixed sample data.
  static Insights insights(List<ScannedApp> apps) {
    final flutter = apps.where((a) => a.isFlutter).toList();
    int inRange(bool Function(String minor) test) =>
        flutter.where((a) => test(a.minorVersion ?? '')).length;
    return Insights(
      flutterApps: flutter.length,
      totalApps: apps.length,
      uniquePackages: 74,
      topPackages: const [
        PackageUsage(name: 'provider', apps: 9, version: '6.1.2'),
        PackageUsage(name: 'dio', apps: 8, version: '5.4.3'),
        PackageUsage(name: 'firebase_core', apps: 7, version: '2.30.0'),
        PackageUsage(name: 'shared_preferences', apps: 6, version: '2.2.3'),
      ],
      versions: [
        VersionCount('3.22.x', inRange((m) => m == '3.22')),
        VersionCount('3.19.x', inRange((m) => m == '3.19')),
        VersionCount(
          '3.16.x or older',
          inRange((m) => m != '3.22' && m != '3.19'),
        ),
      ],
    );
  }
}
