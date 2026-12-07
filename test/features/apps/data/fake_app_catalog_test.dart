import 'package:flutter_scope/features/apps/data/fake_app_catalog.dart';
import 'package:flutter_scope/features/apps/domain/entities/framework.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final apps = FakeAppCatalog.apps;

  test('the device has the 87 apps of the design', () {
    expect(apps, hasLength(87));
    int count(Framework f) => apps.where((a) => a.framework == f).length;
    expect(count(Framework.flutter), 12);
    expect(count(Framework.reactNative), 9);
    expect(count(Framework.native), 66);
  });

  test('package names are unique', () {
    expect({for (final a in apps) a.id}, hasLength(apps.length));
  });

  test('insights count versions of the Flutter apps', () {
    final insights = FakeAppCatalog.insights(apps);
    expect(insights.flutterApps, 12);
    expect(insights.totalApps, 87);
    expect(insights.versions.map((v) => v.apps), [5, 4, 3]);
  });

  test('a Flutter app has 28 packages, 11 of them with native code', () {
    final flutter = apps.firstWhere((a) => a.isFlutter);
    final details = FakeAppCatalog.details(flutter);
    expect(details.packages, hasLength(28));
    expect(details.nativePluginCount, 11);
    expect(details.foundSignals, 5);
    expect(details.evidence, hasLength(6));
  });

  test('an app that is not Flutter says so', () {
    final rn = apps.firstWhere((a) => a.framework == Framework.reactNative);
    final details = FakeAppCatalog.details(rn);
    expect(details.headline, 'Not built with Flutter');
    expect(details.packages, isEmpty);
  });
}
