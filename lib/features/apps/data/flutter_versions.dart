/// Which Flutter stable ships which Dart: the engine only carries the Dart
/// version, so the Flutter version is found through this table. Add a line
/// when a new stable lands; an unknown Dart gives no Flutter version rather
/// than a wrong one.
const _flutterByDartMinor = <String, String>{
  '2.19': '3.7',
  '3.0': '3.10',
  '3.1': '3.13',
  '3.2': '3.16',
  '3.3': '3.19',
  '3.4': '3.22',
  '3.5': '3.24',
  '3.6': '3.27',
  '3.7': '3.29',
  '3.8': '3.32',
  '3.9': '3.35',
  '3.13': '3.47',
};

/// "3.22" for Dart "3.4.3"; `null` when the pair is not in the table.
String? flutterMinorForDart(String? dartVersion) {
  final parts = dartVersion?.split('.');
  if (parts == null || parts.length < 2) return null;
  return _flutterByDartMinor['${parts[0]}.${parts[1]}'];
}
