import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/event_transformers.dart';
import '../domain/entities/scan.dart';
import '../domain/usecases/scan_apps.dart';

sealed class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => const [];
}

final class ScanStarted extends ScanEvent {
  const ScanStarted();
}

final class ScanStopped extends ScanEvent {
  const ScanStopped();
}

enum ScanStatus { running, finished, stopped, failure }

final class ScanState extends Equatable {
  const ScanState({this.status = ScanStatus.running, this.progress});

  final ScanStatus status;

  /// `null` until the first app is checked.
  final ScanProgress? progress;

  @override
  List<Object?> get props => [status, progress];
}

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  ScanBloc(this._scanApps) : super(const ScanState()) {
    // One restartable handler: a stop cancels the scan that is running.
    on<ScanEvent>(_onEvent, transformer: restartable());
  }

  final ScanApps _scanApps;

  Future<void> _onEvent(ScanEvent event, Emitter<ScanState> emit) async {
    if (event is ScanStopped) {
      emit(ScanState(status: ScanStatus.stopped, progress: state.progress));
      return;
    }
    emit(const ScanState());
    await emit.forEach<ScanProgress>(
      _scanApps(),
      onData: (progress) => ScanState(
        status: progress.isDone ? ScanStatus.finished : ScanStatus.running,
        progress: progress,
      ),
      onError: (_, _) =>
          ScanState(status: ScanStatus.failure, progress: state.progress),
    );
  }
}
