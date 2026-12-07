import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/get_app_icon.dart';

sealed class AppIconsEvent extends Equatable {
  const AppIconsEvent();

  @override
  List<Object?> get props => const [];
}

/// A tile that shows the app [id] came on screen and wants its icon.
final class AppIconRequested extends AppIconsEvent {
  const AppIconRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// The icons loaded so far, kept for the whole session so a tile that
/// scrolls back into view does not ask again.
final class AppIconsState extends Equatable {
  const AppIconsState({
    this.icons = const {},
    this.missing = const {},
    this.version = 0,
  });

  /// PNG bytes by package name.
  final Map<String, Uint8List> icons;

  /// Apps whose icon was asked for and does not exist.
  final Set<String> missing;

  /// Counts changes: comparing the bytes themselves on every emit would be
  /// slow, and a tile only compares the one icon it shows.
  final int version;

  bool knows(String id) => icons.containsKey(id) || missing.contains(id);

  @override
  List<Object?> get props => [version];
}

class AppIconsBloc extends Bloc<AppIconsEvent, AppIconsState> {
  AppIconsBloc(this._getAppIcon) : super(const AppIconsState()) {
    // Sequential: one at a time keeps the platform queue short, and the
    // check below then also covers a request made twice at once.
    on<AppIconRequested>(_onRequested);
  }

  final GetAppIcon _getAppIcon;

  Future<void> _onRequested(
    AppIconRequested event,
    Emitter<AppIconsState> emit,
  ) async {
    if (state.knows(event.id)) return;
    final result = await _getAppIcon(event.id);
    final bytes = result.fold((icon) => icon, (_) => null);
    emit(
      AppIconsState(
        icons: bytes == null ? state.icons : {...state.icons, event.id: bytes},
        missing: bytes == null ? {...state.missing, event.id} : state.missing,
        version: state.version + 1,
      ),
    );
  }
}
