import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/scan.dart';
import '../domain/usecases/get_apps.dart';
import '../domain/usecases/get_permission.dart';
import '../domain/usecases/request_permission.dart';
import '../domain/usecases/scan_apps.dart';
import 'apps_event.dart';
import 'apps_state.dart';

export 'apps_event.dart';
export 'apps_state.dart';

class AppsBloc extends Bloc<AppsEvent, AppsState> {
  AppsBloc(
    this._getPermission,
    this._requestPermission,
    this._getApps,
    this._scanApps,
  ) : super(const AppsState()) {
    on<AppsStarted>(_onLoad, transformer: restartable());
    on<AppsRefreshed>(_onLoad, transformer: restartable());
    // Sequential on purpose: every request carries a completer that must run.
    on<AppsRescanRequested>(_onRescan);
    on<AppsFilterChanged>((e, emit) => emit(state.copyWith(filter: e.filter)));
    on<AppsQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<AppsPermissionRequested>(_onPermissionRequested);
    on<AppsPermissionDeclined>(
      (e, emit) => emit(state.copyWith(status: AppsStatus.declined)),
    );
  }

  final GetPermission _getPermission;
  final RequestPermission _requestPermission;
  final GetApps _getApps;
  final ScanApps _scanApps;

  Future<void> _onLoad(AppsEvent event, Emitter<AppsState> emit) async {
    final permission = await _getPermission(const NoParams());
    final granted = permission.fold(
      (value) => value == ScanPermission.granted,
      (_) => false,
    );
    if (!granted) {
      emit(state.copyWith(status: AppsStatus.permissionNeeded));
      return;
    }
    await _loadApps(emit);
  }

  Future<void> _onRescan(
    AppsRescanRequested event,
    Emitter<AppsState> emit,
  ) async {
    try {
      if (state.status != AppsStatus.ready) return;
      emit(state.copyWith(refreshing: true, refreshFailed: false));
      var failed = false;
      try {
        await for (final _ in _scanApps()) {}
      } on Object {
        failed = true;
      }
      if (failed) {
        emit(state.copyWith(refreshing: false, refreshFailed: true));
        return;
      }
      final result = await _getApps(const NoParams());
      emit(
        result.fold(
          (apps) => state.copyWith(apps: apps, refreshing: false),
          (_) => state.copyWith(refreshing: false, refreshFailed: true),
        ),
      );
    } finally {
      event.done?.complete();
    }
  }

  Future<void> _onPermissionRequested(
    AppsPermissionRequested event,
    Emitter<AppsState> emit,
  ) async {
    final answer = await _requestPermission(const NoParams());
    final granted = answer.fold(
      (value) => value == ScanPermission.granted,
      (_) => false,
    );
    if (!granted) {
      emit(state.copyWith(status: AppsStatus.declined));
      return;
    }
    await _loadApps(emit);
  }

  Future<void> _loadApps(Emitter<AppsState> emit) async {
    emit(state.copyWith(status: AppsStatus.loading));
    final result = await _getApps(const NoParams());
    emit(
      result.fold(
        (apps) => state.copyWith(status: AppsStatus.ready, apps: apps),
        (_) => state.copyWith(status: AppsStatus.failure),
      ),
    );
  }
}
