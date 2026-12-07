import 'dart:convert';

import '../entities/export_format.dart';
import '../entities/scanned_app.dart';

/// Renders the Flutter apps of [apps] as a CSV, JSON or plain-text list.
/// Pure, so the three formats are unit-tested.
class ExportApps {
  const ExportApps();

  String call(List<ScannedApp> apps, ExportFormat format) {
    final flutter = apps.where((a) => a.isFlutter).toList();
    return switch (format) {
      ExportFormat.csv => _csv(flutter),
      ExportFormat.json => _json(flutter),
      ExportFormat.text => _text(flutter),
    };
  }

  String _csv(List<ScannedApp> apps) => [
    'name,package,flutter_version',
    for (final a in apps)
      '${_cell(a.name)},${_cell(a.packageName)},${_cell(a.frameworkVersion ?? '')}',
  ].join('\n');

  // Quotes a cell that holds a separator, a quote or a line break.
  String _cell(String value) => value.contains(RegExp('[,"\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;

  String _json(List<ScannedApp> apps) =>
      const JsonEncoder.withIndent('  ').convert([
        for (final a in apps)
          {
            'name': a.name,
            'package': a.packageName,
            'flutterVersion': a.frameworkVersion,
          },
      ]);

  String _text(List<ScannedApp> apps) => [
    for (final a in apps)
      '${a.name} (${a.packageName}) - '
          'Flutter${a.frameworkVersion == null ? '' : ' ${a.frameworkVersion}'}',
  ].join('\n');
}
