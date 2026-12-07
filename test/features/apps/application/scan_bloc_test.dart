import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/apps/application/scan_bloc.dart';
import 'package:flutter_scope/features/apps/data/fake_app_scan_repository.dart';
import 'package:flutter_scope/features/apps/domain/usecases/scan_apps.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ScanBloc> _bloc(Duration step) async {
  SharedPreferences.setMockInitialValues({});
  final repo = FakeAppScanRepository(
    SharedPreferencesStorage(await SharedPreferences.getInstance()),
    latency: Duration.zero,
    stepDelay: step,
  );
  return ScanBloc(ScanApps(repo));
}

void main() {
  test('a scan runs through the 87 apps and finishes', () async {
    final bloc = await _bloc(Duration.zero)
      ..add(const ScanStarted());
    await bloc.stream.firstWhere((s) => s.status == ScanStatus.finished);
    expect(bloc.state.progress?.scanned, 87);
    expect(bloc.state.progress?.found, hasLength(12));
    expect(bloc.state.progress?.percent, 100);
  });

  test('stopping keeps what was found and ends the scan', () async {
    final bloc = await _bloc(const Duration(milliseconds: 5))
      ..add(const ScanStarted());
    await bloc.stream.firstWhere((s) => (s.progress?.scanned ?? 0) >= 3);
    bloc.add(const ScanStopped());
    await bloc.stream.firstWhere((s) => s.status == ScanStatus.stopped);
    final stoppedAt = bloc.state.progress?.scanned;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.status, ScanStatus.stopped);
    expect(bloc.state.progress?.scanned, stoppedAt);
    expect(stoppedAt, lessThan(87));
  });
}
