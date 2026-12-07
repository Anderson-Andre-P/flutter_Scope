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
}
