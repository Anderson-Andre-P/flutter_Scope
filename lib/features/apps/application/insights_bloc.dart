import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/usecase/usecase.dart';
import '../domain/entities/insights.dart';
import '../domain/usecases/get_insights.dart';

sealed class InsightsEvent extends Equatable {
  const InsightsEvent();

  @override
  List<Object?> get props => const [];
}

final class InsightsStarted extends InsightsEvent {
  const InsightsStarted();
}

/// Load again without going back to the loading state: pull to refresh, or
/// the tab coming back into view. [done] completes when it is over.
final class InsightsRefreshed extends InsightsEvent {
  const InsightsRefreshed([this.done]);

  final Completer<void>? done;
}

enum InsightsStatus { loading, ready, failure }

final class InsightsState extends Equatable {
  const InsightsState({this.status = InsightsStatus.loading, this.insights});

  final InsightsStatus status;
  final Insights? insights;

  @override
  List<Object?> get props => [status, insights];
}

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  InsightsBloc(this._getInsights) : super(const InsightsState()) {
    on<InsightsStarted>(_onStarted);
    on<InsightsRefreshed>(_onRefreshed);
  }

  final GetInsights _getInsights;

  Future<void> _onStarted(
    InsightsStarted event,
    Emitter<InsightsState> emit,
  ) async {
    emit(const InsightsState());
    final result = await _getInsights(const NoParams());
    emit(
      result.fold(
        (insights) =>
            InsightsState(status: InsightsStatus.ready, insights: insights),
        (_) => const InsightsState(status: InsightsStatus.failure),
      ),
    );
  }

  /// A failed refresh keeps what is on screen; only an empty screen shows
  /// the error.
  Future<void> _onRefreshed(
    InsightsRefreshed event,
    Emitter<InsightsState> emit,
  ) async {
    try {
      final result = await _getInsights(const NoParams());
      result.fold(
        (insights) => emit(
          InsightsState(status: InsightsStatus.ready, insights: insights),
        ),
        (_) {
          if (state.insights == null) {
            emit(const InsightsState(status: InsightsStatus.failure));
          }
        },
      );
    } finally {
      event.done?.complete();
    }
  }
}
