import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/app_details.dart';
import '../domain/usecases/get_app_details.dart';

enum DetailTab { overview, packages, evidence }

sealed class AppDetailEvent extends Equatable {
  const AppDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class AppDetailRequested extends AppDetailEvent {
  const AppDetailRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class AppDetailTabChanged extends AppDetailEvent {
  const AppDetailTabChanged(this.tab);

  final DetailTab tab;

  @override
  List<Object?> get props => [tab];
}

enum DetailStatus { loading, ready, failure }

final class AppDetailState extends Equatable {
  const AppDetailState({
    this.status = DetailStatus.loading,
    this.details,
    this.tab = DetailTab.overview,
  });

  final DetailStatus status;
  final AppDetails? details;
  final DetailTab tab;

  AppDetailState copyWith({
    DetailStatus? status,
    AppDetails? details,
    DetailTab? tab,
  }) => AppDetailState(
    status: status ?? this.status,
    details: details ?? this.details,
    tab: tab ?? this.tab,
  );

  @override
  List<Object?> get props => [status, details, tab];
}

class AppDetailBloc extends Bloc<AppDetailEvent, AppDetailState> {
  AppDetailBloc(this._getAppDetails) : super(const AppDetailState()) {
    on<AppDetailRequested>(_onRequested);
    on<AppDetailTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
  }

  final GetAppDetails _getAppDetails;

  Future<void> _onRequested(
    AppDetailRequested event,
    Emitter<AppDetailState> emit,
  ) async {
    emit(state.copyWith(status: DetailStatus.loading));
    final result = await _getAppDetails(event.id);
    emit(
      result.fold(
        (details) =>
            state.copyWith(status: DetailStatus.ready, details: details),
        (_) => state.copyWith(status: DetailStatus.failure),
      ),
    );
  }
}
