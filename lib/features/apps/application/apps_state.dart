import 'package:equatable/equatable.dart';

import '../domain/entities/framework.dart';
import '../domain/entities/scanned_app.dart';

enum AppsStatus { loading, permissionNeeded, declined, ready, failure }

enum AppFilter { flutter, all, other }

final class AppsState extends Equatable {
  const AppsState({
    this.status = AppsStatus.loading,
    this.apps = const [],
    this.filter = AppFilter.flutter,
    this.query = '',
    this.refreshing = false,
    this.refreshFailed = false,
  });

  final AppsStatus status;
  final List<ScannedApp> apps;
  final AppFilter filter;
  final String query;

  /// A pull to refresh is scanning.
  final bool refreshing;

  /// The last pull to refresh failed; the list is the one from before.
  final bool refreshFailed;

  int get total => apps.length;
  int get flutterCount => apps.where((a) => a.isFlutter).length;
  int get otherCount => total - flutterCount;
  int get reactNativeCount =>
      apps.where((a) => a.framework == Framework.reactNative).length;

  /// The `3.22` most Flutter apps are on, and how many; `null` with none.
  ({String version, int apps})? get topVersion {
    final counts = <String, int>{};
    for (final a in apps) {
      final minor = a.minorVersion;
      if (a.isFlutter && minor != null) {
        counts[minor] = (counts[minor] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final top = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
    return (version: top.key, apps: top.value);
  }

  /// [apps] under the current [filter] and [query].
  List<ScannedApp> get visible {
    final q = query.trim().toLowerCase();
    return [
      for (final a in apps)
        if (switch (filter) {
              AppFilter.flutter => a.isFlutter,
              AppFilter.all => true,
              AppFilter.other => !a.isFlutter,
            } &&
            (q.isEmpty ||
                a.name.toLowerCase().contains(q) ||
                a.packageName.toLowerCase().contains(q)))
          a,
    ];
  }

  AppsState copyWith({
    AppsStatus? status,
    List<ScannedApp>? apps,
    AppFilter? filter,
    String? query,
    bool? refreshing,
    bool? refreshFailed,
  }) => AppsState(
    status: status ?? this.status,
    apps: apps ?? this.apps,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    refreshing: refreshing ?? this.refreshing,
    refreshFailed: refreshFailed ?? this.refreshFailed,
  );

  @override
  List<Object?> get props => [
    status,
    apps,
    filter,
    query,
    refreshing,
    refreshFailed,
  ];
}
