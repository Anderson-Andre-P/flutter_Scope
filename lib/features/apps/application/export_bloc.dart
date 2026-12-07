import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../../../core/share/share_service.dart';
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

/// [shared] and [failure] are one-off results: the sheet closes on the first
/// and warns on the second. A dismissed system sheet goes back to [idle].
enum ExportStatus { idle, sharing, shared, failure }

final class ExportState extends Equatable {
  const ExportState({
    this.format = ExportFormat.csv,
    this.apps = const [],
    this.status = ExportStatus.idle,
  });

  final ExportFormat format;
  final List<ScannedApp> apps;
  final ExportStatus status;

  int get flutterCount => apps.where((a) => a.isFlutter).length;

  ExportState copyWith({
    ExportFormat? format,
    List<ScannedApp>? apps,
    ExportStatus? status,
  }) => ExportState(
    format: format ?? this.format,
    apps: apps ?? this.apps,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [format, apps, status];
}

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc(this._getApps, this._exportApps, this._share)
    : super(const ExportState()) {
    on<ExportStarted>(_onStarted);
    on<ExportFormatChanged>(
      (e, emit) => emit(state.copyWith(format: e.format)),
    );
    // A second tap while the system sheet is open is ignored.
    on<ExportSubmitted>(_onSubmitted, transformer: droppable());
  }

  static const _subject = 'Flutter apps';

  final GetApps _getApps;
  final ExportApps _exportApps;
  final ShareService _share;

  Future<void> _onStarted(
    ExportStarted event,
    Emitter<ExportState> emit,
  ) async {
    final result = await _getApps(const NoParams());
    result.fold((apps) => emit(state.copyWith(apps: apps)), (_) {});
  }

  Future<void> _onSubmitted(
    ExportSubmitted event,
    Emitter<ExportState> emit,
  ) async {
    emit(state.copyWith(status: ExportStatus.sharing));
    final format = state.format;
    final content = _exportApps(state.apps, format);
    try {
      final outcome = format == ExportFormat.text
          ? await _share.shareText(content, subject: _subject)
          : await _share.shareFile(
              content: content,
              fileName: format.fileName,
              mimeType: format.mimeType,
              subject: _subject,
            );
      emit(
        state.copyWith(
          status: outcome == ShareOutcome.shared
              ? ExportStatus.shared
              : ExportStatus.idle,
        ),
      );
    } on Object {
      emit(state.copyWith(status: ExportStatus.failure));
    }
  }
}
