import 'package:flutter_scope/features/apps/domain/entities/export_format.dart';
import 'package:flutter_scope/features/apps/domain/entities/framework.dart';
import 'package:flutter_scope/features/apps/domain/entities/scanned_app.dart';
import 'package:flutter_scope/features/apps/domain/usecases/export_apps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const export = ExportApps();
  const apps = [
    ScannedApp(
      id: 'a',
      name: 'Nubank',
      packageName: 'com.nu.production',
      framework: Framework.flutter,
      frameworkVersion: '3.22.2',
    ),
    ScannedApp(
      id: 'b',
      name: 'Chrome',
      packageName: 'com.android.chrome',
      framework: Framework.native,
    ),
    ScannedApp(
      id: 'c',
      name: 'Odd, "Name"',
      packageName: 'com.odd',
      framework: Framework.flutter,
      frameworkVersion: '3.19.0',
    ),
  ];

  test('only Flutter apps are exported', () {
    for (final format in ExportFormat.values) {
      expect(export(apps, format), isNot(contains('Chrome')));
    }
  });

  test('CSV has a header and quotes cells that need it', () {
    expect(export(apps, ExportFormat.csv).split('\n'), [
      'name,package,flutter_version',
      'Nubank,com.nu.production,3.22.2',
      '"Odd, ""Name""",com.odd,3.19.0',
    ]);
  });

  test('JSON is a list of objects', () {
    final json = export(apps, ExportFormat.json);
    expect(json, contains('"flutterVersion": "3.22.2"'));
    expect(json, startsWith('['));
  });

  test('text has one line per app', () {
    expect(
      export(apps, ExportFormat.text).split('\n').first,
      'Nubank (com.nu.production) - Flutter 3.22.2',
    );
  });

  test('minorVersion cuts the patch', () {
    expect(apps.first.minorVersion, '3.22');
    expect(apps[1].minorVersion, isNull);
  });
}
