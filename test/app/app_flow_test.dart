import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scope/app/app.dart';
import 'package:flutter_scope/app/navigation/app_router.dart';
import 'package:flutter_scope/core/config/env_config.dart';
import 'package:flutter_scope/core/di/injection_container.dart';
import 'package:flutter_scope/core/widgets/app_button.dart';
import 'package:flutter_scope/features/apps/presentation/apps_strings.dart';
import 'package:flutter_scope/features/apps/presentation/pages/apps_page.dart';
import 'package:flutter_scope/features/settings/presentation/settings_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/phone_screen.dart';

Future<void> _start(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Brightness brightness = Brightness.light,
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

  testWidgets('sharing copies the list and closes the sheet', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await _start(t);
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
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(copied, startsWith('['));
    expect(copied, contains('"name": "Nubank"'));
    expect(copied, isNot(contains('Chrome')));
    expect(find.text(AppsStrings.copied), findsOneWidget);
    expect(find.text(AppsStrings.shareTitle()), findsNothing);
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
    expect(find.textContaining('Flutter Scope 1.0.0'), findsOneWidget);
  });
}
