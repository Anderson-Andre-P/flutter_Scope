import 'package:flutter_scope/core/storage/prefs/preferences_storage.dart';
import 'package:flutter_scope/features/settings/application/settings_bloc.dart';
import 'package:flutter_scope/features/settings/data/preferences_settings_repository.dart';
import 'package:flutter_scope/features/settings/domain/usecases/get_scan_settings.dart';
import 'package:flutter_scope/features/settings/domain/usecases/save_scan_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SettingsBloc> _bloc() async {
  final repo = PreferencesSettingsRepository(
    SharedPreferencesStorage(await SharedPreferences.getInstance()),
  );
  return SettingsBloc(GetScanSettings(repo), SaveScanSettings(repo));
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the defaults match the design', () async {
    final bloc = await _bloc()
      ..add(const SettingsStarted());
    await _settle();
    final s = bloc.state.settings;
    expect(s.includeSystemApps, isFalse);
    expect(s.detectOtherFrameworks, isTrue);
    expect(s.scanOnLaunch, isTrue);
    expect(s.notifyNewFlutterApp, isFalse);
    expect(s.notifyVersionUpdates, isFalse);
  });

  test('a toggled setting survives a restart', () async {
    final first = await _bloc();
    first.add(const SettingToggled(SettingKey.includeSystemApps, true));
    first.add(const SettingToggled(SettingKey.scanOnLaunch, false));
    await _settle();
    final second = await _bloc()
      ..add(const SettingsStarted());
    await _settle();
    expect(second.state.settings.includeSystemApps, isTrue);
    expect(second.state.settings.scanOnLaunch, isFalse);
    expect(second.state.settings.detectOtherFrameworks, isTrue);
  });
}
