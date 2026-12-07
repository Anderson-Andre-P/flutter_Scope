import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecase/usecase.dart';
import '../domain/entities/scan_settings.dart';
import '../domain/usecases/get_scan_settings.dart';
import '../domain/usecases/save_scan_settings.dart';

/// The switches of the settings screen.
enum SettingKey {
  includeSystemApps,
  detectOtherFrameworks,
  scanOnLaunch,
  notifyNewFlutterApp,
  notifyVersionUpdates,
}

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => const [];
}

final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class SettingToggled extends SettingsEvent {
  const SettingToggled(this.key, this.value);

  final SettingKey key;
  final bool value;

  @override
  List<Object?> get props => [key, value];
}

final class SettingsState extends Equatable {
  const SettingsState([this.settings = const ScanSettings()]);

  final ScanSettings settings;

  @override
  List<Object?> get props => [settings];
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._get, this._save) : super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingToggled>(_onToggled);
  }

  final GetScanSettings _get;
  final SaveScanSettings _save;

  Future<void> _onStarted(
    SettingsStarted event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await _get(const NoParams());
    result.fold((settings) => emit(SettingsState(settings)), (_) {});
  }

  Future<void> _onToggled(
    SettingToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final s = state.settings;
    final next = switch (event.key) {
      SettingKey.includeSystemApps => s.copyWith(
        includeSystemApps: event.value,
      ),
      SettingKey.detectOtherFrameworks => s.copyWith(
        detectOtherFrameworks: event.value,
      ),
      SettingKey.scanOnLaunch => s.copyWith(scanOnLaunch: event.value),
      SettingKey.notifyNewFlutterApp => s.copyWith(
        notifyNewFlutterApp: event.value,
      ),
      SettingKey.notifyVersionUpdates => s.copyWith(
        notifyVersionUpdates: event.value,
      ),
    };
    emit(SettingsState(next));
    await _save(next);
  }
}
