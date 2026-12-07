import 'package:material_ui/material_ui.dart';
import 'package:flutter_scope/app/app.dart';
import 'package:flutter_scope/app/navigation/app_router.dart';
import 'package:flutter_scope/core/config/env_config.dart';
import 'package:flutter_scope/core/di/injection_container.dart';
import 'package:flutter_scope/core/share/share_service.dart';
import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/core/theme/mode/theme_mode_bloc.dart';
import 'package:flutter_scope/features/apps/data/fake_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/entities/insights.dart';
import 'package:flutter_scope/features/apps/domain/entities/scan.dart';
import 'package:flutter_scope/features/apps/domain/repositories/app_scan_repository.dart';
import 'package:flutter_scope/core/widgets/app_button.dart';
import 'package:flutter_scope/core/widgets/app_pill_bottom_nav.dart';
import 'package:flutter_scope/features/apps/presentation/apps_strings.dart';
import 'package:flutter_scope/features/apps/presentation/pages/apps_page.dart';
import 'package:flutter_scope/features/settings/presentation/settings_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/contrast_test.dart' show contrast;
import '../helpers/phone_screen.dart';

class _RecordingShare implements ShareService {
  ShareOutcome outcome = ShareOutcome.shared;
  bool fails = false;
  String? fileName;
  String? content;

  @override
  Future<ShareOutcome> shareText(String text, {String? subject}) async {
    if (fails) throw Exception('no share sheet');
    content = text;
    return outcome;
  }

  @override
  Future<ShareOutcome> shareFile({
    required String content,
    required String fileName,
    required String mimeType,
    String? subject,
  }) async {
    if (fails) throw Exception('no share sheet');
    this.content = content;
    this.fileName = fileName;
    return outcome;
  }
}

/// Counts what the screens ask of the repository, and can make a scan fail.
class _CountingRepository extends FakeAppScanRepository {
  _CountingRepository(super.prefs)
    : super(latency: Duration.zero, stepDelay: Duration.zero);

  int scans = 0;
  int insightsLoads = 0;
  bool scanFails = false;

  @override
  Stream<ScanProgress> scan() {
    scans++;
    return scanFails ? Stream.error(Exception('scan failed')) : super.scan();
  }

  @override
  Future<Insights> insights() {
    insightsLoads++;
    return super.insights();
  }
}

Future<_CountingRepository?> _startCounting(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  _CountingRepository? repo;
  await _start(
    tester,
    prefs: prefs,
    repository: (storage) => repo = _CountingRepository(storage),
  );
  return repo;
}

Future<void> _start(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Brightness brightness = Brightness.light,
  AppScanRepository Function(PreferencesStorage storage)? repository,
}) async {
  SharedPreferences.setMockInitialValues({
    'theme_mode': brightness == Brightness.dark ? 'dark' : 'light',
    ...prefs,
  });
  PackageInfo.setMockInitialValues(
    appName: 'Flutter Scope',
    packageName: 'com.flutter.scope.app',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  await sl.reset();
  await setupDependencies(
    const EnvConfig(apiBaseUrl: 'https://api.test', sentryDsn: ''),
  );
  if (repository != null) {
    sl
      ..unregister<AppScanRepository>()
      ..registerSingleton<AppScanRepository>(
        repository(
          SharedPreferencesStorage(await SharedPreferences.getInstance()),
        ),
      );
  }
  // As main() does: apply the saved theme mode before the first frame.
  sl<ThemeModeBloc>().add(const ThemeModeStarted());
  usePhoneScreen(tester);
  await tester.pumpWidget(App(router: AppRouter.create()));
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

Future<void> _allowAccess(WidgetTester tester) async {
  await tester.tap(find.text(AppsStrings.allowAccess));
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

void main() {
  tearDown(() => sl.reset());

  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      testWidgets('first launch asks for access to the app list', (t) async {
        await _start(t, brightness: brightness);
        expect(find.text(AppsStrings.permissionTitle), findsOneWidget);
        expect(find.text(AppsStrings.notNow), findsOneWidget);
      });

      testWidgets('allowing access lists the 12 Flutter apps', (t) async {
        await _start(t, brightness: brightness);
        await _allowAccess(t);
        expect(find.text('Nubank'), findsOneWidget);
        expect(find.text(AppsStrings.filterFlutter(12)), findsOneWidget);
        expect(find.text(AppsStrings.filterAll(87)), findsOneWidget);
        expect(find.text(AppsStrings.filterOther(75)), findsOneWidget);
        expect(find.text('Chrome'), findsNothing);
      });
    });
  }

  testWidgets('Not now shows the declined state, which can ask again', (
    t,
  ) async {
    await _start(t);
    await t.tap(find.text(AppsStrings.notNow));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.declinedTitle), findsOneWidget);
    await _allowAccess(t);
    expect(find.text('Nubank'), findsOneWidget);
  });

  testWidgets('the All chip shows every app', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.tap(find.text(AppsStrings.filterAll(87)));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.reactNative.toUpperCase()), findsOneWidget);
    expect(find.text('Chrome'), findsOneWidget);
  });

  testWidgets('searching filters the list', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.enterText(find.byType(EditableText), 'bmw');
    await t.pumpAndSettle();
    expect(find.text('My BMW'), findsOneWidget);
    expect(find.text('Nubank'), findsNothing);
  });

  testWidgets('scanning runs and comes back to the list', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.tap(find.byTooltip(AppsStrings.rescan));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text(AppsStrings.scanningTitle), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 6));
    expect(find.text(AppsStrings.scanningTitle), findsNothing);
    expect(find.text('Nubank'), findsOneWidget);
  });

  testWidgets('Stop scan returns to the list', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.tap(find.byTooltip(AppsStrings.rescan));
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(find.text(AppsStrings.stopScan));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text(AppsStrings.scanningTitle), findsNothing);
  });

  testWidgets('a Flutter app opens its detail with three tabs', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.tap(find.text('Nubank'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text(AppsStrings.detailTitle), findsOneWidget);
    expect(find.text('Built with Flutter'), findsOneWidget);
    expect(find.text('3.22.2 (stable)'), findsOneWidget);

    await t.tap(find.text(AppsStrings.tabPackages));
    await t.pumpAndSettle();
    expect(find.text('provider'), findsOneWidget);

    await t.tap(find.text(AppsStrings.tabEvidence));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.confidenceHigh), findsOneWidget);
    expect(find.text(AppsStrings.signals(5, 6)), findsOneWidget);
    expect(find.text('lib/arm64-v8a/libflutter.so'), findsOneWidget);
  });

  testWidgets('an app that is not Flutter says so', (t) async {
    await _start(t);
    await _allowAccess(t);
    await t.tap(find.text(AppsStrings.filterAll(87)));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Discord'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(AppsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await t.tap(find.text('Discord'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Not built with Flutter'), findsOneWidget);
  });

  testWidgets('sharing hands the list to the system and closes the sheet', (
    t,
  ) async {
    await _start(t);
    final share = _RecordingShare();
    sl
      ..unregister<ShareService>()
      ..registerSingleton<ShareService>(share);
    await _allowAccess(t);
    await t.tap(find.text('Nubank'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    await t.tap(find.byTooltip(AppsStrings.share));
    await t.pumpAndSettle();
    expect(find.text(AppsStrings.shareTitle()), findsOneWidget);
    expect(find.text(AppsStrings.formatJson), findsOneWidget);
    await t.tap(find.text(AppsStrings.formatJson));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(AppButton, AppsStrings.share));
    await t.pumpAndSettle();

    expect(share.fileName, 'flutter-apps.json');
    expect(share.content, startsWith('['));
    expect(share.content, contains('"name": "Nubank"'));
    expect(share.content, isNot(contains('Chrome')));
    expect(find.text(AppsStrings.shareTitle()), findsNothing);
  });

  testWidgets('a dismissed system sheet keeps the sheet open', (t) async {
    await _start(t);
    final share = _RecordingShare()..outcome = ShareOutcome.dismissed;
    sl
      ..unregister<ShareService>()
      ..registerSingleton<ShareService>(share);
    await _allowAccess(t);
    await t.tap(find.text('Nubank'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    await t.tap(find.byTooltip(AppsStrings.share));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(AppButton, AppsStrings.share));
    await t.pumpAndSettle();
    expect(share.content, isNotNull);
    expect(find.text(AppsStrings.shareTitle()), findsOneWidget);
  });

  testWidgets('a share failure warns and keeps the sheet open', (t) async {
    await _start(t);
    sl
      ..unregister<ShareService>()
      ..registerSingleton<ShareService>(_RecordingShare()..fails = true);
    await _allowAccess(t);
    await t.tap(find.text('Nubank'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    await t.tap(find.byTooltip(AppsStrings.share));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(AppButton, AppsStrings.share));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text(AppsStrings.shareFailed), findsOneWidget);
    expect(find.text(AppsStrings.shareTitle()), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('Insights shows counts, packages and versions', (t) async {
    await _start(t, prefs: {'scan_permission': 'granted'});
    await t.tap(find.byIcon(Icons.show_chart));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(
      find.text(AppsStrings.mostUsedPackages.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text('provider'), findsOneWidget);
    expect(find.text('3.22.x'), findsOneWidget);
    expect(find.text('74'), findsOneWidget);
  });

  testWidgets('settings switches apply and are remembered', (t) async {
    await _start(t, prefs: {'scan_permission': 'granted'});
    await t.tap(find.byIcon(Icons.settings));
    await t.pumpAndSettle();
    expect(find.text(SettingsStrings.includeSystem), findsOneWidget);
    await t.tap(find.text(SettingsStrings.includeSystem));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('scan_include_system_apps'), 'true');
    // The footer is the last thing on the page, below the appearance selector.
    await t.scrollUntilVisible(
      find.textContaining('Flutter Scope 1.0.0'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Flutter Scope 1.0.0'), findsOneWidget);
  });

  group('pull to refresh', () {
    testWidgets('pulling the Apps list scans again without leaving it', (
      t,
    ) async {
      final repo = (await _startCounting(
        t,
        prefs: {'scan_permission': 'granted'},
      ))!;
      expect(find.text('Nubank'), findsOneWidget);
      expect(repo.scans, 0);

      await t.fling(find.text('Nubank'), const Offset(0, 400), 1000);
      await t.pumpAndSettle();

      expect(repo.scans, 1);
      expect(find.text(AppsStrings.scanningTitle), findsNothing);
      expect(find.text('Nubank'), findsOneWidget);
      expect(find.text(AppsStrings.refreshFailed), findsNothing);
    });

    testWidgets('a failed pull keeps the list and warns', (t) async {
      final repo = (await _startCounting(
        t,
        prefs: {'scan_permission': 'granted'},
      ))!;
      repo.scanFails = true;

      await t.fling(find.text('Nubank'), const Offset(0, 400), 1000);
      await t.pump();
      await t.pump(const Duration(seconds: 1));

      expect(find.text(AppsStrings.refreshFailed), findsOneWidget);
      expect(find.text('Nubank'), findsOneWidget);
      await t.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('pulling Insights loads it again', (t) async {
      final repo = (await _startCounting(
        t,
        prefs: {'scan_permission': 'granted'},
      ))!;
      await t.tap(find.byIcon(Icons.show_chart));
      await t.pumpAndSettle();
      expect(repo.insightsLoads, 1);

      await t.fling(
        find.text(AppsStrings.mostUsedPackages.toUpperCase()),
        const Offset(0, 400),
        1000,
      );
      await t.pumpAndSettle();
      expect(repo.insightsLoads, 2);
      expect(find.text('provider'), findsOneWidget);
    });

    testWidgets('Insights loads again when its tab comes back', (t) async {
      final repo = (await _startCounting(
        t,
        prefs: {'scan_permission': 'granted'},
      ))!;
      await t.tap(find.byIcon(Icons.show_chart));
      await t.pumpAndSettle();
      expect(repo.insightsLoads, 1);

      await t.tap(find.byIcon(Icons.format_list_bulleted));
      await t.pumpAndSettle();
      expect(repo.insightsLoads, 1);

      await t.tap(find.byIcon(Icons.show_chart));
      await t.pumpAndSettle();
      expect(repo.insightsLoads, 2);
    });
  });

  group('theme', () {
    Brightness brightness(WidgetTester t) =>
        Theme.of(t.element(find.byType(AppPillBottomNav))).brightness;

    /// Opens Settings and scrolls to the appearance selector, which sits
    /// below the scanning and notification switches.
    Future<void> openSettings(WidgetTester t) async {
      await t.tap(find.byIcon(Icons.settings));
      await t.pumpAndSettle();
    }

    Future<void> showSelector(WidgetTester t) async {
      await openSettings(t);
      await t.scrollUntilVisible(
        find.text(SettingsStrings.themeLight),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
    }

    testWidgets('Settings offers System, Dark and Light, in that order', (
      t,
    ) async {
      await _start(t, prefs: {'scan_permission': 'granted'});
      await showSelector(t);
      expect(
        find.text(SettingsStrings.appearance.toUpperCase()),
        findsOneWidget,
      );
      final x = [
        for (final label in [
          SettingsStrings.themeSystem,
          SettingsStrings.themeDark,
          SettingsStrings.themeLight,
        ])
          t.getCenter(find.text(label)).dx,
      ];
      expect(x, orderedEquals([...x]..sort()));
    });

    testWidgets('choosing Dark turns the app dark and remembers it', (t) async {
      await _start(t, prefs: {'scan_permission': 'granted'});
      await showSelector(t);
      await t.tap(find.text(SettingsStrings.themeDark));
      await t.pumpAndSettle();
      expect(brightness(t), Brightness.dark);
      expect(
        (await SharedPreferences.getInstance()).getString('theme_mode'),
        'dark',
      );
    });

    testWidgets('choosing Light turns it back', (t) async {
      await _start(
        t,
        prefs: {'scan_permission': 'granted'},
        brightness: Brightness.dark,
      );
      expect(brightness(t), Brightness.dark);
      await showSelector(t);
      await t.tap(find.text(SettingsStrings.themeLight));
      await t.pumpAndSettle();
      expect(brightness(t), Brightness.light);
      expect(
        (await SharedPreferences.getInstance()).getString('theme_mode'),
        'light',
      );
    });

    testWidgets('System follows the device, and keeps following it', (t) async {
      t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await _start(
        t,
        prefs: {'scan_permission': 'granted', 'theme_mode': 'light'},
      );
      expect(brightness(t), Brightness.light);

      await showSelector(t);
      await t.tap(find.text(SettingsStrings.themeSystem));
      await t.pumpAndSettle();
      expect(brightness(t), Brightness.dark);

      t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await t.pumpAndSettle();
      expect(brightness(t), Brightness.light);
    });

    testWidgets('the saved choice is applied when the app starts', (t) async {
      await _start(
        t,
        prefs: {'scan_permission': 'granted'},
        brightness: Brightness.dark,
      );
      expect(brightness(t), Brightness.dark);
      await showSelector(t);
      // The selector shows the saved choice as the selected one.
      final dark = t.widget<Text>(find.text(SettingsStrings.themeDark));
      final light = t.widget<Text>(find.text(SettingsStrings.themeLight));
      expect(dark.style?.color, isNot(light.style?.color));
    });

    testWidgets('every tab is readable in the dark theme', (t) async {
      await _start(
        t,
        prefs: {'scan_permission': 'granted'},
        brightness: Brightness.dark,
      );
      for (final icon in [
        Icons.show_chart,
        Icons.settings,
        Icons.format_list_bulleted,
      ]) {
        await t.tap(find.byIcon(icon));
        await t.pumpAndSettle();
        expect(brightness(t), Brightness.dark);
        expect(t.takeException(), isNull);
      }
    });
  });

  group('detection banner', () {
    // The blue card of App details: white text on a blue that holds it, in
    // both themes (4.5:1 or better).
    for (final (brightness, fill) in [
      (Brightness.light, const Color(0xFF004AC6)),
      (Brightness.dark, const Color(0xFF2B6BE2)),
    ]) {
      testWidgets('is white on blue in the ${brightness.name} theme', (
        t,
      ) async {
        await _start(
          t,
          prefs: {'scan_permission': 'granted'},
          brightness: brightness,
        );
        await t.tap(find.text('Nubank'));
        await t.pumpAndSettle(const Duration(seconds: 1));

        const white = Color(0xFFFFFFFF);
        Color textColor(String text) =>
            t.widget<Text>(find.text(text)).style!.color!;
        // Title, summary and the "detection result" label.
        expect(textColor('Built with Flutter'), white);
        expect(textColor('Flutter 3.22.2 · Dart 3.4.3'), white);
        expect(
          textColor(AppsStrings.detectionResult.toUpperCase())
              .withValues(alpha: 1),
          white,
        );

        final card = t.widget<Container>(
          find
              .ancestor(
                of: find.text('Built with Flutter'),
                matching: find.byType(Container),
              )
              .first,
        );
        final background = (card.decoration! as BoxDecoration).color!;
        expect(background, fill);
        expect(contrast(white, background), greaterThanOrEqualTo(4.5));
      });
    }
  });
}
