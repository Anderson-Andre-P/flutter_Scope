/// File formats the Flutter app list can be exported in.
enum ExportFormat {
  csv(fileName: 'flutter-apps.csv', mimeType: 'text/csv'),
  json(fileName: 'flutter-apps.json', mimeType: 'application/json'),

  /// Shared as a plain message, not as a file.
  text(fileName: 'flutter-apps.txt', mimeType: 'text/plain');

  const ExportFormat({required this.fileName, required this.mimeType});

  final String fileName;
  final String mimeType;
}
