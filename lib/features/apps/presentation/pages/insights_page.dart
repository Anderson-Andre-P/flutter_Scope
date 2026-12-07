import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_summary_tile.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../core/widgets/app_visibility_listener.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/section_overline.dart';
import '../../application/insights_bloc.dart';
import '../../domain/entities/insights.dart';
import '../apps_strings.dart';

/// Insights tab: how many apps use Flutter, the packages and versions.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => AppVisibilityListener(
    // A scan on the Apps tab changes the numbers: refresh when this tab
    // comes back into view.
    onVisibilityChanged: (visible) {
      if (visible) context.read<InsightsBloc>().add(const InsightsRefreshed());
    },
    child: Scaffold(
      appBar: const AppTopBar(title: AppsStrings.insightsTitle),
      body: BlocBuilder<InsightsBloc, InsightsState>(
        builder: (context, state) {
          final insights = state.insights;
          return switch (state.status) {
            InsightsStatus.loading => ListView(
              padding: AppSpacing.screen,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < 4; i++) ...[
                  const AppSkeleton.block(height: 72),
                  SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
            InsightsStatus.failure => AppErrorView(
              title: AppsStrings.insightsFailedTitle,
              message: AppsStrings.loadFailedMessage,
              retryLabel: AppsStrings.retry,
              onRetry: () =>
                  context.read<InsightsBloc>().add(const InsightsStarted()),
            ),
            InsightsStatus.ready when insights != null => _Content(insights),
            InsightsStatus.ready => const SizedBox.shrink(),
          };
        },
      ),
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content(this.insights);

  final Insights insights;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxUsage = insights.topPackages.fold(
      0,
      (m, p) => p.apps > m ? p.apps : m,
    );
    return RefreshIndicator(
      color: c.primary,
      backgroundColor: c.card,
      onRefresh: () {
        final done = Completer<void>();
        context.read<InsightsBloc>().add(InsightsRefreshed(done));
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
                    value: '${insights.flutterApps}',
                    caption: AppsStrings.ofScanned(insights.totalApps),
                    progress: insights.totalApps == 0
                        ? 0
                        : insights.flutterApps / insights.totalApps,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppSummaryTile(
                    label: AppsStrings.uniquePackages,
                    value: '${insights.uniquePackages}',
                    caption: AppsStrings.acrossApps(insights.flutterApps),
                    progress: .4,
                    tone: AppTone.success,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          const SectionOverline(AppsStrings.mostUsedPackages),
          SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < insights.topPackages.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.border),
                  _PackageRow(insights.topPackages[i], maxUsage),
                ],
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          const SectionOverline(AppsStrings.flutterVersions),
          SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < insights.versions.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.border),
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            insights.versions[i].label,
                            style: AppTypography.body.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          AppsStrings.appCount(insights.versions[i].apps),
                          style: AppTypography.label.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageRow extends StatelessWidget {
  const _PackageRow(this.usage, this.maxUsage);

  final PackageUsage usage;
  final int maxUsage;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  usage.name,
                  style: AppTypography.monoBold.copyWith(color: c.textPrimary),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  AppsStrings.usedBy(usage.apps),
                  style: AppTypography.caption.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          if (usage.version.isNotEmpty)
            AppTag(label: usage.version, mono: true),
        ],
      ),
    );
  }
}
