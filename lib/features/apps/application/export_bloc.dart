import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecase/usecase.dart';
import '../domain/entities/export_format.dart';
import '../domain/entities/scanned_app.dart';
import '../domain/usecases/export_apps.dart';
import '../domain/usecases/get_apps.dart';

sealed class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => const [];
}

final class ExportStarted extends ExportEvent {
  const ExportStarted();
}

final class ExportFormatChanged extends ExportEvent {
  const ExportFormatChanged(this.format);

  final ExportFormat format;

  @override
  List<Object?> get props => [format];
}

final class ExportSubmitted extends ExportEvent {
  const ExportSubmitted();
}

final class ExportState extends Equatable {
  const ExportState({
    this.format = ExportFormat.csv,
    this.apps = const [],
    this.content,
  });

  final ExportFormat format;
  final List<ScannedApp> apps;

  /// The rendered list once the user shares; `null` before.
  final String? content;

  int get flutterCount => apps.where((a) => a.isFlutter).length;

  @override
  List<Object?> get props => [format, apps, content];
}

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc(this._getApps, this._exportApps) : super(const ExportState()) {
    on<ExportStarted>(_onStarted);
    on<ExportFormatChanged>(
      (e, emit) => emit(ExportState(format: e.format, apps: state.apps)),
    );
    on<ExportSubmitted>(
      (e, emit) => emit(
        ExportState(
          format: state.format,
          apps: state.apps,
          content: _exportApps(state.apps, state.format),
        ),
      ),
    );
  }

  final GetApps _getApps;
  final ExportApps _exportApps;

  Future<void> _onStarted(
    ExportStarted event,
    Emitter<ExportState> emit,
  ) async {
    final result = await _getApps(const NoParams());
    result.fold((apps) => emit(ExportState(apps: apps)), (_) {});
  }
}
