import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_check_chip.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_summary_tile.dart';
import '../../../../core/widgets/app_tone.dart';
import '../../../../core/widgets/app_tonal_icon_button.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../application/apps_bloc.dart';
import '../apps_strings.dart';
import '../widgets/app_tile.dart';
import '../widgets/scope_state_view.dart';

/// Apps tab: summary, search, filter chips and the list of installed apps.
class AppsPage extends StatelessWidget {
  const AppsPage({super.key, required this.onScan, required this.onOpenApp});

  /// Opens the scanning screen.
  final VoidCallback onScan;
  final ValueChanged<String> onOpenApp;

  @override
  Widget build(BuildContext context) => BlocListener<AppsBloc, AppsState>(
    listenWhen: (previous, current) =>
        !previous.refreshFailed && current.refreshFailed,
    listener: (context, state) =>
        AppSnackbar.error(context, AppsStrings.refreshFailed),
    child: Scaffold(
      appBar: AppTopBar(
        title: AppsStrings.title,
        actions: [
          AppTonalIconButton(
            icon: Icons.sync,
            label: AppsStrings.rescan,
            onPressed: onScan,
          ),
          SizedBox(width: AppSpacing.lg),
        ],
      ),
      body: BlocBuilder<AppsBloc, AppsState>(
        builder: (context, state) => switch (state.status) {
          AppsStatus.loading => const _Loading(),
          AppsStatus.permissionNeeded => ScopeStateView(
            icon: Icons.lock_outline,
            title: AppsStrings.permissionTitle,
            message: AppsStrings.permissionMessage,
            primaryLabel: AppsStrings.allowAccess,
            onPrimary: () =>
                context.read<AppsBloc>().add(const AppsPermissionRequested()),
            secondaryLabel: AppsStrings.notNow,
            onSecondary: () =>
                context.read<AppsBloc>().add(const AppsPermissionDeclined()),
          ),
          AppsStatus.declined => ScopeStateView(
            icon: Icons.lock_outline,
            title: AppsStrings.declinedTitle,
            message: AppsStrings.declinedMessage,
            primaryLabel: AppsStrings.allowAccess,
            onPrimary: () =>
                context.read<AppsBloc>().add(const AppsPermissionRequested()),
          ),
          AppsStatus.failure => AppErrorView(
            title: AppsStrings.loadFailedTitle,
            message: AppsStrings.loadFailedMessage,
            retryLabel: AppsStrings.retry,
            onRetry: () => context.read<AppsBloc>().add(const AppsRefreshed()),
          ),
          AppsStatus.ready when state.total == 0 => ScopeStateView(
            icon: Icons.radar,
            title: AppsStrings.noScanTitle,
            message: AppsStrings.noScanMessage,
            primaryLabel: AppsStrings.startScan,
            onPrimary: onScan,
          ),
          AppsStatus.ready =>
            state.flutterCount == 0 && state.filter == AppFilter.flutter
                ? ScopeStateView(
                    icon: Icons.search,
                    title: AppsStrings.emptyTitle,
                    message: AppsStrings.emptyMessage(state.total),
                    primaryLabel: AppsStrings.scanAgain,
                    onPrimary: onScan,
                    secondaryLabel: AppsStrings.showAll,
                    onSecondary: () => context.read<AppsBloc>().add(
                      const AppsFilterChanged(AppFilter.all),
                    ),
                  )
                : _Ready(state: state, onOpenApp: onOpenApp),
        },
      ),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    padding: AppSpacing.screen,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < 6; i++) ...[
        const AppSkeleton.block(height: 72),
        SizedBox(height: AppSpacing.md),
      ],
    ],
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state, required this.onOpenApp});

  final AppsState state;
  final ValueChanged<String> onOpenApp;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AppsBloc>();
    final visible = state.visible;
    final colors = context.colors;
    return RefreshIndicator(
      color: colors.primary,
      backgroundColor: colors.card,
      onRefresh: () {
        final done = Completer<void>();
        bloc.add(AppsRescanRequested(done));
        return done.future;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.x2l,
        ),
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppSummaryTile(
                    label: AppsStrings.flutterApps,
                    value: '${state.flutterCount}',
                    caption: AppsStrings.ofScanned(state.total),
                    progress: _share(state.flutterCount, state.total),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(child: _secondTile()),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),
          AppSearchField(
            hint: AppsStrings.searchHint,
            onChanged: (q) => bloc.add(AppsQueryChanged(q)),
          ),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (filter, label) in [
                (
                  AppFilter.flutter,
                  AppsStrings.filterFlutter(state.flutterCount),
                ),
                (AppFilter.all, AppsStrings.filterAll(state.total)),
                (AppFilter.other, AppsStrings.filterOther(state.otherCount)),
              ])
                AppCheckChip(
                  label: label,
                  selected: state.filter == filter,
                  onTap: () => bloc.add(AppsFilterChanged(filter)),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          if (visible.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: AppSpacing.x3l),
              child: const AppEmptyView(
                icon: Icons.search_off,
                title: AppsStrings.emptySearch,
                message: AppsStrings.emptySearchMessage,
              ),
            )
          else
            for (final app in visible) ...[
              AppTile(
                key: ValueKey(app.id),
                app: app,
                onTap: () => onOpenApp(app.id),
              ),
              SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }

  /// Flutter apps show the top version; the other filters the React Native
  /// count, as in the design.
  Widget _secondTile() {
    final top = state.topVersion;
    if (state.filter == AppFilter.flutter && top != null) {
      return AppSummaryTile(
        label: AppsStrings.topVersion,
        value: top.version,
        caption: AppsStrings.appCount(top.apps),
        progress: _share(top.apps, state.flutterCount),
        tone: AppTone.success,
      );
    }
    return AppSummaryTile(
      label: AppsStrings.reactNative,
      value: '${state.reactNativeCount}',
      caption: AppsStrings.ofScanned(state.total),
      progress: _share(state.reactNativeCount, state.total),
      tone: AppTone.alert,
    );
  }

  double _share(int part, int whole) => whole == 0 ? 0 : part / whole;
}
