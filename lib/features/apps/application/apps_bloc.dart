import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/usecase/usecase.dart';
import '../domain/entities/scan.dart';
import '../domain/usecases/get_apps.dart';
import '../domain/usecases/get_permission.dart';
import '../domain/usecases/request_permission.dart';
import 'apps_event.dart';
import 'apps_state.dart';

export 'apps_event.dart';
export 'apps_state.dart';

class AppsBloc extends Bloc<AppsEvent, AppsState> {
  AppsBloc(this._getPermission, this._requestPermission, this._getApps)
    : super(const AppsState()) {
    on<AppsStarted>(_onLoad, transformer: restartable());
    on<AppsRefreshed>(_onLoad, transformer: restartable());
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
