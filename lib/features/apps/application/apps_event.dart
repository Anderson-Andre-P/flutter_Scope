import 'package:equatable/equatable.dart';

import 'apps_state.dart';

sealed class AppsEvent extends Equatable {
  const AppsEvent();

  @override
  List<Object?> get props => const [];
}

/// The tab opened: check the permission, then load the list.
final class AppsStarted extends AppsEvent {
  const AppsStarted();
}

/// A scan finished or the user pulled to refresh: load the list again.
final class AppsRefreshed extends AppsEvent {
  const AppsRefreshed();
}

final class AppsFilterChanged extends AppsEvent {
  const AppsFilterChanged(this.filter);

  final AppFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class AppsQueryChanged extends AppsEvent {
  const AppsQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class AppsPermissionRequested extends AppsEvent {
  const AppsPermissionRequested();
}

final class AppsPermissionDeclined extends AppsEvent {
  const AppsPermissionDeclined();
}
